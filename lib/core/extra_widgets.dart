import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';

/// Bilah navigasi bawah sesuai desain: teks saja, tab aktif berlatar krem-oranye.
class AppNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const AppNavBar({super.key, required this.index, required this.onTap});
  static const labels = ['Beranda', 'Jelajahi', 'Trip', 'Pesan', 'Profil'];

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: border))),
      padding: EdgeInsets.fromLTRB(16, 10, 16, inset > 0 ? inset + 8 : 26),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (var i = 0; i < labels.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onTap(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(color: i == index ? const Color(0xFFFFE3D6) : Colors.transparent, borderRadius: BorderRadius.circular(14)),
              child: Text(labels[i], style: ps(12, i == index ? FontWeight.w600 : FontWeight.w400, i == index ? navy : muted)),
            ),
          ),
      ]),
    );
  }
}

/// Bar bawah: keterangan + harga di kiri, tombol utama di kanan.
class BottomBar extends StatelessWidget {
  final String? top, price;
  final String button;
  final VoidCallback onPressed;
  const BottomBar({super.key, this.top, this.price, required this.button, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: border))),
      padding: EdgeInsets.fromLTRB(20, 12, 20, inset > 0 ? inset + 8 : 30),
      child: Row(children: [
        if (price != null) ...[
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(top ?? '', style: ps(12, FontWeight.w400, muted)),
            Text(price!, style: ps(15, FontWeight.w700, navy)),
          ]),
          const SizedBox(width: 16),
        ],
        Expanded(child: AppButton(button, onPressed: onPressed)),
      ]),
    );
  }
}

class _DashedPainter extends CustomPainter {
  final Color color;
  final double radius;
  _DashedPainter(this.color, this.radius);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Tombol garis putus-putus ("+ Tambah tempat").
class DashedButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const DashedButton(this.label, {super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedPainter(deepAqua, 18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            child: Text(label, style: ps(14, FontWeight.w600, deepAqua)),
          ),
        ),
      );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Container(width: 44, height: 5, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(3))),
      );
}

/// Judul bagian dengan tautan di kanan (mis. "Populer" - "Lihat semua").
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: ps(16, FontWeight.w600, navy)),
        if (action != null) InkWell(onTap: onAction, child: Text(action!, style: ps(13, FontWeight.w500, deepAqua))),
      ]);
}

Future<String?> askText(BuildContext context, String title, String hint) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title, style: ps(16, FontWeight.w600, navy)),
      content: TextField(controller: c, autofocus: true, decoration: InputDecoration(hintText: hint)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Simpan')),
      ],
    ),
  );
}