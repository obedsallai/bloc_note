import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bloc/models/note.dart';
import 'package:bloc/pages/note_viewer_page.dart';
import 'package:hive/hive.dart';
import "package:animate_do/animate_do.dart";

class RechercherNote extends StatefulWidget {
  const RechercherNote({super.key});

  @override
  State<RechercherNote> createState() => _RechercherNoteState();
}

class _RechercherNoteState extends State<RechercherNote> {
  final TextEditingController _searchController = TextEditingController();
  List<Note> _notes = [];
  List<Note> _notesFiltrees = [];

  @override
  void initState() {
    super.initState();
    _notes = Hive.box<Note>('notes').values.toList();
    _notesFiltrees = _notes;
  }

  void _filtrerNotes(String query) {
    final filtered = _notes.where((note) {
      final titleLower = note.titre?.toLowerCase() ?? '';
      final searchLower = query.toLowerCase();
      return titleLower.contains(searchLower);
    }).toList();

    setState(() {
      _notesFiltrees = filtered;
    });
  }

  Widget _buildResult() {
    return ListView.builder(
      itemCount: _notesFiltrees.length,
      itemBuilder: (context, index) {
        final note = _notesFiltrees[index];
        return FadeInLeft(
          child: Container(
            padding: EdgeInsets.all(8.0),
            margin: EdgeInsets.all(8.0),
            decoration: BoxDecoration(color: Colors.teal.shade50),
            child: ListTile(
              leading: Icon(Icons.note_alt_sharp, color: Colors.teal.shade300),
              title: Text(note.titre ?? 'Sans titre'),
              trailing: Icon(
                Icons.arrow_forward_ios_sharp,
                size: 16,
                color: Colors.teal.shade200,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NoteViewerPage(note: note),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 245, 238, 238), // Fond blanc propre

      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 245, 238, 238),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            filled: true,
            hintText: "Rechercher une note...",
            prefixIcon: const Icon(Icons.search),
            prefixIconColor: Colors.teal.shade200,
            hintStyle: TextStyle(color: Colors.teal.shade200),
            fillColor: Colors.grey.shade200,
            border: const OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.cancel_sharp),
              color: Colors.teal.shade200,
              onPressed: () {
                _searchController.clear();
                _filtrerNotes('');
              },
            ),
          ),
          onChanged: _filtrerNotes,
        ),
      ),
      body: _buildResult(),
    );
  }
}
