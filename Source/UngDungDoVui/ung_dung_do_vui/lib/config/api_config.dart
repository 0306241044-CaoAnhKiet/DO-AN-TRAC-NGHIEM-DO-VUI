
import 'package:flutter/foundation.dart';

class ApiConfig {
  // IP máy tính khi chạy trên điện thoại thật.
  static const String lanIp = '192.168.1.10';

  // true: Android Emulator
  // false: Điện thoại Android thật
  static const bool dungMayAoAndroid = true;

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final host = dungMayAoAndroid ? '10.0.2.2' : lanIp;
      return 'http://$host:3000';
    }

    return 'http://localhost:3000';
  }

  static String get apiUrl => '$baseUrl/api';
}
