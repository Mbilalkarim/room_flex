import 'package:room_flex/configs/networking/api_response.dart';
import '../../data/data_sources/tenant_data_sources.dart';
import '../../data/models/tenant_management_models.dart';
import '../../domain/repository/tenant_management_repository.dart';

class TenantRepositoryImpl implements TenantRepository {
  final TenantDataSources dataSources;

  TenantRepositoryImpl({required this.dataSources});

  @override
  Future<ApiResponse<PaginatedEntity<Tenant>>> getTenants({
    int page = 1,
    String? search,
    String? status,
  }) => dataSources.getTenants(page: page, search: search, status: status);

  @override
  Future<ApiResponse<Tenant>> onboardTenant(Map<String, dynamic> body) =>
      dataSources.onboardTenant(body);

  @override
  Future<ApiResponse<Tenant>> checkoutTenant(String id) =>
      dataSources.checkoutTenant(id);

  @override
  Future<ApiResponse<Tenant>> getTenant(String id) {
    return dataSources.getTenant(id);
  }

  @override
  Future<ApiResponse<Tenant>> updateTenant(
    String id,
    Map<String, dynamic> body,
  ) {
    return dataSources.updateTenant(id, body);
  }

  @override
  Future<ApiResponse<void>> deleteTenant(String id) {
    return dataSources.deleteTenant(id);
  }
}
