// lib/features/auth/domain/usecases/forgot_password_use_case.dart

import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class ForgotPasswordUseCase {
  final AuthRepository repository;

  ForgotPasswordUseCase({required this.repository});

  Future<ApiResponse> call({required String email}) async {
    // Validate inputs
    if (email.isEmpty) {
      return ApiResponse(
        status: Status.error,
        message: 'Email cannot be empty',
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

    // Prepare request body
    var body = {
      "email": email,
      // 'fcmToken': AppUser.fcmToken, // Add when implementing FCM
    };

    return repository.sendOtp(body: body);
  }
}
