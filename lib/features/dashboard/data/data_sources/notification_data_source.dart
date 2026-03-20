import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/notification_model.dart';

class NotificationDataSource {
  final NetworkService networkService;

  NotificationDataSource({required this.networkService});

  Future<ApiResponse<List<NotificationModel>>> getNotifications() async {
    return await networkService.get<List<NotificationModel>>(
      ApiConfig.notifications,
      fromJson: (json) {
        if (json is List) {
          return json.map((e) => NotificationModel.fromJson(e)).toList();
        }
        return [];
      },
    );
  }

  Future<ApiResponse<void>> markAsRead(String id) async {
    return await networkService.patch<void>(ApiConfig.markNotificationRead(id));
  }

  Future<ApiResponse<void>> markAllAsRead() async {
    return await networkService.post<void>(ApiConfig.markAllNotificationsRead);
  }
}
