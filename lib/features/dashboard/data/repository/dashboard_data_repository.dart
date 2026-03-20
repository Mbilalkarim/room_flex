import 'package:room_flex/configs/networking/api_response.dart';
import '../../domain/repository/dashboard_repository.dart';
import '../../data/models/dashboard_models.dart';
import '../data_sources/dashboard_data_source.dart';

class DashboardDataRepository implements DashboardRepository {
  final DashboardDataSource dataSource;

  DashboardDataRepository({required this.dataSource});

  @override
  Future<ApiResponse<DashboardStats>> getStats({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return dataSource.getStats(startDate: startDate, endDate: endDate);
  }

  @override
  Future<ApiResponse<List<ActivityLog>>> getActivityLogs() {
    return dataSource.getActivityLogs();
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getRevenueStats() {
    return dataSource.getRevenueStats();
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> getOccupancyStats() {
    return dataSource.getOccupancyStats();
  }
}
