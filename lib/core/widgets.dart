import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

/// Logo TripPlan (menggantikan lingkaran "TP" di desain).
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 56});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset('assets/images/logo.png', width: size, height: size, fit: BoxFit.cover),
      );
}

/// Tombol bulat putih dengan panah kembali (44 x 44).
class BackCircle extends StatelessWidget {
  final VoidCallback? onTap;
  const BackCircle({super.key, this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ?? () => Navigator.maybePop(context),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: border)),
          child: const Icon(Icons.arrow_back_ios_new, size: 14, color: navy),
        ),
      );
}

/// Tombol utama (koral) atau outline (putih, garis navy). Tinggi sekitar 54 seperti di desain.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outline, busy;
  const AppButton(this.label, {super.key, this.onPressed, this.outline = false, this.busy = false});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: busy ? null : onPressed,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: outline ? Colors.white : coral,
            foregroundColor: navy,
            disabledBackgroundColor: outline ? Colors.white : const Color(0x99FF6B35),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: outline ? const BorderSide(color: navy, width: 1.5) : BorderSide.none,
            ),
          ),
          child: busy
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: navy))
              : Text(label, style: ps(15, FontWeight.w600, navy)),
        ),
      );
}

/// Kolom isian: label 13 medium, jarak 6, kotak putih radius 14.
class AppField extends StatelessWidget {
  final String label, hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged, onSubmitted;
  const AppField(this.label, this.hint,
      {super.key, this.controller, this.obscure = false, this.keyboard, this.formatters, this.onChanged, this.onSubmitted});
  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: ps(13, FontWeight.w500, navy)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        inputFormatters: formatters,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: ps(14, FontWeight.w400, navy),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: ps(14, FontWeight.w400, muted),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: b(border),
          enabledBorder: b(border),
          focusedBorder: b(navy, 1.5),
        ),
      ),
    ]);
  }
}

/// Kotak yang tampak seperti isian, tapi bisa diketuk (untuk tanggal).
class PickBox extends StatelessWidget {
  final String label, text;
  final bool filled;
  final VoidCallback onTap;
  const PickBox(this.label, this.text, {super.key, required this.filled, required this.onTap});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: ps(13, FontWeight.w500, navy)),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
            child: Text(text, style: ps(14, FontWeight.w400, filled ? navy : muted)),
          ),
        ),
      ]);
}

/// Chip pil: aktif = navy, tidak aktif = putih bergaris.
class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  const AppChip(this.label, {super.key, this.selected = false, this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? navy : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? navy : border),
          ),
          child: Text(label, style: ps(13, FontWeight.w400, selected ? Colors.white : navy)),
        ),
      );
}

/// Pesan galat kecil berwarna merah.
class ErrorText extends StatelessWidget {
  final String? text;
  const ErrorText(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      text == null ? const SizedBox.shrink() : Text(text!, style: ps(13, FontWeight.w400, danger));
}