import 'package:flutter/foundation.dart';

class ApiConfig {

  // IP của Laptop chạy Backend
  static const String lanIp = '10.113.103.231';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://$lanIp:3000/api';
    }

    return 'http://localhost:3000/api';
  }
}