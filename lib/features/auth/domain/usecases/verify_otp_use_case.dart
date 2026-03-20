import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class VerifyOtpUseCase {
  final AuthRepository repository;

  VerifyOtpUseCase({required this.repository});

  Future<ApiResponse> call({required String email, required String otp}) async {
    var body = {
      'email': email,
      'otp': otp,
      'type': "forgot_password",

      // 'fcmToken': AppUser.fcmToken,
    };

    return repository.verifyOtp(body: body);
  }
}
