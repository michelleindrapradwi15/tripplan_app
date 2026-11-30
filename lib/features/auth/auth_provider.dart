import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../core/api_client.dart';

class AppUser {
  final int id;
  final String name, email, role;
  AppUser(this.id, this.name, this.email, this.role);
  factory AppUser.fromJson(Map j) =>
      AppUser(int.parse('${j['id']}'), '${j['name']}', '${j['email']}', '${j['role']}');
}

class AuthProvider extends ChangeNotifier {
  AppUser? user;
  bool loading = true; // true selama mengecek token tersimpan
  bool justRegistered = false; // true -> tampilkan layar "Akun berhasil dibuat"
  bool get isAdmin => user?.role == 'admin';

  Future<void> tryAutoLogin() async {
    try {
      if (await readToken() != null) {
        final r = await api.get('/me');
        user = AppUser.fromJson(r.data as Map);
      }
    } on DioException catch (e) {
      final c = e.response?.statusCode;
      if (c == 401 || c == 403) await clearToken(); // token kedaluwarsa atau akun diblokir
    }
    loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final r = await api.post('/auth/login', data: {'email': email, 'password': password});
    await _accept(r.data as Map);
  }

  /// Daftar langsung masuk, tanpa kode verifikasi.
  Future<void> register(String name, String email, String password) async {
    final r = await api.post('/auth/register', data: {'name': name, 'email': email, 'password': password});
    justRegistered = true;
    await _accept(r.data as Map);
  }

  void finishWelcome() {
    justRegistered = false;
    notifyListeners();
  }

  Future<void> _accept(Map d) async {
    await saveToken('${d['token']}');
    user = AppUser.fromJson(d['user'] as Map);
    notifyListeners();
  }

  Future<void> logout() async {
    await clearToken();
    user = null;
    justRegistered = false;
    notifyListeners();
  }
}