// lib/features/auth/domain/usecases/sign_up_use_case.dart

import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase({required this.repository});

  Future<ApiResponse> call({
    required String email,
    required String name,
    required String password,
    required String confirmPassword,
  }) async {
    // Validate inputs
    if (name.isEmpty) {
      return ApiResponse(status: Status.error, message: 'Name cannot be empty');
    }

    if (name.length < 3) {
      return ApiResponse(
        status: Status.error,
        message: 'Name must be at least 3 characters',
      );
    }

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

    if (password.isEmpty) {
      return ApiResponse(
        status: Status.error,
        message: 'Password cannot be empty',
      );
    }

    if (password.length < 8) {
      return ApiResponse(
        status: Status.error,
        message: 'Password must be at least 8 characters',
      );
    }

    // Password strength validation
    final passwordRegex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)');
    if (!passwordRegex.hasMatch(password)) {
      return ApiResponse(
        status: Status.error,
        message: 'Password must contain letters and numbers',
      );
    }

    if (password != confirmPassword) {
      return ApiResponse(
        status: Status.error,
        message: 'Passwords do not match',
      );
    }

    var body = {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': confirmPassword,
      // 'fcmToken': AppUser.fcmToken, // Add when implementing FCM
    };

    return repository.signIn(body: body);
  }
}
