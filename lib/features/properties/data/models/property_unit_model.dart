class PropertyUnit {
  final String id;
  final String propertyId;
  final String unitNumber;
  final String type; // 'room', 'bed', etc.
  final int floor;
  final double rentAmount;
  final String status; // 'Vacant', 'Occupied', 'Maintenance'
  final String? parentId; // if bed, parent room id
  final String? tenantId; // current tenant
  final List<String> amenities;

  PropertyUnit({
    required this.id,
    required this.propertyId,
    required this.unitNumber,
    required this.type,
    required this.floor,
    required this.rentAmount,
    required this.status,
    this.parentId,
    this.tenantId,
    this.amenities = const [],
  });

  factory PropertyUnit.fromJson(Map<String, dynamic> json) {
    return PropertyUnit(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      unitNumber: json['unit_number']?.toString() ?? '',
      type: json['type'] ?? 'room',
      floor: json['floor'] ?? 1,
      rentAmount: (json['rent_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'Vacant',
      parentId: json['parent_id']?.toString(),
      tenantId: json['current_tenant'] != null
          ? json['current_tenant']['id']?.toString()
          : json['current_tenant_id']?.toString(),
      amenities: json['amenities'] != null
          ? List<String>.from(json['amenities'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'unit_number': unitNumber,
      'type': type,
      'floor': floor,
      'rent_amount': rentAmount,
      'status': status,
      'parent_id': parentId,
      'amenities': amenities,
    };
  }
}
