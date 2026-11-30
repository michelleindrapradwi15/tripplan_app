import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'auth_provider.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Email dan kata sandi wajib diisi.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      await context.read<AuthProvider>().login(_email.text.trim(), _pass.text);
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst); // Gate mengarahkan ke admin atau pengguna
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _soon(String f) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$f segera tersedia')));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              padding: EdgeInsets.fromLTRB(20, top > 44 ? top + 26 : 70, 20, 34),
              decoration: const BoxDecoration(color: navy, borderRadius: BorderRadius.vertical(bottom: Radius.circular(36))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const LogoMark(size: 56),
                const SizedBox(height: 6),
                Text('Selamat datang kembali', style: ps(24, FontWeight.w700, Colors.white)),
                const SizedBox(height: 6),
                Text('Masuk untuk melanjutkan rencana perjalananmu.', style: ps(13, FontWeight.w400, paleBlue)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AppField('Email', 'nama@email.com', controller: _email, keyboard: TextInputType.emailAddress),
                const SizedBox(height: 14),
                AppField('Kata sandi', 'Minimal 8 karakter', controller: _pass, obscure: true, onSubmitted: (_) => _submit()),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(onTap: () => _soon('Reset kata sandi'), child: Text('Lupa kata sandi?', style: ps(13, FontWeight.w500, deepAqua))),
                ),
                if (_error != null) ...[const SizedBox(height: 14), ErrorText(_error)],
                const SizedBox(height: 14),
                AppButton('Masuk', busy: _busy, onPressed: _submit),
                const SizedBox(height: 14),
                Center(child: Text('atau', style: ps(13, FontWeight.w400, muted))),
                const SizedBox(height: 14),
                AppButton('Lanjut dengan Google', outline: true, onPressed: () => _soon('Masuk dengan Google')),
              ]),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, bottomInset > 18 ? bottomInset + 16 : 34),
              child: Center(
                child: InkWell(
                  onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: Text('Belum punya akun? Daftar', style: ps(13, FontWeight.w500, deepAqua)),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}