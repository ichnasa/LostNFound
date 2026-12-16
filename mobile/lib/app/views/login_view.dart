import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// TODO(Anggota 1): Bangun form login email & password.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(title: const Text('LostNFound — Login')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('TODO(Anggota 1): Halaman Login'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: auth.enterDevMode,
                child: const Text('Masuk Mode Dev (Seeder)'),
              ),
              TextButton(
                onPressed: () => Get.toNamed(AppRoutes.register),
                child: const Text('Ke Halaman Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
