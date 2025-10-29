import 'package:bloc/models/tache.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/note.dart';
import '../models/dossier.dart';

class LongPressModel with ChangeNotifier {
  bool _longPress = false;
  bool _restart = false;
  // image sélectionnée dans le foldersPage.
  String _selectedChemin = "";
  String get chemin => _selectedChemin;
  void updateSelectedChemin(String newValue) {
    _selectedChemin = newValue;

    notifyListeners();
  }

  // selectedFolder est l'attribut qui permet de récupérer l'id  du dossier.
  int _selectedFolderId = 0;
  int get selectedFolderId => _selectedFolderId;

  void updateSelectedFolderId(int folder) {
    _selectedFolderId = folder;
  }

  // selectedFolder est l'attribut qui permet de récupérer l'id  du dossier.
  Dossier? _selectedFolder;
  Dossier? get selectedFolder => _selectedFolder;

  void updateSelectedFolder(Dossier folder) {
    _selectedFolder = folder;
    // Un dossier étant sélectionné, on s'assure que les autres modes sont désactivés
    _isViewingLocked = false;
    _deletedNote = false;
    notifyListeners();
  }

  void deleteSelectedFolder() {
    _selectedFolder = null;
    notifyListeners();
  }

  bool? _deletedNote;
  bool? get deletedNote => _deletedNote;
  void updateDeletedNote(bool newValue) {
    _deletedNote = newValue;
    // La corbeille étant sélectionnée, on s'assure que les autres modes sont désactivés
    if (newValue) {
      _isViewingLocked = false;
      _selectedFolder = null;
    }
    notifyListeners();
  }

  bool _isViewingLocked = false;
  bool get isViewingLocked => _isViewingLocked;

  void updateViewingLocked(bool isLocked) {
    _isViewingLocked = isLocked;
    // Quand on active/désactive le mode vérouillé, on désactive les autres modes
    if (isLocked) {
      _selectedFolder = null;
      _deletedNote = false;
    }
    notifyListeners();
  }

  //liste des dossiers
  List<Dossier> _folders = Hive.box<Dossier>('dossiers').values.toList();
  List<Dossier> get folders => _folders;

  void updateFoldersList() {
    _folders = Hive.box<Dossier>('dossiers').values.toList();
    notifyListeners();
  }

  // List<Dossier> getFolders() {
  //   final folders = Hive.box<Dossier>('dossiers').values.toList();
  //    folders;
  //   notifyListeners();
  // }

  // case à cocher complète
  bool _allItemsSelected = false;
  List<Tache> _allItems = [];
  List<Tache> _selectedItems = [];

  bool get longPress => _longPress;
  bool get restart => _restart;
  // case à cocher complète

  bool get allItemsSelected => _allItemsSelected;
  List<Tache> get selectedItems => _selectedItems;
  int get selectedItemsCount => _selectedItems.length;
  List<Tache> get allItems => _allItems;

  List<Tache> getallItems() {
    var taskBox = Hive.box<Tache>('taches');
    _allItems = taskBox.values.toList();

    return _allItems;
  }

  // Vrai si tous les éléments sont sélectionnés
  bool get areAllSelected =>
      _allItems.isNotEmpty && _selectedItems.length == _allItems.length;

  void updateLongPress(bool longPressNewValue) {
    _longPress = longPressNewValue;
    if (!_longPress) {
      _selectedItems.clear(); // Vider la sélection à la désactivation
    }
    notifyListeners();
  }

  void updateRestart(bool restartValue) {
    _restart = restartValue;
    notifyListeners();
  }

  // case à cocher complète
  void updateAllItemsSelected(bool allItemsSelected) {
    _allItemsSelected = !allItemsSelected;

    notifyListeners();
  }

  // Met à jour la liste de tous les éléments disponibles pour la sélection
  void setAllItems(List<Tache> items) {
    _allItems = items;
    notifyListeners();
  }

  // Ajoute ou retire un élément de la sélection
  void toggleSelection(Tache item) {
    if (_selectedItems.contains(item)) {
      _selectedItems.remove(item);
    } else {
      _selectedItems.add(item);
    }
    notifyListeners();
  }

  // Sélectionne tous les éléments
  void selectAll() {
    _selectedItems = List.from(_allItems);
    notifyListeners();
  }

  // Désélectionne tous les éléments
  void clearSelection() {
    _selectedItems.clear();
    notifyListeners();
  }

  // Vérifie si un élément est sélectionné
  bool isSelected(Tache item) {
    return _selectedItems.contains(item);
  }

  int selectedTaskNumbers() {
    return _selectedItems.length;
  }

  // void deleteSelectedTasks(List<Tache> taches) async {
  //   var taskBox = Hive.box<Tache>('taches');
  //   for (int i = 0; i < taches.length; i++) {
  //     // _selectedItems.remove(taches[i]);
  //     await taskBox.delete(taches[i]);
  //   }
  //   _restart = true;
  //   notifyListeners();
  // }

  void deleteSelectedTasks(List<Tache> tachesToDelete) async {
    var taskBox = Hive.box<Tache>('taches');
    final Map<dynamic, Tache> tasksMap = taskBox.toMap();
    final Set<int> idsToDelete = !_allItemsSelected
        ? tachesToDelete.map((t) => t.id).toSet()
        : getallItems().map((t) => t.id).toSet();
    final List<dynamic> keysToDelete = [];

    tasksMap.forEach((key, task) {
      if (idsToDelete.contains(task.id)) {
        keysToDelete.add(key);
      }
    });

    for (var key in keysToDelete) {
      await taskBox.delete(key);
    }

    _restart = true;
    notifyListeners();
  }

  bool _longPressNote = false;
  bool _allItemsSelectedNote = false;
  List<Note> _allNotes = [];
  List<Note> _selectedNotes = [];

  bool get longPressNote => _longPressNote;
  bool get allItemsSelectedNote => _allItemsSelectedNote;
  List<Note> get selectedNotes => _selectedNotes;
  int get selectedNotesCount => _selectedNotes.length;
  List<Note> get allNotes => _allNotes;

  List<Note> getAllNotes() {
    var noteBox = Hive.box<Note>('notes');
    _allNotes = noteBox.values.toList();
    return _allNotes;
  }

  bool get areAllNotesSelected =>
      _allNotes.isNotEmpty && _selectedNotes.length == _allNotes.length;

  void updateLongPressNote(bool longPressNewValue) {
    _longPressNote = longPressNewValue;
    if (!_longPressNote) {
      _selectedNotes.clear();
    }
    notifyListeners();
  }

  void setAllNotes(List<Note> notes) {
    _allNotes = notes;
    notifyListeners();
  }

  void toggleSelectionNote(Note note) {
    if (_selectedNotes.contains(note)) {
      _selectedNotes.remove(note);
    } else {
      _selectedNotes.add(note);
    }
    notifyListeners();
  }

  void selectAllNotes() {
    _selectedNotes = List.from(_allNotes);
    notifyListeners();
  }

  void clearSelectionNotes() {
    _selectedNotes.clear();
    notifyListeners();
  }

  bool isSelectedNote(Note note) {
    return _selectedNotes.contains(note);
  }

  void deleteSelectedNotes() async {
    var noteBox = Hive.box<Note>('notes');
    final Map<dynamic, Note> notesMap = noteBox.toMap();
    final Set<int> idsToDelete = _selectedNotes.map((n) => n.id).toSet();
    final List<dynamic> keysToDelete = [];

    notesMap.forEach((key, note) {
      if (idsToDelete.contains(note.id)) {
        keysToDelete.add(key);
      }
    });

    for (var key in keysToDelete) {
      final note = await noteBox.get(key);
      if (note!.deleted != null) {
        note.deleted = true;
        noteBox.put(key, note);
      }
      // await noteBox.delete(key);
    }

    _selectedNotes.clear();
    _longPressNote = false;
    notifyListeners();
  }

  int getFoldersLength() {
    return Hive.box<Dossier>('dossiers').values.length;
  }
}
