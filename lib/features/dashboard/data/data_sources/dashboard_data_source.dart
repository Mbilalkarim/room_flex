import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/dashboard_models.dart';

class DashboardDataSource {
  final NetworkService networkService;

  DashboardDataSource({required this.networkService});

  Future<ApiResponse<DashboardStats>> getStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      // For Admin/Owner, use the admin endpoint which returns the full stats structure
      final response = await networkService.get<DashboardStats>(
        ApiConfig.adminDashboardStats,
        queryParameters: queryParams,
        fromJson: (json) => DashboardStats.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getRevenueStats() async {
    try {
      final response = await networkService.get<Map<String, dynamic>>(
        ApiConfig.dashboardRevenue,
        fromJson: (json) => json as Map<String, dynamic>,
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getOccupancyStats() async {
    try {
      final response = await networkService.get<Map<String, dynamic>>(
        ApiConfig.dashboardOccupancyTrends,
        fromJson: (json) => json as Map<String, dynamic>,
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<List<ActivityLog>>> getActivityLogs() async {
    try {
      final response = await networkService.get<List<ActivityLog>>(
        ApiConfig.activityLogs,
        queryParameters: {'per_page': 10},
        fromJson: (json) {
          final data = json['data'];
          if (data is Map && data.containsKey('items')) {
            return (data['items'] as List)
                .map((e) => ActivityLog.fromJson(e))
                .toList();
          } else if (data is List) {
            return data.map((e) => ActivityLog.fromJson(e)).toList();
          } else if (data is Map && data.containsKey('data')) {
            // Laravel Paginator
            return (data['data'] as List)
                .map((e) => ActivityLog.fromJson(e))
                .toList();
          }
          // Fallback for direct array in data
          if (data is List) {
            return data.map((e) => ActivityLog.fromJson(e)).toList();
          }
          return [];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }
}
