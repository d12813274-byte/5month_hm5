import 'package:flutter/material.dart';
import 'package:flutter5_hm1/core/di/service_locator.dart';
import 'package:flutter5_hm1/core/services/secure_storage/secure_storage_service.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/page/login_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: const Text('Вы уверены?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Нет'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Да'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await getIt<SecureStorageService>().deleteAll();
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
