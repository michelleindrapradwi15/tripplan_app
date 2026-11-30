import 'package:flutter/material.dart';
import '../../core/format.dart';
import '../../core/photo.dart';
import '../../core/theme.dart';

/// Kartu "Populer": foto di atas, nama, daerah, dan harga (lebar 230).
class PopularCard extends StatelessWidget {
  final Map a;
  final VoidCallback onTap;
  const PopularCard({super.key, required this.a, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          width: 230,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Photo(url: a['photo_url'], name: '${a['name']}', width: 230, height: 124),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${a['name']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ps(14, FontWeight.w600, navy)),
                const SizedBox(height: 2),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(daerah(a['location']), style: ps(13, FontWeight.w400, muted)),
                  Text(hargaSingkat(toNum(a['ticket_price'])), style: ps(13, FontWeight.w600, deepAqua)),
                ]),
              ]),
            ),
          ]),
        ),
      );
}

/// Baris "Rekomendasi untukmu": foto 72, nama, daerah, rating dan harga.
class PlaceRow extends StatelessWidget {
  final Map a;
  final VoidCallback onTap;
  const PlaceRow({super.key, required this.a, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final rated = toInt(a['rating_count']) > 0;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
        child: Row(children: [
          Photo(url: a['photo_url'], name: '${a['name']}', width: 72, height: 72, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${a['name']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ps(14, FontWeight.w600, navy)),
              const SizedBox(height: 2),
              Text(daerah(a['location']), style: ps(13, FontWeight.w400, muted)),
              const SizedBox(height: 2),
              Text('${rated ? '${nilai(toNum(a['rating_avg']))} · ' : ''}${hargaSingkat(toNum(a['ticket_price']))}', style: ps(13, FontWeight.w600, deepAqua)),
            ]),
          ),
        ]),
      ),
    );
  }
}