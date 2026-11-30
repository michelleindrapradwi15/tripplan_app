import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/extra_widgets.dart';
import '../../core/format.dart';
import '../../core/photo.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'add_to_trip_sheet.dart';

/// Detail wisata: foto, info, fasilitas, ulasan, dan tombol "Tambah ke trip".
class AttractionDetailScreen extends StatefulWidget {
  final int id;
  const AttractionDetailScreen({super.key, required this.id});
  @override
  State<AttractionDetailScreen> createState() => _AttractionDetailScreenState();
}

class _AttractionDetailScreenState extends State<AttractionDetailScreen> {
  Map? _a;
  List _reviews = [];
  String? _err;
  bool _loading = true, _all = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _err = null; });
    try {
      final r = await Future.wait([api.get('/attractions/${widget.id}'), api.get('/attractions/${widget.id}/reviews')]);
      if (!mounted) return;
      setState(() { _a = r[0].data as Map; _reviews = r[1].data as List; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _err = errorMessage(e); _loading = false; });
    }
  }

  int _star(int s) {
    final d = _a!['rating_distribution'];
    return d is Map ? toInt(d['$s']) : 0;
  }

  Future<void> _addToTrip() async {
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => AddToTripSheet(attraction: _a!),
    );
    if (name != null && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ditambahkan ke $name')));
  }

  Future<void> _writeReview() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom), child: _ReviewSheet(attractionId: widget.id)),
    );
    if (ok == true) {
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ulasan terkirim')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final price = _a == null ? 0 : toNum(_a!['ticket_price']);
    return Scaffold(
      bottomNavigationBar: _a == null
          ? null
          : BottomBar(top: 'Mulai dari', price: price > 0 ? '${hargaSingkat(price)} /orang' : 'Gratis', button: 'Tambah ke trip', onPressed: _addToTrip),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _err != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [ErrorText(_err), const SizedBox(height: 14), AppButton('Coba lagi', onPressed: _load)])))
              : _content(),
    );
  }

  Widget _content() {
    final a = _a!;
    final avg = toNum(a['rating_avg']);
    final count = toInt(a['rating_count']);
    final fac = (a['facilities'] is List) ? (a['facilities'] as List) : const [];
    final shown = _all ? _reviews : _reviews.take(3).toList();
    Widget tile(String l, String v, Color bg) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l, style: ps(12, FontWeight.w400, navy)),
              const SizedBox(height: 2),
              Text(v.isEmpty ? '-' : v, style: ps(13, FontWeight.w600, navy)),
            ]),
          ),
        );
    return ListView(padding: EdgeInsets.zero, children: [
      Stack(children: [
        Photo(url: a['photo_url'], name: '${a['name']}', width: double.infinity, height: 300),
        Positioned(top: MediaQuery.of(context).padding.top + 8, left: 20, child: const BackCircle()),
      ]),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Text('${a['name']}', style: ps(22, FontWeight.w700, navy))),
            Text(count > 0 ? '${nilai(avg)} / 5' : 'Belum ada rating', style: ps(14, FontWeight.w600, navy)),
          ]),
          const SizedBox(height: 14),
          Text('${a['location'] ?? ''} · ${a['category']}', style: ps(13, FontWeight.w400, muted)),
          const SizedBox(height: 14),
          Row(children: [
            tile('Jam buka', '${a['open_hours'] ?? ''}'.replaceAll('-', '–'), const Color(0xFFD6F3FB)),
            const SizedBox(width: 8),
            tile('Tiket', hargaSingkat(toNum(a['ticket_price'])), const Color(0xFFFFE3D6)),
            const SizedBox(width: 8),
            tile('Durasi', '${a['duration'] ?? ''}'.replaceAll('-', '–'), const Color(0xFFFFF1C2)),
          ]),
          const SizedBox(height: 14),
          Text('Tentang', style: ps(16, FontWeight.w600, navy)),
          const SizedBox(height: 14),
          Text('${a['description'] ?? 'Belum ada deskripsi.'}', style: ps(13, FontWeight.w400, muted)),
          if (fac.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Fasilitas', style: ps(16, FontWeight.w600, navy)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final f in fac) AppChip('$f')]),
          ],
          const SizedBox(height: 14),
          SectionTitle('Ulasan', action: _reviews.length > 3 ? (_all ? 'Lebih sedikit' : 'Lihat semua') : null, onAction: () => setState(() => _all = !_all)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
            child: Row(children: [
              Column(children: [
                Text(count > 0 ? nilai(avg) : '-', style: ps(34, FontWeight.w700, navy)),
                Text('$count ulasan', style: ps(11, FontWeight.w400, muted)),
              ]),
              const SizedBox(width: 16),
              Expanded(
                child: Column(children: [
                  for (var s = 5; s >= 1; s--)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.5),
                      child: Row(children: [
                        SizedBox(width: 10, child: Text('$s', style: ps(11, FontWeight.w400, muted))),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(4)),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: count == 0 ? 0.0 : (_star(s) / count).clamp(0.0, 1.0).toDouble(),
                              child: Container(decoration: BoxDecoration(color: sun, borderRadius: BorderRadius.circular(4))),
                            ),
                          ),
                        ),
                      ]),
                    ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          if (_reviews.isEmpty) Text('Belum ada ulasan. Jadilah yang pertama!', style: ps(13, FontWeight.w400, muted)),
          for (final r in shown)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: 34, height: 34, alignment: Alignment.center, decoration: const BoxDecoration(color: Color(0xFFD6F3FB), shape: BoxShape.circle), child: Text(_initials('${r['user_name']}'), style: ps(12, FontWeight.w700, navy))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${r['user_name']}', style: ps(13, FontWeight.w600, navy)),
                    Text(tglPanjang(r['created_at']), style: ps(11, FontWeight.w400, muted)),
                  ])),
                  Text('${r['rating']} / 5', style: ps(13, FontWeight.w600, deepAqua)),
                ]),
                const SizedBox(height: 6),
                Text('${r['comment'] ?? ''}', style: ps(13, FontWeight.w400, navy)),
              ]),
            ),
          AppButton('Tulis ulasan', outline: true, onPressed: _writeReview),
        ]),
      ),
    ]);
  }

  String _initials(String n) {
    final p = n.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    return (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
  }
}

class _ReviewSheet extends StatefulWidget {
  final int attractionId;
  const _ReviewSheet({required this.attractionId});
  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _rating = 5;
  final _comment = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _send() async {
    setState(() { _busy = true; _error = null; });
    try {
      await api.post('/attractions/${widget.attractionId}/reviews', data: {'rating': _rating, 'comment': _comment.text.trim()});
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() { _error = errorMessage(e); _busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SheetHandle(),
          Text('Tulis ulasan', style: ps(18, FontWeight.w700, navy)),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [for (var i = 1; i <= 5; i++) AppChip('$i / 5', selected: i == _rating, onTap: () => setState(() => _rating = i))]),
          const SizedBox(height: 14),
          AppField('Komentar', 'Ceritakan pengalamanmu', controller: _comment),
          if (_error != null) ...[const SizedBox(height: 12), ErrorText(_error)],
          const SizedBox(height: 14),
          AppButton('Kirim ulasan', busy: _busy, onPressed: _send),
        ]),
      );
}