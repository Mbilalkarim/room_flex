import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/maintenance_model.dart';

abstract class MaintenanceRepository {
  Future<ApiResponse<List<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    String? propertyId,
  });

  Future<ApiResponse<MaintenanceRequest>> scheduleMaintenance(
    Map<String, dynamic> data,
  );

  Future<ApiResponse<MaintenanceRequest>> updateMaintenance(
    String id,
    Map<String, dynamic> data,
  );

  Future<ApiResponse<void>> deleteMaintenance(String id);
}
