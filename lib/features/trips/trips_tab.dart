import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'create_trip_screen.dart';
import 'trip_detail_screen.dart';

/// Tab "Trip": daftar trip dari GET /trips, atau tampilan kosong. Ketuk trip untuk membuka itinerary.
class TripsTab extends StatefulWidget {
  const TripsTab({super.key});
  @override
  State<TripsTab> createState() => _TripsTabState();
}

class _TripsTabState extends State<TripsTab> {
  static const _tabs = [('Mendatang', 'mendatang'), ('Selesai', 'selesai'), ('Draf', 'draf')];
  int _tab = 0;
  late Future<List> _future = _load();

  Future<List> _load() async =>
      (await api.get('/trips', queryParameters: {'status': _tabs[_tab].$2})).data as List;

  void _reload() => setState(() { _future = _load(); });

  Future<void> _create() async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const CreateTripScreen()));
    if (ok == true && mounted) {
      _tab = 2; // trip baru belum punya itinerary, jadi masuk ke Draf
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trip dibuat. Buka trip untuk menambah tempat ke itinerary.')));
    }
  }

  ({Color bg, Color fg}) _pill(String s) => switch (s) {
        'berlangsung' => (bg: const Color(0xFFD5F5E3), fg: const Color(0xFF0B5D3B)),
        'selesai' => (bg: const Color(0xFFE6EAF2), fg: const Color(0xFF334155)),
        'draf' => (bg: const Color(0xFFFFF1C2), fg: const Color(0xFF6B4E00)),
        _ => (bg: const Color(0xFFFFE3D6), fg: navy),
      };

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Trip saya', style: ps(24, FontWeight.w700, navy)),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: _create,
            child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: navy, shape: BoxShape.circle), child: const Icon(Icons.add, color: Colors.white)),
          ),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 8, children: [
          for (var i = 0; i < _tabs.length; i++)
            AppChip(_tabs[i].$1, selected: i == _tab, onTap: () { _tab = i; _reload(); }),
        ]),
        const SizedBox(height: 14),
        FutureBuilder<List>(
          future: _future,
          builder: (context, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
            }
            if (s.hasError) return ErrorText(errorMessage(s.error!));
            final list = s.data!;
            if (list.isEmpty) return _Kosong(onCreate: _create);
            return Column(children: [
              for (final t in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: toInt(t['id']))));
                      if (mounted) _reload();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Expanded(child: Text('${t['name']}', style: ps(16, FontWeight.w700, navy))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: _pill('${t['status']}').bg, borderRadius: BorderRadius.circular(999)),
                            child: Text('${t['status']}'.replaceFirstMapped(RegExp(r'^.'), (m) => m[0]!.toUpperCase()), style: ps(12, FontWeight.w600, _pill('${t['status']}').fg)),
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Text('${t['destination'] ?? ''}', style: ps(13, FontWeight.w400, muted)),
                        const SizedBox(height: 4),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('${rentang(t['start_date'] as String?, t['end_date'] as String?)} · ${t['people']} orang', style: ps(13, FontWeight.w400, muted)),
                          Text(rupiah(toNum(t['total_cost'])), style: ps(13, FontWeight.w600, deepAqua)),
                        ]),
                      ]),
                    ),
                  ),
                ),
            ]);
          },
        ),
      ]),
    );
  }
}

class _Kosong extends StatelessWidget {
  final VoidCallback onCreate;
  const _Kosong({required this.onCreate});
  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 36),
        Container(
          width: 150,
          height: 150,
          decoration: const BoxDecoration(color: Color(0xFFD6F3FB), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(color: sun, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text('Trip', style: ps(20, FontWeight.w700, navy)),
          ),
        ),
        const SizedBox(height: 14),
        Text('Belum ada trip', style: ps(20, FontWeight.w700, navy)),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text('Mulai rencanakan liburan pertamamu: pilih tempat, atur jadwal, dan lihat estimasi biayanya.',
              textAlign: TextAlign.center, style: ps(13, FontWeight.w400, muted)),
        ),
        const SizedBox(height: 20),
        AppButton('Buat trip baru', onPressed: onCreate),
      ]);
}