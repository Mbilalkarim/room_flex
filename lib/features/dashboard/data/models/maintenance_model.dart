class MaintenanceRequest {
  final String id;
  final String propertyId;
  final String? unitId;
  final String title;
  final String description;
  final String priority; // 'low', 'medium', 'high'
  final String status; // 'pending', 'in_progress', 'completed'
  final DateTime? scheduledDate;
  final double? cost;
  final List<String> images;
  final DateTime createdAt;

  MaintenanceRequest({
    required this.id,
    required this.propertyId,
    this.unitId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.scheduledDate,
    this.cost,
    this.images = const [],
    required this.createdAt,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequest(
      id: json['id']?.toString() ?? '',
      propertyId: json['property_id']?.toString() ?? '',
      unitId: json['unit_id']?.toString(),
      title: json['title'] ?? 'Maintenance Request',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'pending',
      scheduledDate: json['scheduled_date'] != null
          ? DateTime.tryParse(json['scheduled_date'])
          : null,
      cost: (json['cost'] as num?)?.toDouble(),
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'unit_id': unitId,
      'title': title,
      'description': description,
      'priority': priority,
      'status': status,
      'scheduled_date': scheduledDate?.toIso8601String(),
      'cost': cost,
      'images': images,
    };
  }
}
