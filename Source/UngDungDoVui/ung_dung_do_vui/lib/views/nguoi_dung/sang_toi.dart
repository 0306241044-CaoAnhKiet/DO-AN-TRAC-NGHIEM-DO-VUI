import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ung_dung_do_vui/views/nguoi_dung/dieu_huong_nguoi_dung.dart';
import 'package:ung_dung_do_vui/views/quan_tri/dieu_huong_quan_tri.dart';
import 'package:ung_dung_do_vui/config/api_config.dart';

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
  static String get _baseUrl => '${ApiConfig.baseUrl}/cai-dat';
  static int? _maNguoiDungHienTai;
  static bool _dangTaiTuServer = false;
  static bool _dangLuuThuCong = false;
  static bool _daLangNghe = false;

  static int? _layIdHopLe([int? maNguoiDung]) {
    return maNguoiDung ??
        _maNguoiDungHienTai ??
        DieuHuongNguoiDung.maNguoiDungMacDinh ??
        DieuHuongQuanTri.maQuanTriMacDinh;
  }

  static void _khoiTaoLangNghe() {
    if (_daLangNghe) return;
    _daLangNghe = true;
    appThemeNotifier.addListener(() {
      if (_dangTaiTuServer || _dangLuuThuCong) return;
      final int? id = _layIdHopLe();
      if (id == null) return;
      final bool isDark = appThemeNotifier.value == ThemeMode.dark;
      luuGiaoDien(id, isDark);
    });
  }

  // Đặt lại giao diện sáng trên RAM khi đăng xuất (không ghi đè DB của tài khoản)
  static void datLaiKhiDangXuat() {
    _maNguoiDungHienTai = null;
    _dangTaiTuServer = true;
    appThemeNotifier.value = ThemeMode.light;
    _dangTaiTuServer = false;
  }

  // Đọc giao diện Sáng / Tối từ SQL Server theo MaNguoiDung
  static Future<void> taiGiaoDien(int? maNguoiDung) async {
    _khoiTaoLangNghe();
    final int? id = _layIdHopLe(maNguoiDung);
    _maNguoiDungHienTai = id;
    if (id == null) return;

    try {
      final res = await http.get(Uri.parse('$_baseUrl/$id'));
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

  // Lưu giao diện Sáng / Tối xuống SQL Server
  static Future<void> luuGiaoDien(
    int? maNguoiDung,
    bool isDark, {
    bool baoLoi = false,
  }) async {
    final int? id = _layIdHopLe(maNguoiDung);
    if (id == null) {
      if (baoLoi) throw Exception('Không xác định được mã người dùng!');
      return;
    }

    _dangLuuThuCong = true;
    try {
      final res = await http.put(
        Uri.parse('$_baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'GiaoDien': isDark ? 'Tối' : 'Sáng'}),
      );

      if (res.statusCode != 200 && baoLoi) {
        final body = jsonDecode(res.body);
        throw Exception(body['message'] ?? 'Lỗi cập nhật giao diện!');
      }
    } catch (e) {
      if (baoLoi) rethrow;
    } finally {
      _dangLuuThuCong = false;
    }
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