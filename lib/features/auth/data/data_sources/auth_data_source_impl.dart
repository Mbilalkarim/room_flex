import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/networking/network_service.dart';
import 'package:room_flex/configs/resources/const/api_const.dart';
import '../models/auth_models.dart';
import 'auth_data_sources.dart';

class AuthDataSourceImpl implements AuthDataSources {
  final NetworkService networkService;

  AuthDataSourceImpl({required this.networkService});

  // ─── Login ───────────────────────────────────────────────────────────────
  // Backend: POST /auth/login
  // Request body: { identifier, password, device_id?, device_name?, platform?, app_version? }
  // Response:     { success, message, data: { user: {...}, token: "..." } }
  @override
  Future<ApiResponse> signIn({required Map<String, dynamic> body}) async {
    try {
      // NetworkService unwraps the `data` envelope automatically.
      // The data object here is { user: {...}, token: "..." }
      // So we manually parse token + user from that map.
      final raw = await networkService.postRaw(ApiConfig.login, data: body);

      if (raw is Map<String, dynamic>) {
        if (raw['success'] == true) {
          final dataMap = raw['data'] as Map<String, dynamic>?;
          final userJson = dataMap?['user'] as Map<String, dynamic>?;
          final token = dataMap?['token'] as String?;

          if (userJson != null && token != null) {
            final user = User.fromJson({...userJson, 'token': token});
            return ApiResponse(status: Status.success, data: user);
          }
        }

        return ApiResponse(
          status: Status.error,
          message: raw['message'] as String? ?? 'Login failed',
        );
      } else {
        // Handle cases where the API returns an HTML string (like 403 Forbidden)
        return ApiResponse(
          status: Status.error,
          message:
              'Server Error: Unexpected response format. Please try again.',
        );
      }
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Logout ───────────────────────────────────────────────────────────────
  // Backend: POST /auth/logout
  // Response: { success, message }
  @override
  Future<ApiResponse> logout() async {
    try {
      final response = await networkService.post(ApiConfig.logout);
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Profile ─────────────────────────────────────────────────────────────
  // Backend: GET /profile
  // Response: { success, data: { id, name, email, phone, role, ... } }
  @override
  Future<ApiResponse> getProfile() async {
    try {
      final response = await networkService.get<User>(
        ApiConfig.getProfile,
        fromJson: (json) => User.fromJson(json),
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Forgot Password ─────────────────────────────────────────────────────
  // Backend: POST /auth/forgot-password
  @override
  Future<ApiResponse> sendOtp({required Map<String, dynamic> body}) async {
    try {
      final response = await networkService.post(
        ApiConfig.forgotPassword,
        data: body,
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Reset Password ───────────────────────────────────────────────────────
  // Backend: POST /auth/reset-password
  @override
  Future<ApiResponse> resetPassword({
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await networkService.post(
        ApiConfig.resetPassword,
        data: body,
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Verify OTP (legacy / fallback) ──────────────────────────────────────
  @override
  Future<ApiResponse> verifyOtp({required Map<String, dynamic> body}) async {
    try {
      final response = await networkService.post(
        ApiConfig.verifyOtp,
        data: body,
      );
      return response;
    } catch (e) {
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }
}
