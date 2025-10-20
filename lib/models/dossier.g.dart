// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DossierAdapter extends TypeAdapter<Dossier> {
  @override
  final int typeId = 2;

  @override
  Dossier read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Dossier(
      id: fields[0] as int,
      nom: fields[1] as String,
      chemin: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Dossier obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nom)
      ..writeByte(2)
      ..write(obj.chemin);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DossierAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
