import 'package:flutter5_hm1/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/repo/auth_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthRepo)
class AuthRepoImpl implements AuthRepo {
  const AuthRepoImpl({required this.dataSource});

  final AuthRemoteDataSource dataSource;

  @override
  Future<bool> auth(String login, String password) async {
    return dataSource.auth(login, password);
  }
}
