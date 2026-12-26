import 'package:dio/dio.dart';
import 'package:flutter5_hm1/core/config/api_config.dart';
import 'package:flutter5_hm1/core/services/secure_storage/secure_storage_service.dart';
import 'package:flutter5_hm1/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart';
import 'package:injectable/injectable.dart';

abstract final class _ApiPath {
  static const String auth = 'auth';
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({
    required this.secureStorageService,
    required this.dio,
  });

  final SecureStorageService secureStorageService;
  final Dio dio;

  @override
  Future<bool> auth(String login, String password) async {
    // Используем общий Dio (с логами Talker). Полный адрес перекрывает baseUrl новостей.
    final response = await dio.post(
      '${ApiConfig.authBaseUrl}${_ApiPath.auth}',
      data: {"login": login, "password": password},
    );
    if (response.statusCode == 200 && response.data != null) {
      final String accessToken = response.data["accessToken"] as String;
      final String refreshToken = response.data["refreshToken"] as String;
      await secureStorageService.write(
        SecureStorageKeys.accessToken,
        accessToken,
      );
      await secureStorageService.write(
        SecureStorageKeys.refreshToken,
        refreshToken,
      );

      print(
        "ololo accessToken ${await secureStorageService.read(SecureStorageKeys.accessToken)}",
      );
      print(
        "ololo refreshToken ${await secureStorageService.read(SecureStorageKeys.refreshToken)}",
      );

      return true;
    }
    return false;
  }
}
