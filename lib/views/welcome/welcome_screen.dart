import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../auth/register_screen.dart';
import '../auth/login_screen.dart';
import '../store_ui.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Brand(),
              const SizedBox(height: 36),
              Panel(
                color: ink,
                padding: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 40,
                      backgroundColor: leaf,
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 42,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 48),
                    Text(
                      'Keşfet, beğen,\nsepete ekle.',
                      style: type(
                        34,
                        color: Colors.white,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Giyimden elektroniğe, favorilerini tek yerde topla.',
                      style: type(16, color: mist, weight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                child: const Text('Giriş yap'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                child: const Text('Hesap oluştur'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  final auth = context.read<AuthViewModel>();
                  await auth.enterGuest();
                  if (context.mounted && auth.error != null) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(auth.error!)));
                  }
                },
                child: const Text('Misafir olarak devam et'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
