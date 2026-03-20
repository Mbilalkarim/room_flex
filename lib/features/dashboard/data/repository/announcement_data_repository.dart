import '../../data/data_sources/announcement_data_source.dart';
import '../../data/models/announcement_model.dart';
import '../../domain/repository/announcement_repository.dart';

class AnnouncementDataRepository implements AnnouncementRepository {
  final AnnouncementDataSource dataSource;

  AnnouncementDataRepository({required this.dataSource});

  @override
  Future<List<Announcement>> getAnnouncements() async {
    final response = await dataSource.getAnnouncements();
    return response.data ?? [];
  }

  @override
  Future<void> addAnnouncement(Announcement announcement) async {
    await dataSource.createAnnouncement(announcement.toJson());
  }

  @override
  Future<void> updateAnnouncement(Announcement announcement) async {
    await dataSource.updateAnnouncement(announcement.id, announcement.toJson());
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    await dataSource.deleteAnnouncement(id);
  }
}
