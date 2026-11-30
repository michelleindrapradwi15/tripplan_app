import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/extra_widgets.dart';
import '../../core/theme.dart';
import '../auth/auth_provider.dart';
import '../home/home_tab.dart';
import '../trips/trips_tab.dart';

class UserHome extends StatefulWidget {
  const UserHome({super.key});
  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _tab, children: [
          HomeTab(onGoTab: (i) => setState(() => _tab = i)),
          const ExploreTab(),
          const TripsTab(),
          const _Soon('Pesan'),
          const _ProfilTab(),
        ]),
      ),
      bottomNavigationBar: AppNavBar(index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

class _Soon extends StatelessWidget {
  final String name;
  const _Soon(this.name);
  @override
  Widget build(BuildContext context) => Center(child: Text('$name: segera dibuat', style: ps(14, FontWeight.w400, muted)));
}

class _ProfilTab extends StatelessWidget {
  const _ProfilTab();
  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user!;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 30),
        Center(child: CircleAvatar(radius: 38, backgroundColor: sun, child: Text(u.name.isEmpty ? '?' : u.name[0].toUpperCase(), style: ps(26, FontWeight.w700, navy)))),
        const SizedBox(height: 12),
        Center(child: Text(u.name, style: ps(22, FontWeight.w700, navy))),
        Center(child: Text(u.email, style: ps(13, FontWeight.w400, muted))),
        const Spacer(),
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), foregroundColor: danger, side: const BorderSide(color: danger), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          onPressed: () => context.read<AuthProvider>().logout(),
          child: Text('Keluar', style: ps(15, FontWeight.w600, danger)),
        ),
      ]),
    );
  }
}