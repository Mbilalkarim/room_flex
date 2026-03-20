// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'properties_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PropertyAdapter extends TypeAdapter<Property> {
  @override
  final int typeId = 0;

  @override
  Property read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Property(
      id: fields[0] as String,
      name: fields[1] as String,
      address: fields[2] as String?,
      city: fields[3] as String?,
      pin: fields[4] as String?,
      contact: fields[5] as String?,
      description: fields[6] as String?,
      category: fields[7] as String?,
      images: (fields[8] as List).cast<String>(),
      amenities: (fields[9] as List).cast<String>(),
      floors: (fields[10] as List).cast<PropertyFloor>(),
      type: fields[11] as PropertyType,
    );
  }

  @override
  void write(BinaryWriter writer, Property obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.city)
      ..writeByte(4)
      ..write(obj.pin)
      ..writeByte(5)
      ..write(obj.contact)
      ..writeByte(6)
      ..write(obj.description)
      ..writeByte(7)
      ..write(obj.category)
      ..writeByte(8)
      ..write(obj.images)
      ..writeByte(9)
      ..write(obj.amenities)
      ..writeByte(10)
      ..write(obj.floors)
      ..writeByte(11)
      ..write(obj.type);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyFloorAdapter extends TypeAdapter<PropertyFloor> {
  @override
  final int typeId = 1;

  @override
  PropertyFloor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyFloor(
      floorNumber: fields[0] as int,
      floorName: fields[1] as String,
      rooms: (fields[2] as List).cast<PropertyRoom>(),
      isEmptyHall: fields[3] as bool,
      hallArea: fields[4] as double?,
      assignedTenantId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PropertyFloor obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.floorNumber)
      ..writeByte(1)
      ..write(obj.floorName)
      ..writeByte(2)
      ..write(obj.rooms)
      ..writeByte(3)
      ..write(obj.isEmptyHall)
      ..writeByte(4)
      ..write(obj.hallArea)
      ..writeByte(5)
      ..write(obj.assignedTenantId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyFloorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyRoomAdapter extends TypeAdapter<PropertyRoom> {
  @override
  final int typeId = 2;

  @override
  PropertyRoom read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyRoom(
      roomNumber: fields[0] as int,
      name: fields[1] as String?,
      beds: (fields[2] as List).cast<PropertyBed>(),
      area: fields[3] as double?,
      assignedTenantId: fields[4] as String?,
      assets: (fields[5] as List).cast<RoomAsset>(),
      roomType: fields[6] == null ? RoomType.bedroom : fields[6] as RoomType,
    );
  }

  @override
  void write(BinaryWriter writer, PropertyRoom obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.roomNumber)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.beds)
      ..writeByte(3)
      ..write(obj.area)
      ..writeByte(4)
      ..write(obj.assignedTenantId)
      ..writeByte(5)
      ..write(obj.assets)
      ..writeByte(6)
      ..write(obj.roomType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyRoomAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyBedAdapter extends TypeAdapter<PropertyBed> {
  @override
  final int typeId = 3;

  @override
  PropertyBed read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyBed(
      bedNumber: fields[0] as int,
      name: fields[1] as String?,
      assignedTenantId: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PropertyBed obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.bedNumber)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.assignedTenantId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyBedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RoomTypeAdapter extends TypeAdapter<RoomType> {
  @override
  final int typeId = 5;

  @override
  RoomType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RoomType.bedroom;
      case 1:
        return RoomType.shop;
      case 2:
        return RoomType.hall;
      case 3:
        return RoomType.kitchen;
      case 4:
        return RoomType.office;
      case 5:
        return RoomType.other;
      default:
        return RoomType.bedroom;
    }
  }

  @override
  void write(BinaryWriter writer, RoomType obj) {
    switch (obj) {
      case RoomType.bedroom:
        writer.writeByte(0);
        break;
      case RoomType.shop:
        writer.writeByte(1);
        break;
      case RoomType.hall:
        writer.writeByte(2);
        break;
      case RoomType.kitchen:
        writer.writeByte(3);
        break;
      case RoomType.office:
        writer.writeByte(4);
        break;
      case RoomType.other:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyTypeAdapter extends TypeAdapter<PropertyType> {
  @override
  final int typeId = 6;

  @override
  PropertyType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PropertyType.building;
      case 1:
        return PropertyType.house;
      default:
        return PropertyType.building;
    }
  }

  @override
  void write(BinaryWriter writer, PropertyType obj) {
    switch (obj) {
      case PropertyType.building:
        writer.writeByte(0);
        break;
      case PropertyType.house:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
