import 'package:hive/hive.dart';
part 'dossier.g.dart';
@HiveType(typeId: 2)
class Dossier {
  @HiveField(0)
  final int id;
  @HiveField(1)
  final String nom;
  @HiveField(2)
  final String chemin;
  Dossier({required this.id, required this.nom, required this.chemin});
}
