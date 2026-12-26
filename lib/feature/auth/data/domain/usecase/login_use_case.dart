import 'package:flutter5_hm1/feature/auth/data/domain/repo/auth_repo.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class LoginUseCase {
  const LoginUseCase({required this.repo});

  final AuthRepo repo;

  Future<bool> call(String login, String password) async {
    return repo.auth(login, password);
  }
}
