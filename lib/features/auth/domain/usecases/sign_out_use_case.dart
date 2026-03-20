import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class SignOutUseCase {
  final AuthRepository repository;

  SignOutUseCase({required this.repository});

  Future<ApiResponse> call() async {
    return repository.logout();
  }
}
