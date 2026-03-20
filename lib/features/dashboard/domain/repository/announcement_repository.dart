import '../../data/models/announcement_model.dart';

abstract class AnnouncementRepository {
  Future<List<Announcement>> getAnnouncements();
  Future<void> addAnnouncement(Announcement announcement);
  Future<void> updateAnnouncement(Announcement announcement);
  Future<void> deleteAnnouncement(String id);
}
