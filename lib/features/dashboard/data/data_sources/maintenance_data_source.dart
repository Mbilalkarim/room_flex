import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/maintenance_model.dart';

class MaintenanceDataSource {
  final NetworkService networkService;

  MaintenanceDataSource({required this.networkService});

  Future<ApiResponse<List<MaintenanceRequest>>> getMaintenanceRequests({
    String? status,
    String? propertyId,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status != 'All')
        queryParams['status'] = status.toLowerCase();
      if (propertyId != null) queryParams['property_id'] = propertyId;

      final response = await networkService.get<List<MaintenanceRequest>>(
        ApiConfig.maintenance,
        queryParameters: queryParams,
        fromJson: (json) {
          if (json is List) {
            return json.map((e) => MaintenanceRequest.fromJson(e)).toList();
          }
          // Handle paginated or wrapped response if needed
          if (json is Map && json['data'] is List) {
            return (json['data'] as List)
                .map((e) => MaintenanceRequest.fromJson(e))
                .toList();
          }
          return [];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<MaintenanceRequest>> scheduleMaintenance(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await networkService.post<MaintenanceRequest>(
        ApiConfig.scheduleMaintenance,
        data: data,
        fromJson: (json) => MaintenanceRequest.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<MaintenanceRequest>> updateMaintenance(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await networkService.put<MaintenanceRequest>(
        ApiConfig.updateMaintenance(id),
        data: data,
        fromJson: (json) => MaintenanceRequest.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<void>> deleteMaintenance(String id) async {
    try {
      final response = await networkService.delete(
        ApiConfig.deleteMaintenance(id),
      );
      return ApiResponse(
        status: response.status,
        message: response.message,
        data: null,
      );
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }
}
