import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

final ValueNotifier<ThemeMode> appThemeNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.light,
);

// Bộ lọc chuyển nền sáng -> tối, chữ đen -> trắng nhưng giữ nguyên màu chủ đạo
const ColorFilter boLocGiaoDienToi = ColorFilter.matrix(<double>[
   0.5116, -1.2731, -0.1285, 0, 245,
  -0.3784, -0.3831, -0.1285, 0, 245,
  -0.3784, -1.2731,  0.7615, 0, 245,
   0,       0,       0,      1,   0,
]);

class QuanLyGiaoDien {
  static const String _baseUrl = 'http://10.0.2.2:3000/api/cai-dat';
  static int? _maNguoiDungHienTai;
  static bool _dangTaiTuServer = false;
  static bool _daLangNghe = false;

  static void _khoiTaoLangNghe() {
    if (_daLangNghe) return;
    _daLangNghe = true;
    appThemeNotifier.addListener(() {
      if (_dangTaiTuServer || _maNguoiDungHienTai == null) return;
      final bool isDark = appThemeNotifier.value == ThemeMode.dark;
      luuGiaoDien(_maNguoiDungHienTai, isDark);
    });
  }

  // Đọc giao diện từ database khi vào điều hướng User hoặc Admin
  static Future<void> taiGiaoDien(int? maNguoiDung) async {
    _khoiTaoLangNghe();
    _maNguoiDungHienTai = maNguoiDung;
    if (maNguoiDung == null) return;

    try {
      final res = await http.get(Uri.parse('$_baseUrl/$maNguoiDung'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final raw = (body is Map && body['data'] is Map) ? body['data'] : body;
        final String giaoDien =
            (raw['GiaoDien'] ?? raw['giaoDien'] ?? 'Sáng').toString().trim();

        _dangTaiTuServer = true;
        appThemeNotifier.value =
            giaoDien == 'Tối' ? ThemeMode.dark : ThemeMode.light;
        _dangTaiTuServer = false;
      }
    } catch (_) {
      _dangTaiTuServer = false;
    }
  }

  // Lưu giao diện Sáng / Tối xuống database
  static Future<void> luuGiaoDien(int? maNguoiDung, bool isDark) async {
    final int? id = maNguoiDung ?? _maNguoiDungHienTai;
    if (id == null) return;

    try {
      await http.put(
        Uri.parse('$_baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'GiaoDien': isDark ? 'Tối' : 'Sáng'}),
      );
    } catch (_) {}
  }
}

class AppTheme extends StatelessWidget {
  final Widget child;

  const AppTheme({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF448AFF),
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF303030),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF448AFF),
              brightness: Brightness.dark,
            ),
          ),
          home: child,
        );
      },
    );
  }
}