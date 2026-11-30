import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/extra_widgets.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../auth/auth_provider.dart';
import '../places/add_to_trip_sheet.dart' show jumlahHari;

/// Estimasi biaya + patungan: GET /trips/{id}/costs, tambah biaya, atur peserta.
class CostScreen extends StatefulWidget {
  final int tripId;
  const CostScreen({super.key, required this.tripId});
  @override
  State<CostScreen> createState() => _CostScreenState();
}

class _CostScreenState extends State<CostScreen> {
  Map? _trip, _costs;
  String? _err;
  bool _loading = true;
  static const List<(String, String, Color)> _cats = [
    ('tiket', 'Tiket', coral),
    ('transport', 'Transport', Color(0xFF2EC4E6)),
    ('makan', 'Makan', sun),
    ('penginapan', 'Penginapan', Color(0xFF7B5CFF)),
    ('lainnya', 'Lainnya', Color(0xFF8FA3C7)),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await Future.wait([api.get('/trips/${widget.tripId}'), api.get('/trips/${widget.tripId}/costs')]);
      if (mounted) setState(() { _trip = r[0].data as Map; _costs = r[1].data as Map; _loading = false; _err = null; });
    } catch (e) {
      if (mounted) setState(() { _err = errorMessage(e); _loading = false; });
    }
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _call(Future<void> Function() f) async {
    try {
      await f();
      await _load();
    } catch (e) {
      _toast(errorMessage(e));
    }
  }

  Future<void> _setPeople(int n) async {
    if (n < 1 || n > 20) return;
    await _call(() => api.put('/trips/${widget.tripId}', data: {'people': n}));
  }

  Future<void> _addExpense(String key, String label) async {
    final amount = TextEditingController();
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Tambah biaya $label', style: ps(16, FontWeight.w600, navy)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: amount, keyboardType: TextInputType.number, inputFormatters: [RupiahFormatter()], autofocus: true, decoration: const InputDecoration(hintText: 'Rp 250.000')),
          const SizedBox(height: 8),
          TextField(controller: note, decoration: const InputDecoration(hintText: 'Catatan (opsional)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    final v = angka(amount.text);
    if (v <= 0) return _toast('Nominal harus lebih dari nol');
    await _call(() => api.post('/trips/${widget.tripId}/expenses', data: {'category': key, 'amount': v, 'note': note.text.trim()}));
  }

  Future<void> _invite() async {
    final name = await askText(context, 'Undang peserta', 'Nama peserta');
    if (name == null || name.isEmpty) return;
    await _call(() => api.post('/trips/${widget.tripId}/participants', data: {'name': name}));
  }

  Future<void> _removeParticipant(Map p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Hapus ${p['name']}?', style: ps(16, FontWeight.w600, navy)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) await _call(() => api.delete('/trips/${widget.tripId}/participants/${p['id']}'));
  }

  Widget _pill(String text, Color bg, Color fg, {VoidCallback? onTap, VoidCallback? onLong}) => InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        onLongPress: onLong,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
          child: Text(text, style: ps(12, FontWeight.w600, fg)),
        ),
      );

  Widget _step(String t, VoidCallback f) => InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: f,
        child: SizedBox(width: 30, height: 28, child: Center(child: Text(t, style: ps(16, FontWeight.w600, navy)))),
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_err != null) {
      return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [ErrorText(_err), const SizedBox(height: 14), AppButton('Coba lagi', onPressed: _load)]))));
    }
    final c = _costs!;
    final total = toNum(c['total']);
    final budget = toNum(c['budget']);
    final remaining = toNum(c['remaining']);
    final people = toInt(c['people']);
    final perPerson = toNum(c['per_person']);
    final me = context.read<AuthProvider>().user?.email;
    final cats = <String, num>{for (final x in (c['categories'] as List)) '${x['category']}': toNum(x['amount'])};
    final shown = _cats.where((x) => x.$1 != 'lainnya' || (cats[x.$1] ?? 0) > 0).toList();

    Widget legend((String, String, Color) x) {
      final v = cats[x.$1] ?? 0;
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _addExpense(x.$1, x.$2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: x.$3, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 6),
              Text(x.$2, style: ps(13, FontWeight.w400, muted)),
            ]),
            const SizedBox(height: 2),
            Text(v > 0 ? hargaSingkat(v) : 'Rp 0', style: ps(14, FontWeight.w700, navy)),
          ]),
        ),
      );
    }

    final segs = <Widget>[];
    for (final x in shown) {
      final v = cats[x.$1] ?? 0;
      if (v <= 0 || total <= 0) continue;
      if (segs.isNotEmpty) segs.add(const SizedBox(width: 2));
      segs.add(Expanded(flex: (v * 1000 / total).round().clamp(1, 100000).toInt(), child: ColoredBox(color: x.$3)));
    }
    if (segs.isEmpty) segs.add(const Expanded(child: ColoredBox(color: Color(0xFF1B3470))));

    final over = budget > 0 && remaining < 0;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: ListView(padding: EdgeInsets.fromLTRB(20, top + 8, 20, 24), children: [
        const Align(alignment: Alignment.centerLeft, child: BackCircle()),
        const SizedBox(height: 12),
        Text('Estimasi biaya', style: ps(24, FontWeight.w700, navy)),
        Text('${_trip!['name']} · ${jumlahHari(_trip!)} hari', style: ps(13, FontWeight.w400, muted)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Total estimasi', style: ps(13, FontWeight.w400, paleBlue)),
            const SizedBox(height: 6),
            Text(rupiah(total), style: ps(30, FontWeight.w700, Colors.white)),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(6), child: SizedBox(height: 12, child: Row(children: segs))),
          ]),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < shown.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Expanded(child: legend(shown[i])),
              const SizedBox(width: 10),
              Expanded(child: i + 1 < shown.length ? legend(shown[i + 1]) : const SizedBox()),
            ]),
          ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(budget > 0 ? 'Anggaran ${rupiah(budget)}' : 'Anggaran belum diatur', style: ps(13, FontWeight.w400, muted)),
              if (budget > 0) Text(over ? 'Lebih ${rupiah(-remaining)}' : 'Sisa ${rupiah(remaining)}', style: ps(13, FontWeight.w600, over ? danger : deepAqua)),
            ]),
            if (budget > 0) ...[
              const SizedBox(height: 8),
              Container(
                height: 8,
                decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(4)),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (total / budget).clamp(0.0, 1.0).toDouble(),
                  child: Container(decoration: BoxDecoration(color: over ? danger : success, borderRadius: BorderRadius.circular(4))),
                ),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: sun, width: 2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Patungan biaya', style: ps(14, FontWeight.w600, navy)),
              Row(children: [
                _step('−', () => _setPeople(people - 1)),
                Text('$people orang', style: ps(14, FontWeight.w600, navy)),
                _step('+', () => _setPeople(people + 1)),
              ]),
            ]),
            const SizedBox(height: 8),
            Text(rupiah(perPerson), style: ps(26, FontWeight.w700, navy)),
            const SizedBox(height: 8),
            Text('per orang · ${rupiah(total)} dibagi $people orang', style: ps(13, FontWeight.w400, muted)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in (c['participants'] as List).cast<Map>())
                _pill(
                  '${(me != null && p['email'] == me) ? 'Kamu' : p['name']} · ${toInt(p['paid']) == 1 ? 'Lunas' : 'Belum'}',
                  toInt(p['paid']) == 1 ? const Color(0xFFD5F5E3) : const Color(0xFFFFF1C2),
                  toInt(p['paid']) == 1 ? const Color(0xFF0B5D3B) : const Color(0xFF6B4E00),
                  onTap: () => _call(() => api.patch('/trips/${widget.tripId}/participants/${p['id']}', data: {'paid': toInt(p['paid']) != 1})),
                  onLong: (me != null && p['email'] == me) ? null : () => _removeParticipant(p),
                ),
              _pill('+ Undang', const Color(0xFFEAF1FC), navy, onTap: _invite),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        AppButton('Simpan trip', onPressed: () {
          final m = ScaffoldMessenger.of(context);
          Navigator.popUntil(context, (r) => r.isFirst);
          m.showSnackBar(const SnackBar(content: Text('Trip tersimpan')));
        }),
        const SizedBox(height: 10),
        Text('Ketuk kartu kategori untuk menambah biaya. Ketuk peserta untuk menandai lunas.', textAlign: TextAlign.center, style: ps(11, FontWeight.w400, muted)),
      ]),
    );
  }
}