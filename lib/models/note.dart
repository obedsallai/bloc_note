import 'package:hive/hive.dart';
part 'note.g.dart';

@HiveType(typeId: 1)
class Note {
  @HiveField(0)
  int id;
  @HiveField(1)
  String? titre;
  @HiveField(2)
  String note;
  @HiveField(3)
  int? dossierId;

  @HiveField(4)
  bool deleted = false;

  @HiveField(5)
  bool isLocked = false;
  
  Note({
    required this.id,
    this.titre,
    required this.note,
    this.dossierId,
    required this.deleted,
    this.isLocked = false,
  });
}
