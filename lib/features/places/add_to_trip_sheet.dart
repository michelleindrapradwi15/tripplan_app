import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/data.dart';
import '../../core/extra_widgets.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../trips/create_trip_screen.dart';
import 'place_cards.dart';

int jumlahHari(Map trip) {
  final s = DateTime.tryParse('${trip['start_date'] ?? ''}');
  final e = DateTime.tryParse('${trip['end_date'] ?? ''}');
  if (s == null || e == null) return 1;
  return (e.difference(s).inDays + 1).clamp(1, 14).toInt();
}

String jamApi(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Lembar "Tambah ke trip": pilih trip, hari, dan jam. Mengirim POST /trips/{id}/items.
class AddToTripSheet extends StatefulWidget {
  final Map attraction;
  const AddToTripSheet({super.key, required this.attraction});
  @override
  State<AddToTripSheet> createState() => _AddToTripSheetState();
}

class _AddToTripSheetState extends State<AddToTripSheet> {
  List _trips = [];
  bool _loading = true, _busy = false;
  String? _error;
  int _sel = 0, _day = 1;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await api.get('/trips');
      if (mounted) setState(() { _trips = r.data as List; _loading = false; _sel = 0; _day = 1; });
    } catch (e) {
      if (mounted) setState(() { _error = errorMessage(e); _loading = false; });
    }
  }

  Future<void> _create() async {
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const CreateTripScreen()));
    if (ok == true) {
      setState(() => _loading = true);
      await _load();
    }
  }

  Future<void> _submit() async {
    final trip = _trips[_sel] as Map;
    setState(() { _busy = true; _error = null; });
    try {
      await api.post('/trips/${trip['id']}/items', data: {'attraction_id': toInt(widget.attraction['id']), 'day_no': _day, 'start_time': jamApi(_time)});
      if (mounted) Navigator.pop(context, '${trip['name']}');
    } catch (e) {
      if (mounted) setState(() { _error = errorMessage(e); _busy = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 24),
      child: _loading
          ? const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SheetHandle(),
              Text('Tambah ke trip', style: ps(18, FontWeight.w700, navy)),
              const SizedBox(height: 4),
              Text('${widget.attraction['name']}', style: ps(13, FontWeight.w400, muted)),
              const SizedBox(height: 14),
              if (_trips.isEmpty) ...[
                Text('Kamu belum punya trip. Buat trip dulu, lalu tambahkan tempat ini.', style: ps(13, FontWeight.w400, muted)),
                const SizedBox(height: 14),
                AppButton('Buat trip baru', onPressed: _create),
              ] else ...[
                for (var i = 0; i < _trips.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() { _sel = i; _day = 1; }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(color: i == _sel ? const Color(0xFFFFF1C2) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: i == _sel ? navy : border, width: i == _sel ? 2 : 1)),
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('${_trips[i]['name']}', style: ps(14, FontWeight.w600, navy)),
                          Text(rentang(_trips[i]['start_date'] as String?, _trips[i]['end_date'] as String?), style: ps(12, FontWeight.w400, muted)),
                        ]),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Text('Hari ke', style: ps(13, FontWeight.w500, navy)),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var d = 1; d <= jumlahHari(_trips[_sel] as Map); d++) AppChip('Hari $d', selected: d == _day, onTap: () => setState(() => _day = d)),
                ]),
                const SizedBox(height: 14),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final t = await showTimePicker(context: context, initialTime: _time);
                    if (t != null) setState(() => _time = t);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Jam kunjungan', style: ps(14, FontWeight.w400, navy)),
                      Text(_time.format(context), style: ps(14, FontWeight.w600, navy)),
                    ]),
                  ),
                ),
                if (_error != null) ...[const SizedBox(height: 12), ErrorText(_error)],
                const SizedBox(height: 14),
                AppButton('Tambahkan', busy: _busy, onPressed: _submit),
              ],
            ]),
    );
  }
}

/// Lembar pemilih tempat wisata (dipakai tombol "+ Tambah tempat" di itinerary).
class PickAttractionSheet extends StatelessWidget {
  const PickAttractionSheet({super.key});
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height * 0.7;
    return SizedBox(
      height: h,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SheetHandle(),
          Text('Pilih tempat', style: ps(18, FontWeight.w700, navy)),
          const SizedBox(height: 14),
          Expanded(
            child: FutureBuilder<List>(
              future: Repo.attractions(),
              builder: (context, s) {
                if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
                if (s.hasError) return ErrorText(errorMessage(s.error!));
                final list = s.data!.cast<Map>();
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => PlaceRow(a: list[i], onTap: () => Navigator.pop(context, list[i])),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}