import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'auth_provider.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _busy = false, _agree = false;
  String? _error;

  /// 0 = kosong, 1 = lemah, 2 = sedang, 3 = kuat
  int get _strength {
    final p = _pass.text;
    if (p.isEmpty) return 0;
    var s = 0;
    if (p.length >= 8) s++;
    if (RegExp(r'[A-Za-z]').hasMatch(p) && RegExp(r'\d').hasMatch(p)) s++;
    if (p.length >= 12 || RegExp(r'[^A-Za-z0-9]').hasMatch(p)) s++;
    return s.clamp(1, 3);
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty) return setState(() => _error = 'Nama dan email wajib diisi.');
    if (_pass.text.length < 8) return setState(() => _error = 'Kata sandi minimal 8 karakter.');
    if (_pass.text != _pass2.text) return setState(() => _error = 'Kata sandi tidak sama.');
    if (!_agree) return setState(() => _error = 'Setujui Syarat dan Ketentuan dulu.');
    setState(() { _busy = true; _error = null; });
    try {
      await context.read<AuthProvider>().register(_name.text.trim(), _email.text.trim(), _pass.text);
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst); // Gate menampilkan "Akun berhasil dibuat"
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final st = _strength;
    final segColors = [coral, st >= 2 ? sun : border, st >= 3 ? success : border];
    const labels = ['Minimal 8 karakter', 'Kekuatan kata sandi: lemah', 'Kekuatan kata sandi: sedang', 'Kekuatan kata sandi: kuat'];
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Align(alignment: Alignment.centerLeft, child: BackCircle()),
              const SizedBox(height: 12),
              Text('Buat akun baru', style: ps(24, FontWeight.w700, navy)),
              const SizedBox(height: 2),
              Text('Daftar gratis dan mulai rencanakan liburanmu.', style: ps(13, FontWeight.w400, muted)),
              const SizedBox(height: 12),
              AppField('Nama lengkap', 'Nama kamu', controller: _name),
              const SizedBox(height: 12),
              AppField('Email', 'nama@email.com', controller: _email, keyboard: TextInputType.emailAddress),
              const SizedBox(height: 12),
              AppField('Kata sandi', 'Buat kata sandi', controller: _pass, obscure: true, onChanged: (_) => setState(() {})),
              const SizedBox(height: 12),
              Row(children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: st == 0 ? border : segColors[i], borderRadius: BorderRadius.circular(3)))),
                ],
              ]),
              const SizedBox(height: 4),
              Text(labels[st], style: ps(12, FontWeight.w400, muted)),
              const SizedBox(height: 12),
              AppField('Ulangi kata sandi', 'Ketik ulang kata sandi', controller: _pass2, obscure: true),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() => _agree = !_agree),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: _agree ? navy : Colors.white, shape: BoxShape.circle, border: Border.all(color: _agree ? navy : const Color(0xFFB8C6E0), width: 1.5)),
                    child: _agree ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Padding(padding: const EdgeInsets.only(top: 2), child: Text('Saya menyetujui Syarat dan Ketentuan serta Kebijakan Privasi.', style: ps(12, FontWeight.w400, muted)))),
                ]),
              ),
              if (_error != null) ...[const SizedBox(height: 12), ErrorText(_error)],
              const SizedBox(height: 12),
              AppButton('Daftar', busy: _busy, onPressed: _submit),
              const Spacer(),
              Padding(
                padding: EdgeInsets.fromLTRB(0, 24, 0, bottomInset > 18 ? bottomInset + 16 : 34),
                child: Center(
                  child: InkWell(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: Text('Sudah punya akun? Masuk', style: ps(13, FontWeight.w500, deepAqua)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}