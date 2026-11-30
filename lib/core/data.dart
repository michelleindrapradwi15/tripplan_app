import 'api_client.dart';

/// Daftar tempat wisata disimpan sekali agar foto dan nama bisa dipakai di banyak layar.
class Repo {
  static List? _attractions;

  static Future<List> attractions({bool refresh = false}) async {
    if (_attractions == null || refresh) {
      _attractions = (await api.get('/attractions', queryParameters: {'limit': 100})).data as List;
    }
    return _attractions!;
  }
}