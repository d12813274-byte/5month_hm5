import 'package:flutter/material.dart';
import 'package:flutter5_hm1/core/di/service_locator.dart';
import 'package:flutter5_hm1/core/services/secure_storage/secure_storage_service.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/page/login_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final storage = getIt<SecureStorageService>();
    await storage.delete(SecureStorageKeys.accessToken);
    await storage.delete(SecureStorageKeys.refreshToken);
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Меню'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => _logout(context),
                child: const Text('Выйти'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
