import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/announcement_model.dart';

class AnnouncementDataSource {
  final NetworkService networkService;

  AnnouncementDataSource({required this.networkService});

  Future<ApiResponse<List<Announcement>>> getAnnouncements() async {
    final response = await networkService.get<List<Announcement>>(
      ApiConfig.announcements,
      fromJson: (json) {
        if (json is List) {
          return json.map((e) => Announcement.fromJson(e)).toList();
        }
        return [];
      },
    );
    return response;
  }

  Future<ApiResponse<Announcement>> createAnnouncement(
    Map<String, dynamic> data,
  ) async {
    final response = await networkService.post<Announcement>(
      ApiConfig.announcements,
      data: data,
      fromJson: (json) => Announcement.fromJson(json),
    );
    return response;
  }

  Future<ApiResponse<Announcement>> updateAnnouncement(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await networkService.put<Announcement>(
      ApiConfig.updateAnnouncement(id),
      data: data,
      fromJson: (json) => Announcement.fromJson(json),
    );
    return response;
  }

  Future<ApiResponse<void>> deleteAnnouncement(String id) async {
    final response = await networkService.delete<void>(
      ApiConfig.deleteAnnouncement(id),
    );
    return response;
  }
}
