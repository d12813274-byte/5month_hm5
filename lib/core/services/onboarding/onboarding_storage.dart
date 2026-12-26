import 'package:shared_preferences/shared_preferences.dart';

/// Хранит только факт прохождения Onboarding (в SharedPreferences).
/// Токен хранится отдельно, в SecureStorageService.
abstract final class OnboardingStorage {
  static const String _key = 'onboarding_completed';

  static Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
