import 'dart:io';
import 'dart:convert';
import 'package:bloc/pages/folders.dart';
import 'package:bloc/pages/new_note.dart';
import 'package:bloc/pages/rechercher_notes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../pages/note_viewer_page.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';
import '../models/longpress.dart';
import 'package:lottie/lottie.dart';
import 'package:animate_do/animate_do.dart';

class NotePage extends StatefulWidget {
  const NotePage({super.key});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    context.read<LongPressModel>().updateLongPressNote(false);
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _buildNotes(
    BuildContext context,
    List<Note> notes,
    LongPressModel longPressModel,
  ) {
    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              "assets/pen.json",
              width: double.infinity / 2,
              height: MediaQuery.of(context).size.height / 6,
            ),
            Padding(
              padding: EdgeInsets.only(top: 5),
              child: Text(
                "Ajouter une nouvelle note",
                style: TextStyle(
                  color: Colors.teal.shade400,
                  fontFamily: "monospace",
                ),
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final specificNote = notes[index];
        final isSelected = longPressModel.isSelectedNote(specificNote);

        return ListTile(
          leading: Icon(Icons.note_alt_sharp, color: Colors.teal.shade300),
          title: (specificNote.titre != null)
              ? Text(
                  specificNote.titre!,
                  style: TextStyle(fontFamily: "monospace"),
                )
              : SizedBox.shrink(),
          trailing: longPressModel.longPressNote
              ? Checkbox(
                  value: isSelected,
                  onChanged: (bool? value) {
                    longPressModel.toggleSelectionNote(specificNote);
                  },
                  activeColor: Colors.teal.shade400,
                  checkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                )
              : Icon(
                  Icons.arrow_forward_ios_sharp,
                  size: 14,
                  color: Colors.grey.shade300,
                ),
          onTap: () async {
            if (longPressModel.longPressNote) {
              longPressModel.toggleSelectionNote(specificNote);
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NoteViewerPage(note: specificNote),
                ),
              );
            }
          },
          onLongPress: () {
            if (!longPressModel.longPressNote) {
              longPressModel.updateLongPressNote(true);
            }
            longPressModel.toggleSelectionNote(specificNote);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LongPressModel>(
      builder: (context, longPressModel, child) {
        return Scaffold(
          backgroundColor: Color.fromARGB(
            255,
            245,
            238,
            238,
          ), // Fond blanc propre

          appBar: longPressModel.longPressNote
              ? AppBar(
                  backgroundColor: Color.fromARGB(
                    255,
                    245,
                    238,
                    238,
                  ), // Fond blanc propre

                  title: Text(
                    '${longPressModel.selectedNotesCount} sélectionnée(s)',
                  ),
                  leading: IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () {
                      longPressModel.updateLongPressNote(false);
                    },
                  ),
                )
              : null,
          body: ValueListenableBuilder(
            valueListenable: Hive.box<Note>('notes').listenable(),
            builder: (context, Box<Note> box, _) {
              final allNotes = box.values.toList();
              final selectedFolder = longPressModel.selectedFolder;

              List<Note> filteredNotes;

              // NOUVELLE LOGIQUE DE FILTRAGE
              if (longPressModel.isViewingLocked) {
                // 1. Mode verrouillé : montrer uniquement les notes verrouillées
                filteredNotes = allNotes
                    .where((note) => note.isLocked)
                    .toList();
              } else if (longPressModel.deletedNote == true) {
                // 2. Mode corbeille : montrer les notes supprimées
                filteredNotes = allNotes
                    .where((note) => note.deleted == true)
                    .toList();
              } else if (selectedFolder != null) {
                // 3. Mode dossier : montrer les notes du dossier sélectionné
                filteredNotes = allNotes
                    .where(
                      (note) =>
                          note.dossierId == selectedFolder.id &&
                          note.deleted == false,
                    )
                    .toList();
              } else {
                // 4. Par défaut : montrer toutes les notes non supprimées et non verrouillées
                filteredNotes = allNotes
                    .where((note) => note.deleted == false && !note.isLocked)
                    .toList();
              }

              context.read<LongPressModel>().setAllNotes(filteredNotes);
              return SingleChildScrollView(
                child: Column(
                  children: [
                    if (!longPressModel.longPressNote)
                      Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: InkWell(
                          onTap: () async {
                            longPressModel.updateDeletedNote(false);
                            final response = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FoldersPage(),
                              ),
                            );

                            if (response.runtimeType == int) {
                              longPressModel.updateSelectedFolderId(response);
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Text(
                                  longPressModel.isViewingLocked
                                      ? "Verrouillé"
                                      : ((longPressModel.deletedNote != null) &&
                                            (longPressModel.deletedNote! ==
                                                true))
                                      ? "Supprimées récemment"
                                      : longPressModel.selectedFolder?.nom ??
                                            "Toutes les notes",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontFamily: "monospace",
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 5),
                                child: Icon(
                                  Icons.arrow_drop_down_sharp,
                                  color: Colors.teal.shade300,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (!longPressModel.longPressNote)
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RechercherNote(),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 10,
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 10,
                              ),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(20),
                                ),
                                border: Border.all(width: 0.5),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Icon(
                                      Icons.search_sharp,
                                      color: Colors.teal.shade200,
                                    ),
                                  ),
                                  Text(
                                    "Rechercher",
                                    style: TextStyle(
                                      color: Colors.teal.shade200,
                                      fontFamily: "monospace",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ((longPressModel.deletedNote != null) &&
                            (longPressModel.deletedNote! == true))
                        ? Text(
                            "Les notes seront supprimées définitivement dans 30 jours.",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 12,
                            ),
                          )
                        : SizedBox.shrink(),
                    Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: _buildNotes(
                        context,
                        filteredNotes,
                        longPressModel,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: longPressModel.longPressNote
                ? Colors.red
                : Colors.white,
            onPressed: () {
              if (longPressModel.longPressNote) {
                longPressModel.deleteSelectedNotes();
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NewNotePage()),
                );
              }
            },
            child: longPressModel.longPressNote
                ? Icon(CupertinoIcons.trash, color: Colors.white)
                : Icon(Icons.add, color: Colors.blueAccent),
          ),
        );
      },
    );
  }
}
