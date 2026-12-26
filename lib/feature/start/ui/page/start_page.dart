import 'package:flutter/material.dart';
import 'package:flutter5_hm1/core/di/service_locator.dart';
import 'package:flutter5_hm1/core/services/onboarding/onboarding_storage.dart';
import 'package:flutter5_hm1/core/services/secure_storage/secure_storage_service.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/page/login_page.dart';
import 'package:flutter5_hm1/feature/onboarding/ui/page/onboarding_page.dart';
import 'package:flutter5_hm1/navigation/main_page.dart';

/// Решает, какой экран открыть при запуске:
/// Onboarding не пройден -> Onboarding;
/// иначе есть токен -> главный экран;
/// иначе -> экран авторизации.
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  late final Future<Widget> _startScreen = _resolveStartScreen();

  Future<Widget> _resolveStartScreen() async {
    final bool isOnboardingCompleted = await OnboardingStorage.isCompleted();
    if (!isOnboardingCompleted) {
      return const OnboardingPage();
    }

    String? accessToken;
    try {
      accessToken = await getIt<SecureStorageService>().read(
        SecureStorageKeys.accessToken,
      );
    } catch (e) {
      print('Не удалось прочитать токен: $e');
    }

    if (accessToken != null && accessToken.isNotEmpty) {
      return const MainPage();
    }
    return const LoginPage();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _startScreen,
      builder: (context, snapshot) {
        final Widget? screen = snapshot.data;
        if (screen != null) {
          return screen;
        }
        return const Scaffold(
          backgroundColor: Color(0xFFF4F5F7),
          body: Center(child: CircularProgressIndicator.adaptive()),
        );
      },
    );
  }
}
