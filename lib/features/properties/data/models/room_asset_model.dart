import 'package:hive/hive.dart';

part 'room_asset_model.g.dart';

/// Model for room assets/inventory tracking
@HiveType(typeId: 4)
class RoomAsset {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String? serialNumber;
  @HiveField(3)
  final String? brand;
  @HiveField(4)
  final String condition; // 'Good', 'Fair', 'Damaged', 'Replaced'
  @HiveField(5)
  final String? damageNotes;
  @HiveField(6)
  final String? damagePhotoUrl;
  @HiveField(7)
  final DateTime addedOn;
  @HiveField(8)
  final DateTime? lastInspected;

  RoomAsset({
    required this.id,
    required this.name,
    this.serialNumber,
    this.brand,
    this.condition = 'Good',
    this.damageNotes,
    this.damagePhotoUrl,
    DateTime? addedOn,
    this.lastInspected,
  }) : addedOn = addedOn ?? DateTime.now();

  RoomAsset copyWith({
    String? id,
    String? name,
    String? serialNumber,
    String? brand,
    String? condition,
    String? damageNotes,
    String? damagePhotoUrl,
    DateTime? addedOn,
    DateTime? lastInspected,
  }) {
    return RoomAsset(
      id: id ?? this.id,
      name: name ?? this.name,
      serialNumber: serialNumber ?? this.serialNumber,
      brand: brand ?? this.brand,
      condition: condition ?? this.condition,
      damageNotes: damageNotes ?? this.damageNotes,
      damagePhotoUrl: damagePhotoUrl ?? this.damagePhotoUrl,
      addedOn: addedOn ?? this.addedOn,
      lastInspected: lastInspected ?? this.lastInspected,
    );
  }
}
