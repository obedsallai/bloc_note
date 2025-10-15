import './note.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

class LongPressNoteModel with ChangeNotifier {
  bool _longPressNote = false;
  bool _allItemsSelected = false;
  List<Note> _selectedItems = [];

  bool get longPressNote => _longPressNote;
  bool get allItemsSelected => _allItemsSelected;
  List<Note> get selectedItems => _selectedItems;

  void updateLongPressNoteStatus(bool newValueLongPressNoteStatus) {
    if (_longPressNote != newValueLongPressNoteStatus) {
      _longPressNote = newValueLongPressNoteStatus;
    }
    notifyListeners();
  }

  void updateAllNoteItemStatus(bool newValueAllNoteItemStatus) {
    if (_allItemsSelected != newValueAllNoteItemStatus) {
      _allItemsSelected = newValueAllNoteItemStatus;
    }
    notifyListeners();
  }

  // Vérifie si un élément est sélectionné
  bool isSelected(Note item) {
    return _selectedItems.contains(item);
  }

  // Ajoute ou retire un élément de la sélection
  void toggleSelection(Note item) {
    if (_selectedItems.contains(item)) {
      _selectedItems.remove(item);
    } else {
      _selectedItems.add(item);
    }
    notifyListeners();
  }
}
