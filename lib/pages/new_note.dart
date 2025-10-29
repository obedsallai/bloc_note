// import 'package:flutter/material.dart';
// import 'dart:io';
// import 'package:flutter_quill/flutter_quill.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:animate_do/animate_do.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
// import 'dart:convert';
// import 'package:path_provider/path_provider.dart';

// // import 'package:flutter/foundation.dart';

// // import 'package:flutter/services.dart';
// // import 'package:flutter_localizations/flutter_localizations.dart';

// class NewNotePage extends StatefulWidget {
//   const NewNotePage({super.key});

//   @override
//   State<NewNotePage> createState() => _NewNotePageState();
// }

// class _NewNotePageState extends State<NewNotePage> {
//   final TextEditingController _controller = TextEditingController();
//   final FocusNode _decriptionFocus = FocusNode();

//   final List<String> _history = [''];
//   int _historyIndex = 0;
//   bool do_and_undo = false;
//   bool can_save = false;
//   bool edit_mode = false;
//   bool advancedOptions = false;

//   final QuillController _quillController = QuillController.basic();
//   File? _image;
//   final ImagePicker _picker = ImagePicker();

//   // Insérer l'image dans l'éditeur Quill
//   void _insertImage(String path) {
//     final index = _quillController.selection.baseOffset;
//     final length = _quillController.selection.extentOffset - index;

//     // Insère l'image
//     _quillController.replaceText(index, length, BlockEmbed.image(path), null);

//     // Applique les attributs de style en construisant une chaîne de caractères CSS
//     const styleString = 'width: 300px; margin: 300px;';
//     _quillController.formatText(
//       index, // La position de l'image
//       1, // La longueur de l'embed (toujours 1)
//       StyleAttribute(styleString),
//     );

//     // Déplace le curseur après l'image
//     _quillController.updateSelection(
//       TextSelection.collapsed(offset: index + 1),
//       ChangeSource.local,
//     );

//     if (mounted) {
//       setState(() {});
//     }
//   }

//   // Fonction pour choisir une image depuis la galerie
//   Future<void> _pickImageFromGallery() async {
//     try {
//       final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
//       if (image != null && mounted) {
//         _insertImage(image.path);
//       } else if (mounted) {
//         _showSnackBar('Aucune image sélectionnée.');
//       }
//     } catch (e) {
//       if (mounted) {
//         _showSnackBar('Erreur lors de la sélection de l\'image : $e');
//       }
//     }
//   }

//   // Fonction pour prendre une photo
//   Future<void> _takePhoto() async {
//     try {
//       var status = await Permission.camera.request();
//       if (status.isGranted) {
//         final XFile? photo = await _picker.pickImage(
//           source: ImageSource.camera,
//         );
//         if (photo != null && mounted) {
//           _insertImage(photo.path);
//         } else if (mounted) {
//           _showSnackBar('Aucune photo prise.');
//         }
//       } else if (mounted) {
//         _showSnackBar('Permission de la caméra refusée.');
//       }
//     } catch (e) {
//       if (mounted) {
//         _showSnackBar('Erreur lors de la prise de photo : $e');
//       }
//     }
//   }

//   // Afficher un message d'erreur
//   void _showSnackBar(String message) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(message)));
//   }

//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();

//     // Écouter les changements dans le TextField pour mettre à jour l'historique
//     _controller.addListener(() {
//       final text = _controller.text;

//       if (text != _history[_historyIndex]) {
//         // Supprimer les entrées après l'index actuel (si on modifie après un undo)
//         if (_historyIndex < _history.length - 1) {
//           _history.removeRange(_historyIndex + 1, _history.length);
//         }
//         // Ajouter la nouvelle entrée à l'historique
//         _history.add(text);
//         _historyIndex = _history.length - 1;
//         setState(
//           () {},
//         ); // Mettre à jour l'état pour activer/désactiver les boutons
//       }
//     });
//     _decriptionFocus.addListener(() {
//       if (_decriptionFocus.hasFocus) {
//         setState(() {
//           do_and_undo = true;
//         });
//       } else if (!_decriptionFocus.hasFocus) {
//         setState(() {
//           do_and_undo = false;
//         });
//       }
//     });

//     // Écouter les changements dans le QuillController pour activer le bouton de sauvegarde
//     _quillController.addListener(() {
//       setState(() {
//         can_save = _quillController.document.isEmpty() == false;
//       });
//     });

//     // Mettre le focus automatiquement sur le TextField du titre
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       FocusScope.of(context).requestFocus(_decriptionFocus);
//     });
//   }

//   // Fonction pour sauvegarder le contenu du QuillEditor dans un fichier JSON
//   Future<void> _saveNote() async {
//     try {
//       // Récupérer le contenu du QuillEditor sous forme de Delta
//       final delta = _quillController.document.toDelta();
//       final jsonContent = jsonEncode(delta.toJson());

//       // Obtenir le chemin du répertoire local
//       final directory = await getApplicationDocumentsDirectory();
//       final file = File('${directory.path}/note_${DateTime.now().millisecondsSinceEpoch}.json');

//       // Écrire le contenu dans le fichier
//       await file.writeAsString(jsonContent);

//       // Afficher un message de succès
//       _showSnackBar('Note enregistrée avec succès !');
//       setState(() {
//         can_save = false; // Désactiver le bouton après la sauvegarde
//       });
//     } catch (e) {
//       _showSnackBar('Erreur lors de l\'enregistrement : $e');
//     }
//   }

//   void _undo() {
//     if (_historyIndex > 0) {
//       setState(() {
//         _historyIndex--;
//         _controller.text = _history[_historyIndex];
//       });
//     }
//   }

//   void _redo() {
//     if (_historyIndex < _history.length - 1) {
//       setState(() {
//         _historyIndex++;
//         _controller.text = _history[_historyIndex];
//       });
//     }
//   }

//   void _buildModal() {
//     showModalBottomSheet(
//       backgroundColor: Colors.transparent,
//       constraints: BoxConstraints(
//         minWidth: MediaQuery.of(context).size.width,
//         minHeight: MediaQuery.of(context).size.height / 5,
//       ),
//       showDragHandle: true,
//       context: context,
//       builder: (context) => SingleChildScrollView(
//         child: Padding(
//           padding: EdgeInsets.all(10),
//           child: Card(
//             child: Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       _takePhoto();
//                     },
//                     child: Text("Prendre une photo"),
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: TextButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                       _pickImageFromGallery();
//                     },
//                     child: Text("Choisir une photo"),
//                   ),
//                 ),

//                 Center(
//                   child: TextButton(
//                     onPressed: () {
//                       Navigator.pop(context);
//                     },
//                     child: Text("Annuler", style: TextStyle(color: Colors.red)),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     // TODO: implement dispose
//     _controller.dispose();
//     _quillController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Sans nom"),
//         actions: [
//           if (do_and_undo)
//             IconButton(
//               onPressed: () {
//                 if (_historyIndex > 0) {
//                   _undo();
//                 }
//               },
//               icon: Icon(Icons.undo),
//               tooltip: "Annuler",
//             ),
//           if (do_and_undo)
//             IconButton(
//               onPressed: () {
//                 if (_historyIndex < _history.length - 1) {
//                   _redo();
//                 }
//               },
//               icon: Icon(Icons.redo),
//             ),
//           IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
//           can_save ? Icon(Icons.check) : SizedBox.shrink(),
//         ],
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: TextField(
//               decoration: InputDecoration(
//                 border: OutlineInputBorder(borderSide: BorderSide.none),
//                 hintText: "Titre",
//                 hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 22),
//               ),
//             ),
//           ),

//           // Éditeur expansible
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: QuillEditor.basic(
//                 focusNode: _decriptionFocus,
//                 controller: _quillController,
//                 config: QuillEditorConfig(
//                   embedBuilders: FlutterQuillEmbeds.editorBuilders(),
//                   showCursor: true,
//                   placeholder: "Prendre des notes",
//                   autoFocus: true,
//                   expands: true,
//                 ),
//               ),
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.zero,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 Column(
//                   children: [
//                     Tada(
//                       infinite: edit_mode ? true : false,
//                       child: Container(
//                         padding: edit_mode
//                             ? EdgeInsets.all(2)
//                             : EdgeInsets.zero,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.all(Radius.circular(5)),
//                           shape: BoxShape.rectangle,
//                           border: Border.all(
//                             width: edit_mode ? 0.3 : 0,
//                             color: edit_mode
//                                 ? Colors.blueAccent
//                                 : Colors.transparent,
//                           ),
//                         ),
//                         child: IconButton(
//                           onPressed: () {
//                             setState(() {
//                               edit_mode = !edit_mode;
//                               advancedOptions = false;
//                             });
//                           },
//                           icon: Icon(Icons.text_fields),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   child: IconButton(
//                     onPressed: () {
//                       _buildModal();
//                     },
//                     icon: Icon(CupertinoIcons.photo_camera),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () {},
//                   icon: Icon(CupertinoIcons.checkmark_circle),
//                 ),
//                 Container(
//                   padding: advancedOptions
//                       ? EdgeInsets.all(2)
//                       : EdgeInsets.zero,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.all(Radius.circular(5)),
//                     shape: BoxShape.rectangle,
//                     border: Border.all(
//                       width: advancedOptions ? 0.3 : 0,
//                       color: advancedOptions
//                           ? Colors.blueAccent
//                           : Colors.transparent,
//                     ),
//                   ),
//                   child: Tada(
//                     infinite: advancedOptions ? true : false,
//                     child: IconButton(
//                       onPressed: () {
//                         setState(() {
//                           advancedOptions = !advancedOptions;
//                           edit_mode = false;
//                         });
//                       },
//                       icon: Icon(CupertinoIcons.rectangle_grid_1x2),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           edit_mode
//               ? Flexible(
//                   child: QuillSimpleToolbar(
//                     controller: _quillController,
//                     config: QuillSimpleToolbarConfig(
//                       toolbarIconAlignment: WrapAlignment.center,
//                       multiRowsDisplay: true,
//                       // showImageButton: true,
//                       showAlignmentButtons: true,
//                       embedButtons: FlutterQuillEmbeds.toolbarButtons(
//                         imageButtonOptions: QuillToolbarImageButtonOptions(
//                           tooltip: "Ajouter image",
//                           iconData: Icons.camera,
//                         ),
//                       ),
//                     ),
//                   ),
//                 )
//               : SizedBox.shrink(),

//           advancedOptions
//               ? Flexible(
//                   child: Container(
//                     margin: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
//                     child: Wrap(
//                       children: [
//                         _buildAdvancedOptionsObject(
//                           "Tableau",
//                           CupertinoIcons.table_fill,
//                           () {},
//                         ),
//                         _buildAdvancedOptionsObject(
//                           "Convertir",
//                           Icons.voice_chat_outlined,
//                           () {},
//                         ),
//                         _buildAdvancedOptionsObject(
//                           "Enregistrer",
//                           Icons.mic_sharp,
//                           () {},
//                         ),
//                         _buildAdvancedOptionsObject(
//                           "Reconnaissance de texte",
//                           Icons.scanner_sharp,
//                           () {},
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               : SizedBox.shrink(),
//         ],
//       ),
//     );
//   }

//   Widget _buildAdvancedOptionsObject(
//     String title,
//     IconData icon,
//     GestureTapCallback function,
//   ) {
//     return InkWell(
//       onTap: function,
//       child: Container(
//         // width: 15,
//         padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//         margin: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
//         decoration: BoxDecoration(
//           color: Colors.teal.shade100,
//           borderRadius: BorderRadius.all(Radius.circular(8)),
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Padding(padding: EdgeInsets.all(5), child: Icon(icon, size: 14)),
//             Text(
//               title,
//               style: TextStyle(
//                 fontFamily: "monospace",
//                 fontWeight: FontWeight.w100,
//                 fontSize: 13,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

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

  // Fonction pour sauvegarder le contenu du QuillEditor dans un fichier JSON
  Future<void> _saveNote() async {
    if (_controller.text.isEmpty) {
      _showSnackBar("Le titre est obligatoire");
      return;
    }

    final noteBox = Hive.box<Note>('notes');

    try {
      // Récupérer le contenu du QuillEditor sous forme de Delta
      final delta = _quillController.document.toDelta();
      final jsonContent = jsonEncode(delta.toJson());

      // Obtenir le chemin du répertoire local
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/note_${DateTime.now().millisecondsSinceEpoch}.json',
      );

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
      _showSnackBar('Note enregistrée avec succès !');
      setState(() {
        can_save = false; // Désactiver le bouton après la sauvegarde
      });
    } catch (e) {
      _showSnackBar('Erreur lors de l\'enregistrement : $e');
    }
  }

  // Fonction pour insérer une image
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
              child: QuillEditor.basic(
                focusNode: _decriptionFocus,
                controller: _quillController,
                config: QuillEditorConfig(
                  embedBuilders: FlutterQuillEmbeds.editorBuilders(),
                  showCursor: true,
                  placeholder: "Prendre des notes",
                  autoFocus: true,
                  expands: true,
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
                      _saveNote, // Associer la fonction de sauvegarde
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
