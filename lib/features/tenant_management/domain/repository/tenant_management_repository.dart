import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/models/tenant_management_models.dart';

abstract class TenantRepository {
  Future<ApiResponse<PaginatedEntity<Tenant>>> getTenants({
    int page = 1,
    String? search,
    String? status,
  });

  Future<ApiResponse<Tenant>> onboardTenant(Map<String, dynamic> body);

  Future<ApiResponse<Tenant>> checkoutTenant(String id);

  Future<ApiResponse<Tenant>> getTenant(String id);
  Future<ApiResponse<Tenant>> updateTenant(
    String id,
    Map<String, dynamic> body,
  );
  Future<ApiResponse<void>> deleteTenant(String id);
}
