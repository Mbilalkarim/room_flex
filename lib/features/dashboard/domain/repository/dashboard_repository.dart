import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/dashboard_models.dart';

abstract class DashboardRepository {
  Future<ApiResponse<DashboardStats>> getStats({
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<ApiResponse<List<ActivityLog>>> getActivityLogs();
  Future<ApiResponse<Map<String, dynamic>>> getRevenueStats();
  Future<ApiResponse<Map<String, dynamic>>> getOccupancyStats();
}
