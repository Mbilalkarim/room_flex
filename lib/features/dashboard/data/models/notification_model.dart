import 'package:flutter/material.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String? type; // 'info', 'warning', 'success', 'error'
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.type,
    required this.createdAt,
    this.readAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    // Laravel notifications store custom data in 'data' column
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      title: data['title'] ?? 'Notification',
      message: data['message'] ?? data['body'] ?? '',
      type: data['type'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
    );
  }

  // Helpers for UI
  IconData get icon {
    switch (type) {
      case 'warning':
        return Icons.warning_rounded;
      case 'success':
        return Icons.check_circle_rounded;
      case 'error':
        return Icons.error_rounded;
      case 'info':
      default:
        return Icons.notifications_rounded;
    }
  }

  Color get color {
    switch (type) {
      case 'warning':
        return Colors.orange;
      case 'success':
        return Colors.green;
      case 'error':
        return Colors.red;
      case 'info':
      default:
        return Colors.blue;
    }
  }
}
