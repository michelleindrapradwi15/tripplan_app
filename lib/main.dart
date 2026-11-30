import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'core/widgets.dart';
import 'features/admin/admin_home.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/register_success_screen.dart';
import 'features/user/user_home.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => AuthProvider()..tryAutoLogin(),
    child: const TripPlanApp(),
  ));
}

class TripPlanApp extends StatelessWidget {
  const TripPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TripPlan',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Gate(),
    );
  }
}

/// Penentu halaman: belum login -> Onboarding, baru daftar -> Akun berhasil dibuat,
/// admin -> panel admin, pengguna -> Beranda.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.loading) {
      return const Scaffold(backgroundColor: navy, body: Center(child: LogoMark(size: 96)));
    }
    if (auth.user == null) return const OnboardingScreen();
    if (auth.justRegistered) return const RegisterSuccessScreen();
    return auth.isAdmin ? const AdminHome() : const UserHome();
  }
}