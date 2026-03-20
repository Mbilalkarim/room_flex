// lib/features/auth/domain/usecases/sign_in_use_case.dart

import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class SignInUseCase {
  final AuthRepository repository;

  SignInUseCase({required this.repository});

  Future<ApiResponse> call({
    required String email,
    required String password,
    String? tenantName,
    String? deviceName,
  }) async {
    // Validate inputs
    if (email.isEmpty) {
      return ApiResponse(
        status: Status.error,
        message: 'Email cannot be empty',
      );
    }

    if (password.isEmpty) {
      return ApiResponse(
        status: Status.error,
        message: 'Password cannot be empty',
      );
    }

    // Email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return ApiResponse(
        status: Status.error,
        message: 'Please enter a valid email',
      );
    }

    var body = {
      'email': email,
      'password': password,
      if (tenantName != null && tenantName.isNotEmpty)
        'tenant_name': tenantName,
      if (deviceName != null && deviceName.isNotEmpty)
        'device_name': deviceName,
    };

    return repository.signIn(body: body);
  }
}
