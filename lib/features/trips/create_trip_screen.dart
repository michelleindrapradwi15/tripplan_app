import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

/// Layar "Buat trip baru". Mengirim POST /trips ke API.
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});
  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _name = TextEditingController();
  final _dest = TextEditingController();
  final _budget = TextEditingController();
  DateTime? _start, _end;
  int _people = 2;
  final _style = <String>{};
  bool _busy = false;
  String? _error;
  static const _styles = ['Santai', 'Kuliner', 'Petualang', 'Budaya'];

  Future<void> _pick(bool isStart) async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day);
    final initial = (isStart ? _start : _end) ?? _start ?? first;
    final d = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365 * 3)),
    );
    if (d == null) return;
    setState(() {
      if (isStart) {
        _start = d;
        if (_end != null && _end!.isBefore(d)) _end = d;
      } else {
        _end = d;
        _start ??= d;
      }
    });
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) return setState(() => _error = 'Nama trip wajib diisi.');
    if (_dest.text.trim().isEmpty) return setState(() => _error = 'Tujuan wajib diisi.');
    if (_start == null || _end == null) return setState(() => _error = 'Pilih tanggal mulai dan selesai.');
    setState(() { _busy = true; _error = null; });
    try {
      await api.post('/trips', data: {
        'name': _name.text.trim(),
        'destination': _dest.text.trim(),
        'start_date': tglApi(_start!),
        'end_date': tglApi(_end!),
        'people': _people,
        'budget_per_person': angka(_budget.text),
        'travel_style': _style.toList(),
      });
      if (mounted) Navigator.pop(context, true);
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
    Widget stepBtn(String t, VoidCallback f) => InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: f,
          child: SizedBox(width: 32, height: 28, child: Center(child: Text(t, style: ps(16, FontWeight.w600, navy)))),
        );
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [BackCircle(), const SizedBox(width: 12), Text('Buat trip baru', style: ps(20, FontWeight.w700, navy))]),
              const SizedBox(height: 12),
              AppField('Nama trip', 'Contoh: Trip Bali', controller: _name),
              const SizedBox(height: 12),
              AppField('Tujuan', 'Contoh: Bali', controller: _dest),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: PickBox('Mulai', _start == null ? '12 Des' : tglPendek(_start!), filled: _start != null, onTap: () => _pick(true))),
                const SizedBox(width: 10),
                Expanded(child: PickBox('Selesai', _end == null ? '14 Des' : tglPendek(_end!), filled: _end != null, onTap: () => _pick(false))),
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Jumlah orang', style: ps(14, FontWeight.w400, navy)),
                  Row(children: [
                    stepBtn('−', () => setState(() { if (_people > 1) _people--; })),
                    SizedBox(width: 28, child: Center(child: Text('$_people', style: ps(14, FontWeight.w600, navy)))),
                    stepBtn('+', () => setState(() { if (_people < 20) _people++; })),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
              AppField('Anggaran per orang', 'Rp 2.000.000', controller: _budget, keyboard: TextInputType.number, formatters: [RupiahFormatter()]),
              const SizedBox(height: 12),
              Text('Gaya perjalanan', style: ps(16, FontWeight.w600, navy)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final s in _styles)
                  AppChip(s, selected: _style.contains(s), onTap: () => setState(() => _style.contains(s) ? _style.remove(s) : _style.add(s))),
              ]),
              if (_error != null) ...[const SizedBox(height: 12), ErrorText(_error)],
              const Spacer(),
              Padding(
                padding: EdgeInsets.fromLTRB(0, 24, 0, bottomInset > 18 ? bottomInset + 16 : 34),
                child: AppButton('Buat itinerary', busy: _busy, onPressed: _submit),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}