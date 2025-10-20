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
import 'package:path_provider/path_provider.dart';
import '../models/note.dart';

class NoteViewerPage extends StatefulWidget {
  final Note note;

  const NoteViewerPage({super.key, required this.note});

  @override
  State<NoteViewerPage> createState() => _NoteViewerPageState();
}

class _NoteViewerPageState extends State<NoteViewerPage> {
  late TextEditingController _controller;
  final FocusNode _decriptionFocus = FocusNode();
  final List<String> _history = [''];
  int _historyIndex = 0;
  bool do_and_undo = false;
  bool can_save = false;
  bool edit_mode = false;
  bool advancedOptions = false;

  late QuillController _quillController;
  File? _image;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note.titre);
    _quillController = QuillController(
      document: Document.fromJson(jsonDecode(widget.note.note)),
      selection: const TextSelection.collapsed(offset: 0),
    );

    _quillController.addListener(() {
      setState(() {
        can_save = true;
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

  Future<void> _saveNote() async {
    if (_controller.text.isEmpty) {
      _showSnackBar("Le titre est obligatoire");
      return;
    }

    final noteBox = Hive.box<Note>('notes');

    try {
      final delta = _quillController.document.toDelta();
      final jsonContent = jsonEncode(delta.toJson());

      final updatedNote = Note(
        id: widget.note.id,
        titre: _controller.text,
        note: jsonContent,
        deleted: false,
      );

      // Find the key of the note to update
      final Map<dynamic, Note> notesMap = noteBox.toMap();
      dynamic keyToUpdate;
      notesMap.forEach((key, note) {
        if (note.id == widget.note.id) {
          keyToUpdate = key;
        }
      });

      if (keyToUpdate != null) {
        await noteBox.put(keyToUpdate, updatedNote);
        _showSnackBar('Note modifiée avec succès !');
        setState(() {
          can_save = false;
        });
      } else {
        _showSnackBar('Erreur: Note non trouvée dans la base de données.');
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la modification : $e');
    }
  }

  void _insertImage(String path) {
    final index = _quillController.selection.baseOffset;
    final length = _quillController.selection.extentOffset - index;

    _quillController.replaceText(index, length, BlockEmbed.image(path), null);
    const styleString = 'width: 300px; margin: 300px;';
    _quillController.formatText(index, 1, StyleAttribute(styleString));
    _quillController.updateSelection(
      TextSelection.collapsed(offset: index + 1),
      ChangeSource.local,
    );

    setState(() {});
  }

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
        title: Text(
          widget.note.titre!.isEmpty ? "Sans nom" : widget.note.titre!,
        ),
        actions: [
          if (do_and_undo)
            IconButton(
              onPressed: _historyIndex > 0 ? _undo : null,
              icon: Icon(Icons.undo),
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
              onPressed: _saveNote,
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
              child: QuillEditor.basic(
                focusNode: _decriptionFocus,
                controller: _quillController,
                config: QuillEditorConfig(
                  embedBuilders: FlutterQuillEmbeds.editorBuilders(),
                  showCursor: true,
                  placeholder: "Prendre des notes",
                  autoFocus: true,
                  expands: true,
                  // readOnly: false,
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
                  onPressed: can_save ? _saveNote : null,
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
                          advancedOptions = !advancedOptions;
                          edit_mode = false;
                        });
                      },
                      icon: Icon(CupertinoIcons.rectangle_grid_1x2),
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
          if (advancedOptions)
            Flexible(
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                child: Wrap(
                  children: [
                    _buildAdvancedOptionsObject(
                      "Tableau",
                      CupertinoIcons.table_fill,
                      () {},
                    ),
                    _buildAdvancedOptionsObject(
                      "Convertir",
                      Icons.voice_chat_outlined,
                      () {},
                    ),
                    _buildAdvancedOptionsObject(
                      "Enregistrer",
                      Icons.save,
                      _saveNote,
                    ),
                    _buildAdvancedOptionsObject(
                      "Reconnaissance de texte",
                      Icons.scanner_sharp,
                      () {},
                    ),
                  ],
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
