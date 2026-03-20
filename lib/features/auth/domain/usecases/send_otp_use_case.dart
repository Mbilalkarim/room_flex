import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class SendOtpUseCase {
  final AuthRepository repository;

  SendOtpUseCase({required this.repository});

  Future<ApiResponse> call({required String email}) async {
    var body = {
      'email': email,
      'type': "forgot_password",
      // 'fcmToken': AppUser.fcmToken,
    };

    return repository.sendOtp(body: body);
  }
}
