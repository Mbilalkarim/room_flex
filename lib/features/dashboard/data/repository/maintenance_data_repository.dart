import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/maintenance_model.dart';
import '../../domain/repository/maintenance_repository.dart';
import '../data_sources/maintenance_data_source.dart';

class MaintenanceDataRepository implements MaintenanceRepository {
  final MaintenanceDataSource dataSource;

  MaintenanceDataRepository({required this.dataSource});

  @override
  Future<ApiResponse<List<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    String? propertyId,
  }) {
    return dataSource.getMaintenanceRequests(
      status: status,
      propertyId: propertyId,
    );
  }

  @override
  Future<ApiResponse<MaintenanceRequest>> scheduleMaintenance(
    Map<String, dynamic> data,
  ) {
    return dataSource.scheduleMaintenance(data);
  }

  @override
  Future<ApiResponse<MaintenanceRequest>> updateMaintenance(
    String id,
    Map<String, dynamic> data,
  ) {
    return dataSource.updateMaintenance(id, data);
  }

  @override
  Future<ApiResponse<void>> deleteMaintenance(String id) {
    return dataSource.deleteMaintenance(id);
  }
}
