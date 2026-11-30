import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'auth_provider.dart';

class RegisterSuccessScreen extends StatefulWidget {
  const RegisterSuccessScreen({super.key});
  @override
  State<RegisterSuccessScreen> createState() => _RegisterSuccessScreenState();
}

class _RegisterSuccessScreenState extends State<RegisterSuccessScreen> {
  final _minat = <String>{'Pantai', 'Kuliner'};
  static const _all = ['Pantai', 'Gunung', 'Kuliner', 'Budaya', 'Belanja'];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final done = context.read<AuthProvider>().finishWelcome;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const SizedBox(height: 140),
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: navy, shape: BoxShape.circle),
                child: Text('OK', style: ps(16, FontWeight.w700, sun)),
              ),
              const SizedBox(height: 14),
              Text('Akun berhasil dibuat', textAlign: TextAlign.center, style: ps(24, FontWeight.w700, navy)),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 330),
                child: Text('Selamat datang di TripPlan. Kamu bisa langsung mulai merencanakan perjalanan, tanpa verifikasi tambahan.',
                    textAlign: TextAlign.center, style: ps(13, FontWeight.w400, muted)),
              ),
              const SizedBox(height: 14),
              Text('Pilih minatmu (opsional)', style: ps(14, FontWeight.w600, navy)),
              const SizedBox(height: 14),
              Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                for (final m in _all)
                  AppChip(m, selected: _minat.contains(m), onTap: () => setState(() => _minat.contains(m) ? _minat.remove(m) : _minat.add(m))),
              ]),
              const Spacer(),
              const SizedBox(height: 24),
              AppButton('Mulai jelajah', onPressed: done),
              const SizedBox(height: 14),
              InkWell(onTap: done, child: Text('Atur nanti', style: ps(13, FontWeight.w500, deepAqua))),
              SizedBox(height: bottomInset > 18 ? bottomInset + 16 : 34),
            ]),
          ),
        ),
      ]),
    );
  }
}