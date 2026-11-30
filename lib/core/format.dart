import 'package:flutter/services.dart';

const _bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String tglPendek(DateTime d) => '${d.day} ${_bln[d.month - 1]}';
String tglApi(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// '2026-11-03 10:00:00' -> '3 Nov 2026'
String tglPanjang(Object? s) {
  final d = DateTime.tryParse('${s ?? ''}');
  return d == null ? '' : '${d.day} ${_bln[d.month - 1]} ${d.year}';
}

/// '2026-12-12', '2026-12-14' -> '12–14 Des'
String rentang(String? a, String? b) {
  final x = a == null ? null : DateTime.tryParse(a);
  final y = b == null ? null : DateTime.tryParse(b);
  if (x == null || y == null) return 'Tanggal belum diatur';
  if (x.month == y.month && x.year == y.year) return '${x.day}–${y.day} ${_bln[y.month - 1]}';
  return '${tglPendek(x)} – ${tglPendek(y)}';
}

String _ringkas(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1).replaceAll('.', ',');

/// 25000 -> 'Rp 25rb', 1500000 -> 'Rp 1,5jt', 0 -> 'Gratis'
String hargaSingkat(num n) {
  if (n <= 0) return 'Gratis';
  if (n >= 1000000) return 'Rp ${_ringkas(n / 1000000)}jt';
  if (n >= 1000) return 'Rp ${_ringkas(n / 1000)}rb';
  return 'Rp ${n.round()}';
}

/// 4.7 -> '4,7'
String nilai(num n) => n.toStringAsFixed(1).replaceAll('.', ',');

/// 'Kuta, Bali' -> 'Bali'
String daerah(Object? loc) {
  final s = '${loc ?? ''}';
  return s.isEmpty ? '' : s.split(',').last.trim();
}

/// '08:00:00' -> '08.00'
String jam(Object? t) {
  final s = '${t ?? ''}';
  return s.length < 5 ? '' : s.substring(0, 5).replaceAll(':', '.');
}

int toInt(Object? v) => int.tryParse('${v ?? ''}') ?? 0;
num toNum(Object? v) => num.tryParse('${v ?? ''}') ?? 0;

/// Mengetik angka otomatis menjadi 'Rp 2.000.000'
class RupiahFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue neu) {
    final digits = neu.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final s = digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
    final t = 'Rp $s';
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

int angka(String s) => int.tryParse(s.replaceAll(RegExp(r'\D'), '')) ?? 0;