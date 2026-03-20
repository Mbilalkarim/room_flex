import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/properties_models.dart';
import '../models/property_unit_model.dart';

class PropertiesDataSource {
  final NetworkService networkService;

  PropertiesDataSource({required this.networkService});

  Future<ApiResponse<PaginatedEntity<Property>>> getProperties({
    int page = 1,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': 100,
      }; // Fetch more for now
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final response = await networkService.get<PaginatedEntity<Property>>(
        ApiConfig.properties,
        queryParameters: queryParams,
        fromJson: (json) =>
            PaginatedEntity.fromJson(json, (item) => Property.fromJson(item)),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Property>> getProperty(String id) async {
    try {
      final response = await networkService.get<Property>(
        "${ApiConfig.properties}/$id",
        fromJson: (json) => Property.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Property>> addProperty(Map<String, dynamic> body) async {
    try {
      final response = await networkService.post<Property>(
        ApiConfig.properties,
        data: body,
        fromJson: (json) => Property.fromJson(json),
      );

      // If success, we might want to generate hierarchy immediately if requested
      // But usually that's a separate step in backend (POST /hierarchy).
      // For now, basic add.

      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<Property>> updateProperty(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await networkService.put<Property>(
        "${ApiConfig.properties}/$id",
        data: body,
        fromJson: (json) => Property.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<void>> deleteProperty(String id) async {
    try {
      await networkService.delete("${ApiConfig.properties}/$id");
      return ApiResponse(status: Status.success, message: "Property deleted");
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─────────────── Units ───────────────
  Future<ApiResponse<List<PropertyUnit>>> getUnits(String propertyId) async {
    try {
      final response = await networkService.get<List<PropertyUnit>>(
        ApiConfig.propertyUnits(propertyId),
        fromJson: (json) {
          if (json is List) {
            return json.map((e) => PropertyUnit.fromJson(e)).toList();
          }
          return [];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<PropertyUnit>> getUnit(String unitId) async {
    try {
      final response = await networkService.get<PropertyUnit>(
        ApiConfig.unitDetail(unitId),
        fromJson: (json) => PropertyUnit.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<PropertyUnit>> addUnit(Map<String, dynamic> body) async {
    try {
      final response = await networkService.post<PropertyUnit>(
        ApiConfig.units,
        data: body,
        fromJson: (json) => PropertyUnit.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<PropertyUnit>> updateUnit(
    String unitId,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await networkService.put<PropertyUnit>(
        ApiConfig.updateUnit(unitId),
        data: body,
        fromJson: (json) => PropertyUnit.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<void>> deleteUnit(String unitId) async {
    try {
      await networkService.delete(ApiConfig.deleteUnit(unitId));
      return ApiResponse(status: Status.success, message: "Unit deleted");
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  Future<ApiResponse<void>> updateUnitStatus(
    String unitId,
    String status,
  ) async {
    try {
      await networkService.patch(
        ApiConfig.updateUnitStatus(unitId),
        data: {'status': status},
      );
      return ApiResponse(status: Status.success, message: "Status updated");
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }
}
