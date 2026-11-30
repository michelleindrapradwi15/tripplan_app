import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'config.dart';

const _storage = FlutterSecureStorage();
const _tokenKey = 'token';

/// Satu klien untuk semua panggilan API; token otomatis ditempel.
final Dio api = Dio(BaseOptions(
  baseUrl: apiBase,
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 15),
))
  ..interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
    final t = await _storage.read(key: _tokenKey);
    if (t != null) options.headers['Authorization'] = 'Bearer $t';
    handler.next(options);
  }));

Future<void> saveToken(String t) => _storage.write(key: _tokenKey, value: t);
Future<void> clearToken() => _storage.delete(key: _tokenKey);
Future<String?> readToken() => _storage.read(key: _tokenKey);

/// Mengubah error Dio menjadi pesan yang ramah untuk pengguna.
String errorMessage(Object e) {
  if (e is DioException) {
    final d = e.response?.data;
    if (d is Map && d['error'] != null) return d['error'].toString();
    return 'Tidak bisa terhubung ke server. Pastikan XAMPP menyala.';
  }
  return 'Terjadi kesalahan.';
}