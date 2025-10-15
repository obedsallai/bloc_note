// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tache.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TacheAdapter extends TypeAdapter<Tache> {
  @override
  final int typeId = 0;

  @override
  Tache read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Tache(
      nom: fields[1] as String,
      date: fields[2] as DateTime?,
      id: fields[0] as int,
      heure: fields[3] as TimeOfDay?,
      termine: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Tache obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nom)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.heure)
      ..writeByte(4)
      ..write(obj.termine);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TacheAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
