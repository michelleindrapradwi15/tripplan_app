import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/data.dart';
import '../../core/extra_widgets.dart';
import '../../core/format.dart';
import '../../core/photo.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../places/add_to_trip_sheet.dart';
import '../places/attraction_detail_screen.dart';
import 'cost_screen.dart';

/// Itinerary: jadwal per hari dari GET /trips/{id}. Tambah tempat, hapus (tekan lama), lihat biaya.
class TripDetailScreen extends StatefulWidget {
  final int tripId;
  const TripDetailScreen({super.key, required this.tripId});
  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  Map? _trip;
  Map<int, Map> _att = {};
  String? _err;
  bool _loading = true;
  int _day = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await api.get('/trips/${widget.tripId}');
      final list = await Repo.attractions();
      if (!mounted) return;
      setState(() {
        _trip = r.data as Map;
        _att = {for (final a in list.cast<Map>()) toInt(a['id']): a};
        _loading = false;
        _err = null;
        if (_day > jumlahHari(_trip!)) _day = 1;
      });
    } catch (e) {
      if (mounted) setState(() { _err = errorMessage(e); _loading = false; });
    }
  }

  List<Map> get _items => (_trip!['items'] as List).cast<Map>().where((i) => toInt(i['day_no']) == _day).toList();

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  String _nextTime() {
    final it = _items;
    if (it.isEmpty) return '09:00';
    final t = '${it.last['start_time'] ?? ''}';
    if (t.length < 2) return '09:00';
    final h = (int.tryParse(t.substring(0, 2)) ?? 7) + 2;
    return '${h.clamp(6, 21).toString().padLeft(2, '0')}:00';
  }

  Future<void> _addPlace() async {
    final a = await showModalBottomSheet<Map>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const PickAttractionSheet(),
    );
    if (a == null) return;
    try {
      await api.post('/trips/${widget.tripId}/items', data: {'attraction_id': toInt(a['id']), 'day_no': _day, 'start_time': _nextTime()});
      await _load();
    } catch (e) {
      _toast(errorMessage(e));
    }
  }

  Future<void> _delete(Map item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Hapus dari itinerary?', style: ps(16, FontWeight.w600, navy)),
        content: Text('${item['title']}', style: ps(13, FontWeight.w400, muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await api.delete('/trips/${widget.tripId}/items/${item['id']}');
      await _load();
    } catch (e) {
      _toast(errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_err != null) {
      return Scaffold(
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [ErrorText(_err), const SizedBox(height: 14), AppButton('Coba lagi', onPressed: _load)]))),
      );
    }
    final t = _trip!;
    final days = jumlahHari(t);
    final items = _items;
    final total = items.fold<num>(0, (s, i) => s + toNum(i['cost_estimate']));
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      bottomNavigationBar: BottomBar(
        top: 'Total hari $_day',
        price: total > 0 ? hargaSingkat(total) : 'Rp 0',
        button: 'Lihat biaya',
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => CostScreen(tripId: widget.tripId)));
          _load();
        },
      ),
      body: Column(children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 20),
          decoration: const BoxDecoration(color: navy, borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pop(context),
              child: Container(width: 44, height: 44, decoration: const BoxDecoration(color: Color(0xFF1B3470), shape: BoxShape.circle), child: const Icon(Icons.arrow_back_ios_new, size: 14, color: Colors.white)),
            ),
            const SizedBox(height: 8),
            Text('${t['name']}', style: ps(24, FontWeight.w700, Colors.white)),
            Text('${rentang(t['start_date'] as String?, t['end_date'] as String?)} · ${t['people']} orang', style: ps(13, FontWeight.w400, paleBlue)),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var d = 1; d <= days; d++) Padding(padding: const EdgeInsets.only(right: 8), child: AppChip('Hari $d', selected: d == _day, onTap: () => setState(() => _day = d))),
              ]),
            ),
            const SizedBox(height: 14),
            if (items.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('Belum ada tempat di hari ini.', style: ps(13, FontWeight.w400, muted)))),
            for (var i = 0; i < items.length; i++) ...[
              _row(items[i]),
              if (i < items.length - 1 && '${items[i]['transport_note'] ?? ''}'.isNotEmpty)
                Padding(padding: const EdgeInsets.only(left: 54, top: 6), child: Text('${items[i]['transport_note']}', style: ps(12, FontWeight.w400, muted))),
              const SizedBox(height: 14),
            ],
            DashedButton('+ Tambah tempat', onTap: _addPlace),
          ]),
        ),
      ]),
    );
  }

  Widget _row(Map i) {
    final attId = i['attraction_id'] == null ? null : toInt(i['attraction_id']);
    final a = attId == null ? null : _att[attId];
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      SizedBox(width: 44, child: Text(jam(i['start_time']), style: ps(12, FontWeight.w600, deepAqua))),
      const SizedBox(width: 10),
      Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: attId == null ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => AttractionDetailScreen(id: attId))),
          onLongPress: () => _delete(i),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
            child: Row(children: [
              Photo(url: a?['photo_url'], name: '${i['title']}', width: 52, height: 52, radius: 12),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${i['title']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ps(14, FontWeight.w600, navy)),
                  Text(hargaSingkat(toNum(i['cost_estimate'])), style: ps(13, FontWeight.w600, deepAqua)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    ]);
  }
}