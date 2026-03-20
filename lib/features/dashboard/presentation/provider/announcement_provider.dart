import 'package:flutter/material.dart';
import '../../data/models/announcement_model.dart';
import '../../domain/repository/announcement_repository.dart';

class AnnouncementProvider extends ChangeNotifier {
  final AnnouncementRepository repository;
  List<Announcement> _announcements = [];

  List<Announcement> get announcements => _announcements;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Get active announcements only
  List<Announcement> get activeAnnouncements {
    final now = DateTime.now();
    return _announcements.where((a) {
      if (!a.isActive) return false;
      if (a.expiresAt != null && a.expiresAt!.isBefore(now)) return false;
      return true;
    }).toList();
  }

  // Get announcements for a specific property
  List<Announcement> getForProperty(String propertyId) {
    return activeAnnouncements.where((a) {
      return a.propertyId == null || a.propertyId == propertyId;
    }).toList();
  }

  AnnouncementProvider({required this.repository}) {
    loadAnnouncements();
  }

  Future<void> loadAnnouncements() async {
    _isLoading = true;
    notifyListeners();
    try {
      // OVERRIDE FOR DUMMY DATA AS REQUESTED BY USER
      _announcements = [
        Announcement(
          id: '1',
          title: 'Maintenance Notice',
          body: 'Water supply will be interrupted on Sunday for 2 hours.',
          priority: 'Important',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          expiresAt: DateTime.now().add(const Duration(days: 2)),
        ),
        Announcement(
          id: '2',
          title: 'New Gym Equipment',
          body: 'The gym has been updated with new treadmills.',
          priority: 'Normal',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        Announcement(
          id: '3',
          title: 'Security Alert',
          body: 'Please ensure all gates are locked after 10 PM.',
          priority: 'Urgent',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      ];

      notifyListeners();

      // Real repository call could go here
      // _announcements = await repository.getAnnouncements();
    } catch (e) {
      debugPrint("Failed to load announcements: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAnnouncement(Announcement announcement) async {
    await repository.addAnnouncement(announcement);
    await loadAnnouncements();
  }

  Future<void> updateAnnouncement(Announcement announcement) async {
    await repository.updateAnnouncement(announcement);
    await loadAnnouncements();
  }

  Future<void> deleteAnnouncement(String id) async {
    await repository.deleteAnnouncement(id);
    await loadAnnouncements();
  }

  Future<void> toggleActive(String id) async {
    final index = _announcements.indexWhere((a) => a.id == id);
    if (index != -1) {
      final updatedAnnouncement = _announcements[index].copyWith(
        isActive: !_announcements[index].isActive,
      );
      await repository.updateAnnouncement(updatedAnnouncement);
      await loadAnnouncements();
    }
  }
}
