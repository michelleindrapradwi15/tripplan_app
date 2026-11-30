import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    Widget dot(double w, Color c) => Container(width: w, height: 8, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4)));
    return Scaffold(
      backgroundColor: navy,
      body: CustomScrollView(slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 430,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
                child: Image.asset('assets/images/nusa_penida.jpg', fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [dot(28, coral), const SizedBox(width: 6), dot(8, dotMuted), const SizedBox(width: 6), dot(8, dotMuted)]),
                const SizedBox(height: 14),
                Text('Liburan tanpa ribet, biaya jelas', style: ps(32, FontWeight.w700, Colors.white)),
                const SizedBox(height: 14),
                Text('Pilih tempat wisata, susun jadwal per hari, dan hitung estimasi biaya dalam satu aplikasi.',
                    style: ps(14, FontWeight.w400, paleBlue)),
              ]),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, bottomInset > 18 ? bottomInset + 16 : 34),
              child: Column(children: [
                AppButton('Mulai sekarang', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()))),
                const SizedBox(height: 14),
                AppButton('Saya sudah punya akun', outline: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()))),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}