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
  Note({required this.id, this.titre, required this.note});
}
