import 'package:flutter/foundation.dart';

class ApiConfig {
  // Khi xuất file APK cài vào điện thoại thật, mở cmd gõ "ipconfig"
  // lấy địa chỉ IPv4 (ví dụ 192.168.1.15) và thay vào dòng dưới:
  static const String lanIp = '192.168.1.10';
   

  // Đổi thành true nếu chạy trên máy ảo Android, false nếu xuất APK cài điện thoại thật
  static const bool dungMayAoAndroid = true;

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final host = dungMayAoAndroid ? '10.0.2.2' : lanIp;
      return 'http://$host:3000/api';
    }
    return 'http://localhost:3000/api';
  }
}