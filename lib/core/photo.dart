import 'package:flutter/material.dart';
import 'config.dart';

// Cadangan bila foto dari database belum bisa dimuat: pakai gambar bawaan aplikasi.
const _assetByKey = {
  'kuta': 'assets/images/kuta.jpg',
  'uluwatu': 'assets/images/uluwatu.jpg',
  'jimbaran': 'assets/images/jimbaran.jpg',
};

String? _assetFor(String? name) {
  final n = (name ?? '').toLowerCase();
  for (final e in _assetByKey.entries) {
    if (n.contains(e.key)) return e.value;
  }
  return null;
}

String fotoUrl(String u) => u.startsWith('http') ? u : '$apiBase/$u';

/// Foto tempat wisata. Urutan: foto dari database (photo_url) -> gambar bawaan -> kotak abu.
class Photo extends StatelessWidget {
  final Object? url;
  final String? name;
  final double? width, height;
  final double radius;
  const Photo({super.key, this.url, this.name, this.width, this.height, this.radius = 0});

  @override
  Widget build(BuildContext context) {
    final asset = _assetFor(name);
    final Widget fallback = asset != null
        ? Image.asset(asset, width: width, height: height, fit: BoxFit.cover)
        : Container(
            width: width,
            height: height,
            color: const Color(0xFFCCE7E6),
            alignment: Alignment.center,
            child: const Icon(Icons.image_outlined, color: Color(0xFF0B5F5E)),
          );
    final u = '${url ?? ''}';
    final Widget img = u.isEmpty || u == 'null'
        ? fallback
        : Image.network(
            fotoUrl(u),
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
            loadingBuilder: (context, child, p) => p == null ? child : fallback,
          );
    return radius == 0 ? img : ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}