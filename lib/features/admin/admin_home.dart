import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/theme.dart';
import '../auth/auth_provider.dart';

/// Kerangka panel admin: baru menampilkan statistik dari GET /admin/stats.
/// Tabel destinasi, pengguna, trip, dan pemesanan menyusul sesuai desain Figma.
class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard admin', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        actions: [TextButton(onPressed: () => context.read<AuthProvider>().logout(), child: const Text('Keluar', style: TextStyle(color: Colors.white)))],
      ),
      body: FutureBuilder(
        future: api.get('/admin/stats'),
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (s.hasError) return Center(child: Text(errorMessage(s.error!)));
          final d = (s.data as dynamic).data as Map;
          final cards = [
            ('Pengguna', '${d['users']}', const Color(0xFFD6F3FB)),
            ('Trip dibuat', '${d['trips']}', const Color(0xFFFFE3D6)),
            ('Destinasi', '${d['attractions']}', const Color(0xFFFFF1C2)),
            ('Pesanan', '${d['bookings']}', const Color(0xFFE3DCFF)),
            ('Menunggu bayar', '${d['bookings_pending']}', const Color(0xFFFFF1C2)),
            ('Pendapatan bulan ini', rupiah(d['revenue_month'] as num), const Color(0xFFD5F5E3)),
          ];
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(spacing: 14, runSpacing: 14, children: [
              for (final c in cards)
                Container(
                  width: 200,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: c.$3, borderRadius: BorderRadius.circular(18)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.$1, style: const TextStyle(color: navy, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(c.$2, style: const TextStyle(color: navy, fontSize: 24, fontWeight: FontWeight.bold)),
                  ]),
                ),
            ]),
          );
        },
      ),
    );
  }
}
