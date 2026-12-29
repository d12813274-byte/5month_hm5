import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Ключи, под которыми токены лежат в защищённом хранилище.
abstract final class SecureStorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
}

@LazySingleton()
class SecureStorageService {
  const SecureStorageService(this.flutterSecureStorage);

  final FlutterSecureStorage flutterSecureStorage;

  Future<void> write(String key, String value) async {
    await flutterSecureStorage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    return await flutterSecureStorage.read(key: key);
  }

  Future<void> delete(String key) async {
    await flutterSecureStorage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await flutterSecureStorage.deleteAll();
  }
}
