import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ung_dung_do_vui/models/nguoi_dung.dart';
import 'package:ung_dung_do_vui/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThongTinCaNhanViewModel extends ChangeNotifier {
  NguoiDung? nguoiDung;

  bool dangTai = false;
  String? loi;

  bool dangDoiMatKhau = false;
  String? loiDoiMatKhau;

  bool dangCapNhatHoSo = false;
  String? loiCapNhatHoSo;

  // Lấy thông tin hồ sơ từ API
  Future<void> layThongTinHoSo(int maNguoiDung) async {
    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/nguoi-dung/ho-so/$maNguoiDung'))
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        nguoiDung = NguoiDung.fromJson(Map<String, dynamic>.from(data['data']));
      } else {
        loi = data['message'] ?? 'Không thể lấy thông tin hồ sơ!';
      }
    } catch (e) {
      debugPrint('LOI API HO SO: $e');
      loi = 'Không thể kết nối đến máy chủ!';
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  // Cập nhật tên hiển thị và số điện thoại
  Future<bool> capNhatThongTinHoSo({
    required int maNguoiDung,
    String? tenHienThi,
    String? soDienThoai,
  }) async {
    dangCapNhatHoSo = true;
    loiCapNhatHoSo = null;
    notifyListeners();

    try {
      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/nguoi-dung/ho-so/$maNguoiDung'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'tenHienThi': tenHienThi,
              'soDienThoai': soDienThoai,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await layThongTinHoSo(maNguoiDung);
        return true;
      }

      loiCapNhatHoSo = data['message'] ?? 'Không thể cập nhật thông tin hồ sơ!';
      return false;
    } catch (e) {
      loiCapNhatHoSo = 'Không thể kết nối đến máy chủ!';
      return false;
    } finally {
      dangCapNhatHoSo = false;
      notifyListeners();
    }
  }

  // Kiểm tra dữ liệu đổi mật khẩu
  String kiemTraMatKhau({
    required String matKhauCu,
    required String matKhauMoi,
    required String xacNhanMatKhau,
  }) {
    if (matKhauCu.isEmpty || matKhauMoi.isEmpty || xacNhanMatKhau.isEmpty) {
      return 'Vui lòng nhập đầy đủ thông tin!';
    }

    if (matKhauMoi.length < 6) {
      return 'Mật khẩu mới phải có ít nhất 6 ký tự!';
    }

    if (matKhauCu == matKhauMoi) {
      return 'Mật khẩu mới không được trùng mật khẩu hiện tại!';
    }

    if (matKhauMoi != xacNhanMatKhau) {
      return 'Mật khẩu xác nhận không khớp!';
    }

    return '';
  }

  // Gọi API đổi mật khẩu và cập nhật SQL Server

  Future<bool> doiMatKhau({
    required int maNguoiDung,
    required String matKhauCu,
    required String matKhauMoi,
  }) async {
    dangDoiMatKhau = true;
    loiDoiMatKhau = null;
    notifyListeners();

    try {
      // Lấy JWT đã lưu khi đăng nhập
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        loiDoiMatKhau = 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại!';
        return false;
      }

      final response = await http
          .put(
            Uri.parse(
              '${ApiConfig.baseUrl}/nguoi-dung/doi-mat-khau/$maNguoiDung',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'maNguoiDung': maNguoiDung,
              'matKhauCu': matKhauCu,
              'matKhauMoi': matKhauMoi,
            }),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('DOI MAT KHAU STATUS: ${response.statusCode}');
      debugPrint('DOI MAT KHAU BODY: ${response.body}');

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return true;
      }

      loiDoiMatKhau = data['message'] ?? 'Không thể đổi mật khẩu!';
      return false;
    } catch (e) {
      debugPrint('LOI DOI MAT KHAU: $e');
      loiDoiMatKhau = 'Không thể kết nối đến máy chủ!';
      return false;
    } finally {
      dangDoiMatKhau = false;
      notifyListeners();
    }
  }
}
