import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/tenant_management_models.dart';

class TenantDataSources {
  final NetworkService networkService;

  TenantDataSources({required this.networkService});

  Future<ApiResponse<PaginatedEntity<Tenant>>> getTenants({
    int page = 1,
    String? search,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{'page': page};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (status != null && status != 'All') {
        queryParams['status'] = status.toLowerCase();
      }

      final response = await networkService.get<PaginatedEntity<Tenant>>(
        ApiConfig.tenants,
        queryParameters: queryParams,
        fromJson: (json) =>
            PaginatedEntity.fromJson(json, (item) => Tenant.fromJson(item)),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Tenant>> onboardTenant(Map<String, dynamic> body) async {
    try {
      final response = await networkService.post<Tenant>(
        ApiConfig.tenants,
        data: body,
        fromJson: (json) => Tenant.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Tenant>> checkoutTenant(String id) async {
    try {
      final response = await networkService.post<Tenant>(
        ApiConfig.checkoutTenant(id),
        data: {},
        fromJson: (json) => Tenant.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Tenant>> getTenant(String id) async {
    try {
      final response = await networkService.get<Tenant>(
        ApiConfig.tenantDetails(id),
        fromJson: (json) => Tenant.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Tenant>> updateTenant(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await networkService.put<Tenant>(
        ApiConfig.updateTenant(id),
        data: data,
        fromJson: (json) => Tenant.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<void>> deleteTenant(String id) async {
    try {
      final response = await networkService.delete(ApiConfig.deleteTenant(id));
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
