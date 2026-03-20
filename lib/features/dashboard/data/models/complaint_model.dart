import 'package:intl/intl.dart';

enum ComplaintStatus { pending, inProgress, resolved, rejected }

class Complaint {
  final int id;
  final String title;
  final String description;
  final String category;
  final String status;
  final List<String> imageUrls;
  final String? adminRemarks;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final String? tenantName;
  final String? propertyName;
  final String? assigneeName;

  Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    this.imageUrls = const [],
    this.adminRemarks,
    this.resolvedAt,
    required this.createdAt,
    this.tenantName,
    this.propertyName,
    this.assigneeName,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      status: json['status'] ?? 'pending',
      imageUrls: List<String>.from(json['image_urls'] ?? []),
      adminRemarks: json['admin_remarks'],
      resolvedAt: json['resolved_at'] != null
          ? DateTime.parse(json['resolved_at'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      tenantName: json['tenant']?['user']?['name'],
      propertyName: json['property']?['name'],
      assigneeName: json['assignee']?['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'status': status,
      'image_urls': imageUrls,
      'admin_remarks': adminRemarks,
      'resolved_at': resolvedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get formattedSubmitted =>
      DateFormat('dd MMM yyyy • hh:mm a').format(createdAt);

  String get formattedResolved => resolvedAt != null
      ? DateFormat('dd MMM yyyy • hh:mm a').format(resolvedAt!)
      : "Not resolved yet";
}
