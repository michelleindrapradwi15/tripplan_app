import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/data.dart';
import '../../core/extra_widgets.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../places/attraction_detail_screen.dart';
import '../places/place_cards.dart';

const _kategori = ['Semua', 'Pantai', 'Gunung', 'Kuliner', 'Budaya'];

void openAttraction(BuildContext context, Object? id) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => AttractionDetailScreen(id: toInt(id))));

Widget _pad(Widget c) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: c);

/// Tab Beranda sesuai desain: sapaan, pencarian, kategori, Pesan cepat, Populer, Rekomendasi.
class HomeTab extends StatefulWidget {
  final ValueChanged<int> onGoTab;
  const HomeTab({super.key, required this.onGoTab});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _cat = 'Semua';
  late Future<List> _f = Repo.attractions(refresh: true);

  Future<void> _refresh() async {
    setState(() { _f = Repo.attractions(refresh: true); });
    try { await _f; } catch (_) {}
  }

  Widget _tile(String letter, String label, Color bg) => Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => widget.onGoTab(3),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Container(width: 30, height: 30, alignment: Alignment.center, decoration: const BoxDecoration(color: navy, shape: BoxShape.circle), child: Text(letter, style: ps(13, FontWeight.w700, Colors.white))),
              const SizedBox(height: 6),
              Text(label, style: ps(12, FontWeight.w500, navy)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(padding: const EdgeInsets.only(top: 16, bottom: 24), children: [
        _pad(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Halo, traveler', style: ps(13, FontWeight.w400, muted)),
          Text('Mau ke mana?', style: ps(24, FontWeight.w700, navy)),
        ])),
        const SizedBox(height: 14),
        _pad(InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => widget.onGoTab(1),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Text('Cari tempat wisata', style: ps(14, FontWeight.w400, muted)),
          ),
        )),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            for (final c in _kategori) Padding(padding: const EdgeInsets.only(right: 8), child: AppChip(c, selected: c == _cat, onTap: () => setState(() => _cat = c))),
          ]),
        ),
        const SizedBox(height: 14),
        _pad(SectionTitle('Pesan cepat', action: 'Semua layanan', onAction: () => widget.onGoTab(3))),
        const SizedBox(height: 14),
        _pad(Row(children: [
          _tile('P', 'Pesawat', const Color(0xFFD6F3FB)),
          const SizedBox(width: 10),
          _tile('K', 'Kereta', const Color(0xFFFFF1C2)),
          const SizedBox(width: 10),
          _tile('M', 'Mobil', const Color(0xFFFFE3D6)),
          const SizedBox(width: 10),
          _tile('H', 'Hotel', const Color(0xFFE3DCFF)),
        ])),
        const SizedBox(height: 14),
        FutureBuilder<List>(
          future: _f,
          builder: (context, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
            }
            if (s.hasError) return _pad(ErrorText(errorMessage(s.error!)));
            final all = s.data!.cast<Map>().where((a) => _cat == 'Semua' || a['category'] == _cat).toList();
            final rekom = [...all]..sort((a, b) => toNum(b['rating_avg']).compareTo(toNum(a['rating_avg'])));
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _pad(SectionTitle('Populer', action: 'Lihat semua', onAction: () => widget.onGoTab(1))),
              const SizedBox(height: 14),
              if (all.isEmpty)
                _pad(Text('Belum ada tempat di kategori ini.', style: ps(13, FontWeight.w400, muted)))
              else
                SizedBox(
                  height: 204,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: all.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => PopularCard(a: all[i], onTap: () => openAttraction(context, all[i]['id'])),
                  ),
                ),
              const SizedBox(height: 14),
              _pad(const SectionTitle('Rekomendasi untukmu')),
              const SizedBox(height: 14),
              for (final a in rekom.take(3))
                Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: PlaceRow(a: a, onTap: () => openAttraction(context, a['id']))),
            ]);
          },
        ),
      ]),
    );
  }
}

/// Tab Jelajahi: pencarian dan filter kategori, data dari GET /attractions.
class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});
  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _search = TextEditingController();
  String _cat = 'Semua';
  Timer? _debounce;
  late Future<List> _f = _load();

  Future<List> _load() async => (await api.get('/attractions', queryParameters: {
        'limit': 100,
        if (_search.text.trim().isNotEmpty) 'q': _search.text.trim(),
        if (_cat != 'Semua') 'category': _cat,
      })).data as List;

  void _reload() => setState(() { _f = _load(); });

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c));
    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      Text('Jelajahi', style: ps(24, FontWeight.w700, navy)),
      const SizedBox(height: 14),
      TextField(
        controller: _search,
        style: ps(14, FontWeight.w400, navy),
        onChanged: (_) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 400), _reload);
        },
        decoration: InputDecoration(
          hintText: 'Cari destinasi atau tempat wisata',
          hintStyle: ps(14, FontWeight.w400, muted),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          border: b(border),
          enabledBorder: b(border),
          focusedBorder: b(navy),
        ),
      ),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final c in _kategori) AppChip(c, selected: c == _cat, onTap: () { _cat = c; _reload(); }),
      ]),
      const SizedBox(height: 14),
      FutureBuilder<List>(
        future: _f,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()));
          if (s.hasError) return ErrorText(errorMessage(s.error!));
          final list = s.data!.cast<Map>();
          if (list.isEmpty) return Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('Tidak ada tempat yang cocok.', style: ps(13, FontWeight.w400, muted))));
          return Column(children: [
            for (final a in list) Padding(padding: const EdgeInsets.only(bottom: 12), child: PlaceRow(a: a, onTap: () => openAttraction(context, a['id']))),
          ]);
        },
      ),
    ]);
  }
}