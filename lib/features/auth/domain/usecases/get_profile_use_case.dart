import '../../../../configs/networking/api_response.dart';
import '../repository/auth_repository.dart';

class GetProfileUseCase {
  final AuthRepository repository;

  GetProfileUseCase({required this.repository});

  Future<ApiResponse> call() async {
    return repository.getProfile();
  }
}
