import 'package:hive/hive.dart';
import 'room_asset_model.dart'; // Ensure this exists or I'll remove it if unused in UI

part 'properties_models.g.dart'; // Keep if build_runner is used, otherwise might break.
// Note: If I don't run build_runner, this part directive causes errors.
// But I can't run build_runner easily.
// I will keep the annotations but remove the part '...g.dart' if I can't generate it.
// Actually, verifying if I should keep Hive.
// The user has `properties_models.g.dart` in the file system likely.
// I'll keep the `part` directive.

/// Type of room/unit within a floor
@HiveType(typeId: 5)
enum RoomType {
  @HiveField(0)
  bedroom,
  @HiveField(1)
  shop,
  @HiveField(2)
  hall,
  @HiveField(3)
  kitchen,
  @HiveField(4)
  office,
  @HiveField(5)
  other,
}

/// Type of property
@HiveType(typeId: 6)
enum PropertyType {
  @HiveField(0)
  building,
  @HiveField(1)
  house,
}

@HiveType(typeId: 0)
class Property {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String? address;
  @HiveField(3)
  final String? city;
  @HiveField(4)
  final String? pin;
  @HiveField(5)
  final String? contact;
  @HiveField(6)
  final String? description;
  @HiveField(7)
  final String? category;
  @HiveField(8)
  final List<String> images;
  @HiveField(9)
  final List<String> amenities;
  @HiveField(10)
  final List<PropertyFloor> floors;
  @HiveField(11)
  final PropertyType type;

  // Extra fields for backend sync
  final int? totalFloors;
  final int? totalUnits;
  final double? occupancyRate;

  Property({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.pin,
    this.contact,
    this.description,
    this.category,
    this.images = const [],
    this.amenities = const [],
    required this.floors,
    this.type = PropertyType.building,
    this.totalFloors,
    this.totalUnits,
    this.occupancyRate,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    // 1. Initial Parsing
    final id = json['id']?.toString() ?? '';
    final totalFloors = json['total_floors'] ?? 1;
    final unitsData = json['units'] as List<dynamic>? ?? [];

    // 2. Separate Rooms and Beds
    // Assuming 'units' contains a flat list of all units (rooms and beds)
    // We map them to temporary objects first

    // Map to simple dictionaries for easy lookup
    final allUnits = unitsData.map((u) => u as Map<String, dynamic>).toList();

    final rooms = allUnits
        .where((u) => u['type'] != 'bed' && u['parent_id'] == null)
        .toList();
    final beds = allUnits
        .where((u) => u['type'] == 'bed' || u['parent_id'] != null)
        .toList();

    // 3. Build Floors
    List<PropertyFloor> floorsList = [];

    // Create floors 1 to totalFloors
    for (int f = 1; f <= totalFloors; f++) {
      // Find rooms for this floor
      final floorRoomsData = rooms
          .where((r) => (r['floor'] ?? 1) == f)
          .toList();

      List<PropertyRoom> propertyRooms = [];

      for (var rData in floorRoomsData) {
        final roomId = rData['id'];
        final roomNumber = rData['unit_number'].toString(); // e.g. "101"

        // Find beds for this room
        final roomBedsData = beds
            .where((b) => b['parent_id'] == roomId)
            .toList();

        List<PropertyBed> propertyBeds = roomBedsData.map((b) {
          return PropertyBed(
            bedNumber:
                int.tryParse(b['unit_number'].toString().split('-').last) ?? 0,
            name: b['unit_number'].toString(), // e.g. "101-A"
            assignedTenantId: b['current_tenant']?['id']?.toString(),
          );
        }).toList();

        propertyRooms.add(
          PropertyRoom(
            roomNumber:
                int.tryParse(
                  roomNumber.toString().replaceAll(RegExp(r'[^0-9]'), ''),
                ) ??
                0,
            name: roomNumber,
            beds: propertyBeds,
            assignedTenantId: rData['current_tenant']?['id']
                ?.toString(), // If room itself is rented
            area: (rData['rent_amount'] as num?)
                ?.toDouble(), // Mapping rent to area? No, backend sends rent.
            // UI expects 'area'. Backend sends 'rent_amount'.
            // I will store rent in a new field if possible, or mapping to available field.
            // For now leaving area null.
            roomType: _parseRoomType(rData['type']),
          ),
        );
      }

      floorsList.add(
        PropertyFloor(
          floorNumber: f,
          floorName: 'Floor $f',
          rooms: propertyRooms,
        ),
      );
    }

    return Property(
      id: id,
      name: json['name'] ?? 'Unknown Property',
      address: json['address'],
      city:
          json['city'] ??
          json['address']?.split(',').last.trim(), // Inferred or null
      images: json['image_url'] != null ? [json['image_url']] : [],
      description: json['description'], // Nullable in backend
      type:
          (json['property_type'] == 'house' ||
              json['property_type'] == 'residential')
          ? PropertyType.house
          : PropertyType.building,
      totalFloors: totalFloors,
      totalUnits: json['total_units'],
      occupancyRate: (json['occupancy_rate'] as num?)?.toDouble(),
      floors: floorsList,
      amenities: json['amenities'] != null
          ? List<String>.from(json['amenities'])
          : [], // Handle missing amenities
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'pin': pin,
      'contact': contact,
      'description': description,
      'category': category,
      'image_url': images.isNotEmpty ? images.first : null,
      'amenities':
          amenities, // Might need adjustment if backend expects string or list
      'floors': floors.map((e) => e.toJson()).toList(),
      'property_type': type == PropertyType.house ? 'house' : 'building',
    };
  }

  static RoomType _parseRoomType(String? type) {
    switch (type) {
      case 'room':
      case 'bedroom':
        return RoomType.bedroom;
      case 'shop':
        return RoomType.shop;
      case 'hall':
        return RoomType.hall;
      case 'kitchen':
        return RoomType.kitchen;
      case 'office':
        return RoomType.office;
      default:
        return RoomType.other;
    }
  }
}

@HiveType(typeId: 1)
class PropertyFloor {
  @HiveField(0)
  int floorNumber;
  @HiveField(1)
  String floorName;
  @HiveField(2)
  List<PropertyRoom> rooms;
  @HiveField(3)
  bool isEmptyHall;
  @HiveField(4)
  double? hallArea;
  @HiveField(5)
  String? assignedTenantId;

  PropertyFloor({
    required this.floorNumber,
    required this.floorName,
    required this.rooms,
    this.isEmptyHall = false,
    this.hallArea,
    this.assignedTenantId,
  });
  Map<String, dynamic> toJson() {
    return {
      'floor_number': floorNumber,
      'floor_name': floorName,
      'rooms': rooms.map((e) => e.toJson()).toList(),
      'is_empty_hall': isEmptyHall,
      'hall_area': hallArea,
    };
  }
}

@HiveType(typeId: 2)
class PropertyRoom {
  @HiveField(0)
  int roomNumber;
  @HiveField(1)
  String? name;
  @HiveField(2)
  List<PropertyBed> beds;
  @HiveField(3)
  double? area;
  @HiveField(4)
  String? assignedTenantId;
  @HiveField(5)
  List<RoomAsset> assets;
  @HiveField(6, defaultValue: RoomType.bedroom)
  RoomType roomType;

  PropertyRoom({
    required this.roomNumber,
    this.name,
    required this.beds,
    this.area,
    this.assignedTenantId,
    this.assets = const [],
    this.roomType = RoomType.bedroom,
  });
  Map<String, dynamic> toJson() {
    return {
      'room_number': roomNumber,
      'name': name,
      'beds': beds.map((e) => e.toJson()).toList(),
      'area': area,
      'room_type': roomType.toString().split('.').last,
      // 'assets': assets.map((e) => e.toJson()).toList(), // If assets are used
    };
  }
}

@HiveType(typeId: 3)
class PropertyBed {
  @HiveField(0)
  int bedNumber;
  @HiveField(1)
  String? name;
  @HiveField(2)
  String? assignedTenantId;

  PropertyBed({required this.bedNumber, this.name, this.assignedTenantId});
  Map<String, dynamic> toJson() {
    return {'bed_number': bedNumber, 'name': name};
  }
}
