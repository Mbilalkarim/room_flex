import '../../../../configs/networking/api_response.dart';
import '../../domain/repository/auth_repository.dart';
import '../data_sources/auth_data_sources.dart';

class AuthDataRepository extends AuthRepository {
  final AuthDataSources authDataSources;
  AuthDataRepository({required this.authDataSources});
  @override
  Future<ApiResponse> signIn({required Map<String, dynamic> body}) =>
      authDataSources.signIn(body: body);

  @override
  Future<ApiResponse> getProfile() => authDataSources.getProfile();

  @override
  Future<ApiResponse> sendOtp({required Map<String, dynamic> body}) =>
      authDataSources.sendOtp(body: body);

  @override
  Future<ApiResponse> resetPassword({required Map<String, dynamic> body}) =>
      authDataSources.resetPassword(body: body);

  @override
  Future<ApiResponse> verifyOtp({required Map<String, dynamic> body}) =>
      authDataSources.verifyOtp(body: body);

  @override
  Future<ApiResponse> logout() => authDataSources.logout();
}
