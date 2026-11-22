
import 'package:flutter/foundation.dart';

class ApiConfig {

  static const String lanIp = '192.168.100.159';

 
  static const bool dungMayAoAndroid = false;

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
