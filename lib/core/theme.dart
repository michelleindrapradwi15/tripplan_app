import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna sesuai desain Figma
const navy = Color(0xFF0B1F4B);
const coral = Color(0xFFFF6B35);
const sun = Color(0xFFFFC93C);
const bgApp = Color(0xFFF4F9FF);
const border = Color(0xFFDCE6F5);
const muted = Color(0xFF475A7A);
const deepAqua = Color(0xFF0077A3);
const paleBlue = Color(0xFFC9D6F2);
const dotMuted = Color(0xFF5C73A8);
const danger = Color(0xFFC2310F);
const success = Color(0xFF1F9D6B);

// Gaya teks Poppins
TextStyle ps(
  double size,
  FontWeight w,
  Color c, {
  double? height,
}) {
  return GoogleFonts.poppins(
    fontSize: size,
    fontWeight: w,
    color: c,
    height: height,
  );
}

// Theme aplikasi
ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bgApp,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navy,
    ).copyWith(
      primary: navy,
      secondary: coral,
    ),
  );
}

// Format Rupiah
String rupiah(num n) {
  final value = n.round().toString();
  final formatted = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp $formatted';
}