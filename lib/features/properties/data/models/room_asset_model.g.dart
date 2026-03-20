// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_asset_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoomAssetAdapter extends TypeAdapter<RoomAsset> {
  @override
  final int typeId = 4;

  @override
  RoomAsset read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoomAsset(
      id: fields[0] as String,
      name: fields[1] as String,
      serialNumber: fields[2] as String?,
      brand: fields[3] as String?,
      condition: fields[4] as String,
      damageNotes: fields[5] as String?,
      damagePhotoUrl: fields[6] as String?,
      addedOn: fields[7] as DateTime?,
      lastInspected: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, RoomAsset obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.serialNumber)
      ..writeByte(3)
      ..write(obj.brand)
      ..writeByte(4)
      ..write(obj.condition)
      ..writeByte(5)
      ..write(obj.damageNotes)
      ..writeByte(6)
      ..write(obj.damagePhotoUrl)
      ..writeByte(7)
      ..write(obj.addedOn)
      ..writeByte(8)
      ..write(obj.lastInspected);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomAssetAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
