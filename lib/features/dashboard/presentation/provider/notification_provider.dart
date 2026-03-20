import 'package:flutter/material.dart';
import '../../data/models/notification_model.dart';
import '../../domain/repository/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository repository;

  NotificationProvider({required this.repository});

  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => _notifications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> fetchNotifications() async {
    _isLoading = true;
    notifyListeners(); // Notify loading start if needed, or silent refresh
    try {
      _notifications = await repository.getNotifications();
    } catch (e) {
      debugPrint("Error fetching notifications: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      // Optimistic update
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        // We can't modify the final fields of NotificationModel, creating copy logic or just refetching?
        // Since NotificationModel is immutable, we can assume API call succeeds then refetch,
        // or hack a local update if we add copyWith.
        // For simplicity, just call API then refetch or simple local state if we had copyWith.
        // Let's call API.

        await repository.markAsRead(id);

        // Refetch to get updated status (or update locally if we add copyWith to model)
        // For now, let's just refetch or rely on next refresh.
        // Actually, let's try to update locally if possible, but we need copyWith.
        // I'll skip local optimistic update for now and just refetch.
        await fetchNotifications();
      }
    } catch (e) {
      debugPrint("Error marking read: $e");
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await repository.markAllAsRead();
      await fetchNotifications();
    } catch (e) {
      debugPrint("Error marking all read: $e");
    }
  }
}
