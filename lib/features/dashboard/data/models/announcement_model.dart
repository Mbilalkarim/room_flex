import 'package:hive/hive.dart';

part 'announcement_model.g.dart';

/// Model for community announcements / notice board
@HiveType(typeId: 6)
class Announcement {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String body;
  @HiveField(3)
  final String? propertyId; // null = all properties
  @HiveField(4)
  final String priority; // 'Normal', 'Important', 'Urgent'
  @HiveField(5)
  final DateTime createdAt;
  @HiveField(6)
  final DateTime? expiresAt;
  @HiveField(7)
  final bool isActive;
  @HiveField(8)
  final String? createdBy;

  Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.propertyId,
    this.priority = 'Normal',
    DateTime? createdAt,
    this.expiresAt,
    this.isActive = true,
    this.createdBy,
  }) : createdAt = createdAt ?? DateTime.now();

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    String? propertyId,
    String? priority,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isActive,
    String? createdBy,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      propertyId: propertyId ?? this.propertyId,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      body:
          json['content'] ??
          json['body'] ??
          '', // Handle both keys just in case
      propertyId: json['property_id']?.toString(),
      priority: json['priority'] ?? 'Normal',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'])
          : null,
      isActive: json['is_active'] ?? true,
      createdBy: json['created_by']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': body,
      'property_id': propertyId,
      'priority': priority,
      'is_active': isActive,
      'expires_at': expiresAt?.toIso8601String(),
    };
  }
}
