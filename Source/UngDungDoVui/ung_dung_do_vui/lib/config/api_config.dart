
import 'package:flutter/foundation.dart';

class ApiConfig {
  // IP của Laptop chạy Backend
  static const String lanIp = '192.168.1.222';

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
