import '../../../../configs/networking/api_response.dart';

abstract class AuthDataSources {
  Future<ApiResponse> signIn({required Map<String, dynamic> body});
  Future<ApiResponse> sendOtp({required Map<String, dynamic> body});
  Future<ApiResponse> verifyOtp({required Map<String, dynamic> body});
  Future<ApiResponse> resetPassword({required Map<String, dynamic> body});
  Future<ApiResponse> getProfile();
  Future<ApiResponse> logout();
}
