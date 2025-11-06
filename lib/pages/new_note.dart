import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter/cupertino.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart'; // Ajout pour gérer les fichiers locaux
import '../models/longpress.dart';
import "../models/note.dart";

class NewNotePage extends StatefulWidget {
  const NewNotePage({super.key});

  @override
  State<NewNotePage> createState() => _NewNotePageState();
}

class _NewNotePageState extends State<NewNotePage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _decriptionFocus = FocusNode();
  final List<String> _history = [''];
  int _historyIndex = 0;
  bool do_and_undo = false;
  bool can_save = false;
  bool edit_mode = false;
  bool advancedOptions = false;
  bool _isLocked = false; // Ajout de l'état de verrouillage

  final QuillController _quillController = QuillController.basic();
  File? _image;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    // Initialiser l'état de verrouillage en fonction du contexte
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final model = Provider.of<LongPressModel>(context, listen: false);
        setState(() {
          _isLocked = model.isViewingLocked;
        });
      }
    });

    _loadNote();

    // Écouter les changements dans le QuillController pour activer le bouton de sauvegarde
    _quillController.addListener(() {
      setState(() {
        can_save = _quillController.document.isEmpty() == false;
      });
    });

    _controller.addListener(() {
      final text = _controller.text;
      if (text != _history[_historyIndex]) {
        if (_historyIndex < _history.length - 1) {
          _history.removeRange(_historyIndex + 1, _history.length);
        }
        _history.add(text);
        _historyIndex = _history.length - 1;
        setState(() {});
      }
    });

    _decriptionFocus.addListener(() {
      setState(() {
        do_and_undo = _decriptionFocus.hasFocus;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_decriptionFocus);
    });
  }

  void _loadNote() {
    final allNotes = Hive.box<Note>('notes').values.toList().length;
  }

  void buildWellDoneWidget(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // Fonction pour sauvegarder le contenu du QuillEditor dans un fichier JSON
  Future<void> _saveNote() async {
    if (_controller.text.isEmpty) {
      buildErrorWidget('Le titre est obligatoire');
      return;
    }

    final noteBox = Hive.box<Note>('notes');

    try {
      // Récupérer le contenu du QuillEditor sous forme de Delta
      final delta = _quillController.document.toDelta();
      final jsonContent = jsonEncode(delta.toJson());

      // Écrire le contenu dans le fichier
      // await file.writeAsString(jsonContent);
      final selectedFolder = context.read<LongPressModel>().selectedFolder;

      Note note = Note(
        id: (Hive.box<Note>('notes').values.toList().length + 1),
        titre: _controller.text,
        note: jsonContent,
        // Une note verrouillée n'appartient pas à un dossier
        dossierId: _isLocked ? null : selectedFolder?.id,
        deleted: false,
        isLocked: _isLocked, // On enregistre l'état de verrouillage
      );
      var noteBox = Hive.box<Note>('notes');
      noteBox.put(note.id, note);
      // Afficher un message de succès
      buildWellDoneWidget('Note enregistrée avec succès !');
      setState(() {
        can_save = false; // Désactiver le bouton après la sauvegarde
      });
    } catch (e) {
      _showSnackBar('Erreur lors de l\'enregistrement : $e');
    }
  }

  // Fonction pour insérer une image
  void _insertImage(String path) {
    _insertImageWithContainer(path);
  }

  void _insertImageWithContainer(String imagePath, {double customWidth = 300}) {
    final index = _quillController.selection.baseOffset;
    final length = _quillController.selection.extentOffset - index;

    // 1. Insère un saut de ligne AVANT (si pas déjà au début d'un paragraphe)
    if (index > 0 &&
        _quillController.document.toPlainText()[index - 1] != '\n') {
      _quillController.document.insert(index, '\n');
      _quillController.updateSelection(
        TextSelection.collapsed(offset: index + 1),
        ChangeSource.local,
      );
    }

    // 2. Insère l'image
    final imageIndex = _quillController.selection.baseOffset;
    _quillController.replaceText(
      imageIndex,
      0,
      BlockEmbed.image(imagePath),
      null,
    );

    // 3. Applique le style "container"
    final style =
        '''
    display: block;
    width: ${customWidth}px;
    max-width: 100%;
    height: auto;
    margin: 15px auto;
    border-radius: 12px;
    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    object-fit: cover;
  ''';

    _quillController.formatText(imageIndex, 1, StyleAttribute(style));

    // 4. Insère un saut de ligne APRÈS
    final finalIndex = imageIndex + 1;
    _quillController.document.insert(finalIndex, '\n');

    // 5. Place le curseur après le deuxième saut
    _quillController.updateSelection(
      TextSelection.collapsed(offset: finalIndex + 1),
      ChangeSource.local,
    );

    setState(() {});
  }

  // Fonction pour choisir une image depuis la galerie
  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        _insertImage(image.path);
      } else if (mounted) {
        _showSnackBar('Aucune image sélectionnée.');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Erreur lors de la sélection de l\'image : $e');
      }
    }
  }

  // Fonction pour prendre une photo
  Future<void> _takePhoto() async {
    try {
      var status = await Permission.camera.request();
      if (status.isGranted) {
        final XFile? photo = await _picker.pickImage(
          source: ImageSource.camera,
        );
        if (photo != null && mounted) {
          _insertImage(photo.path);
        } else if (mounted) {
          _showSnackBar('Aucune photo prise.');
        }
      } else if (mounted) {
        _showSnackBar('Permission de la caméra refusée.');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Erreur lors de la prise de photo : $e');
      }
    }
  }

  // Afficher un message d'erreur
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _undo() {
    if (_historyIndex > 0) {
      setState(() {
        _historyIndex--;
        _controller.text = _history[_historyIndex];
      });
    }
  }

  void _redo() {
    if (_historyIndex < _history.length - 1) {
      setState(() {
        _historyIndex++;
        _controller.text = _history[_historyIndex];
      });
    }
  }

  void buildErrorWidget(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.warning_sharp, color: Colors.white),
            SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _buildModal() {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        minHeight: MediaQuery.of(context).size.height / 5,
      ),
      showDragHandle: true,
      context: context,
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(10),
          child: Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _takePhoto();
                    },
                    child: Text("Prendre une photo"),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _pickImageFromGallery();
                    },
                    child: Text("Choisir une photo"),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text("Annuler", style: TextStyle(color: Colors.red)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _quillController.dispose();
    _decriptionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre

      appBar: AppBar(
        title: Text("Sans nom"),
        actions: [
          IconButton(
            icon: Icon(_isLocked ? Icons.lock : Icons.lock_open_outlined),
            tooltip: "Verrouiller la note",
            onPressed: () {
              setState(() {
                _isLocked = !_isLocked;
              });
            },
          ),
          if (do_and_undo)
            IconButton(
              onPressed: _historyIndex > 0 ? _undo : null,
              icon: Icon(Icons.undo, color: Colors.green.shade700),
              tooltip: "Annuler",
            ),
          if (do_and_undo)
            IconButton(
              onPressed: _historyIndex < _history.length - 1 ? _redo : null,
              icon: Icon(Icons.redo),
            ),
          IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
          if (can_save)
            IconButton(
              onPressed: _saveNote, // Appeler la fonction de sauvegarde
              icon: Icon(Icons.check),
              tooltip: "Enregistrer",
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderSide: BorderSide.none),
                hintText: "Titre",
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 22),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: QuillEditor(
                controller: _quillController,
                focusNode: _decriptionFocus,
                scrollController: ScrollController(), // Obligatoire
                config: QuillEditorConfig(
                  placeholder: "Prendre des notes",
                  autoFocus: true,
                  expands: true,
                  padding: EdgeInsets.zero,
                  customStyles: DefaultStyles(
                    paragraph: DefaultListBlockStyle(
                      const TextStyle(
                        fontSize: 14,
                        fontFamily: "monospace",
                        color: Colors.black,
                      ),
                      HorizontalSpacing.zero,
                      const VerticalSpacing(10, 10),
                      const VerticalSpacing(2, 3),
                      null, // decoration
                      null, // checkbox builder
                    ),
                  ),

                  embedBuilders: FlutterQuillEmbeds.editorBuilders(),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.zero,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Tada(
                      infinite: edit_mode ? true : false,
                      child: Container(
                        padding: edit_mode
                            ? EdgeInsets.all(2)
                            : EdgeInsets.zero,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(5)),
                          shape: BoxShape.rectangle,
                          border: Border.all(
                            width: edit_mode ? 0.3 : 0,
                            color: edit_mode
                                ? Colors.blueAccent
                                : Colors.transparent,
                          ),
                        ),
                        child: IconButton(
                          onPressed: () {
                            setState(() {
                              edit_mode = !edit_mode;
                              advancedOptions = false;
                            });
                          },
                          icon: Icon(Icons.text_fields),
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  child: IconButton(
                    onPressed: _buildModal,
                    icon: Icon(CupertinoIcons.photo_camera),
                  ),
                ),
                IconButton(
                  onPressed: can_save
                      ? _saveNote
                      : null, // Bouton d'enregistrement
                  icon: Icon(CupertinoIcons.checkmark_circle),
                ),
                Container(
                  padding: advancedOptions
                      ? EdgeInsets.all(2)
                      : EdgeInsets.zero,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(5)),
                    shape: BoxShape.rectangle,
                    border: Border.all(
                      width: advancedOptions ? 0.3 : 0,
                      color: advancedOptions
                          ? Colors.blueAccent
                          : Colors.transparent,
                    ),
                  ),
                  child: Tada(
                    infinite: advancedOptions ? true : false,
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          // advancedOptions = !advancedOptions;
                          edit_mode = false;
                        });
                      },
                      icon: Icon(Icons.mic_sharp),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (edit_mode)
            Flexible(
              child: QuillSimpleToolbar(
                controller: _quillController,
                config: QuillSimpleToolbarConfig(
                  toolbarIconAlignment: WrapAlignment.center,
                  multiRowsDisplay: true,
                  showAlignmentButtons: true,
                  embedButtons: FlutterQuillEmbeds.toolbarButtons(
                    imageButtonOptions: QuillToolbarImageButtonOptions(
                      tooltip: "Ajouter image",
                      iconData: Icons.camera,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAdvancedOptionsObject(
    String title,
    IconData icon,
    GestureTapCallback function,
  ) {
    return InkWell(
      onTap: function,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        margin: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.teal.shade100,
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(padding: EdgeInsets.all(5), child: Icon(icon, size: 14)),
            Text(
              title,
              style: TextStyle(
                fontFamily: "monospace",
                fontWeight: FontWeight.w100,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
