import 'package:flutter/foundation.dart';

/// Alamat API. Emulator Android memakai 10.0.2.2 untuk menjangkau XAMPP di PC.
/// HP asli: ganti dengan IP laptop kamu, misalnya http://192.168.1.10/tripplan/api
String get apiBase {
  if (kIsWeb) return 'http://localhost/tripplan/api';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2/tripplan/api';
  }
  return 'http://localhost/tripplan/api';
}
