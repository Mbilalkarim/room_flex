import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/properties_models.dart';
import '../../data/models/property_unit_model.dart';

abstract class PropertiesRepository {
  Future<ApiResponse<PaginatedEntity<Property>>> getProperties({
    int page = 1,
    String? search,
  });

  Future<ApiResponse<Property>> getProperty(String id);

  Future<ApiResponse<Property>> addProperty(Map<String, dynamic> body);

  Future<ApiResponse<Property>> updateProperty(
    String id,
    Map<String, dynamic> body,
  );

  Future<ApiResponse<void>> deleteProperty(String id);

  // Units
  Future<ApiResponse<List<PropertyUnit>>> getUnits(String propertyId);
  Future<ApiResponse<PropertyUnit>> getUnit(String unitId);
  Future<ApiResponse<PropertyUnit>> addUnit(Map<String, dynamic> body);
  Future<ApiResponse<PropertyUnit>> updateUnit(
    String unitId,
    Map<String, dynamic> body,
  );
  Future<ApiResponse<void>> deleteUnit(String unitId);
  Future<ApiResponse<void>> updateUnitStatus(String unitId, String status);
}
