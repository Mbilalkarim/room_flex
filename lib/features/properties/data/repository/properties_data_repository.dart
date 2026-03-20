import 'package:room_flex/configs/networking/api_response.dart';
import '../../domain/repository/properties_repository.dart';
import '../../data/models/properties_models.dart';
import '../data_sources/properties_data_source.dart';

import '../../data/models/property_unit_model.dart';

class PropertiesDataRepository implements PropertiesRepository {
  final PropertiesDataSource dataSource;

  PropertiesDataRepository({required this.dataSource});

  @override
  Future<ApiResponse<PaginatedEntity<Property>>> getProperties({
    int page = 1,
    String? search,
  }) {
    return dataSource.getProperties(page: page, search: search);
  }

  @override
  Future<ApiResponse<Property>> getProperty(String id) {
    return dataSource.getProperty(id);
  }

  @override
  Future<ApiResponse<Property>> addProperty(Map<String, dynamic> body) {
    return dataSource.addProperty(body);
  }

  @override
  Future<ApiResponse<Property>> updateProperty(
    String id,
    Map<String, dynamic> body,
  ) {
    return dataSource.updateProperty(id, body);
  }

  @override
  Future<ApiResponse<void>> deleteProperty(String id) {
    return dataSource.deleteProperty(id);
  }

  // Units
  @override
  Future<ApiResponse<List<PropertyUnit>>> getUnits(String propertyId) {
    return dataSource.getUnits(propertyId);
  }

  @override
  Future<ApiResponse<PropertyUnit>> getUnit(String unitId) {
    return dataSource.getUnit(unitId);
  }

  @override
  Future<ApiResponse<PropertyUnit>> addUnit(Map<String, dynamic> body) {
    return dataSource.addUnit(body);
  }

  @override
  Future<ApiResponse<PropertyUnit>> updateUnit(
    String unitId,
    Map<String, dynamic> body,
  ) {
    return dataSource.updateUnit(unitId, body);
  }

  @override
  Future<ApiResponse<void>> deleteUnit(String unitId) {
    return dataSource.deleteUnit(unitId);
  }

  @override
  Future<ApiResponse<void>> updateUnitStatus(String unitId, String status) {
    return dataSource.updateUnitStatus(unitId, status);
  }
}
