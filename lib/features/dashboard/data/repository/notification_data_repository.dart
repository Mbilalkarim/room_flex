import '../../data/data_sources/notification_data_source.dart';
import '../../data/models/notification_model.dart';
import '../../domain/repository/notification_repository.dart';

class NotificationDataRepository implements NotificationRepository {
  final NotificationDataSource dataSource;

  NotificationDataRepository({required this.dataSource});

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final response = await dataSource.getNotifications();
    return response.data ?? [];
  }

  @override
  Future<void> markAsRead(String id) async {
    await dataSource.markAsRead(id);
  }

  @override
  Future<void> markAllAsRead() async {
    await dataSource.markAllAsRead();
  }
}
