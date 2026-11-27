import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../../config/api_config.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/nguoi_dung.dart';
import '../nguoi_dung/diem_danh_viewmodel.dart';

class ThongTinPhienDangNhap {
  final int? maNguoiDung;
  final bool laQuanTriVien;

  const ThongTinPhienDangNhap({
    required this.maNguoiDung,
    required this.laQuanTriVien,
  });
}

class DangNhapViewModel extends ChangeNotifier {
  String? loiTaiKhoan;
  String? loiMatKhau;
  String? loiChung;
  bool laLoiKetNoi = false;
  bool dangTai = false;

  String? token;
  Map<String, dynamic>? nguoiDung;

  static int? maNguoiDungHienTai;

  static const String _keyToken = 'auth_token';
  static const String _keyNguoiDung = 'auth_nguoi_dung';

  // Lưu trạng thái đăng nhập trên máy để đóng app mở lại không bắt đăng nhập lại
  static Future<void> _luuPhienDangNhap(
    String token,
    Map<String, dynamic> nguoiDung,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyToken, token);
      await prefs.setString(_keyNguoiDung, jsonEncode(nguoiDung));
    } catch (e) {
      debugPrint('Lỗi lưu trạng thái đăng nhập: $e');
    }
  }

  // Xóa trạng thái đăng nhập trên máy khi bấm Đăng xuất
  static Future<void> _xoaPhienDangNhap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);
      await prefs.remove(_keyNguoiDung);
    } catch (e) {
      debugPrint('Lỗi xóa trạng thái đăng nhập: $e');
    }
  }

  // Khôi phục trạng thái đăng nhập khi mở lại app
  static Future<ThongTinPhienDangNhap?> khoiPhucPhienDangNhap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString(_keyToken);
      final savedUserJson = prefs.getString(_keyNguoiDung);

      if (savedToken == null ||
          savedToken.isEmpty ||
          savedUserJson == null ||
          savedUserJson.isEmpty) {
        return null;
      }

      final Map<String, dynamic> savedUser = Map<String, dynamic>.from(
        jsonDecode(savedUserJson),
      );

      final rawId =
          savedUser['maNguoiDung'] ??
          savedUser['MaNguoiDung'] ??
          savedUser['id'];
      final maNguoiDung = int.tryParse(rawId?.toString() ?? '');
      final quyen = (savedUser['quyenTruyCap'] ?? '').toString().trim();
      final laQuanTriVien = quyen.toLowerCase() == 'admin';

      if (!laQuanTriVien && maNguoiDung == null) {
        return null;
      }

      maNguoiDungHienTai = maNguoiDung;

      // Khôi phục dữ liệu cho chức năng điểm danh
      final user = NguoiDung.fromJson(savedUser);
      final diemDanhVM = DiemDanhViewModel.instance;
      diemDanhVM.capNhatNguoiDung(user, savedToken);
      diemDanhVM.taiThongTinNguoiDung().catchError((e) {
        debugPrint('Lỗi tải thông tin điểm danh khi mở lại app: $e');
      });

      return ThongTinPhienDangNhap(
        maNguoiDung: maNguoiDung,
        laQuanTriVien: laQuanTriVien,
      );
    } catch (e) {
      debugPrint('Lỗi khôi phục trạng thái đăng nhập: $e');
      return null;
    }
  }

  // Kiểm tra định dạng tài khoản / số điện thoại
  String? _kiemTraTaiKhoan(String value) {
    final taiKhoan = value.trim();

    if (taiKhoan.isEmpty) {
      return 'Vui lòng nhập tên tài khoản hoặc số điện thoại!';
    }

    if (taiKhoan.length > 50) {
      return 'Tên tài khoản hoặc số điện thoại tối đa 50 ký tự!';
    }

    final laSoDienThoai = RegExp(r'^\+?\d+$').hasMatch(taiKhoan);

    if (laSoDienThoai) {
      String sdt = taiKhoan.replaceAll(RegExp(r'\D'), '');

      if (sdt.startsWith('84')) {
        sdt = '0${sdt.substring(2)}';
      }

      if (!RegExp(r'^0\d{9,10}$').hasMatch(sdt)) {
        return 'Số điện thoại không đúng định dạng!';
      }
    } else if (!RegExp(r'^[a-zA-Z0-9_.-]{3,50}$').hasMatch(taiKhoan)) {
      return 'Tên tài khoản từ 3–50 ký tự, không chứa dấu cách hoặc ký tự đặc biệt!';
    }

    return null;
  }

  // Kiểm tra định dạng mật khẩu
  String? _kiemTraMatKhau(String value) {
    if (value.isEmpty) {
      return 'Vui lòng nhập mật khẩu!';
    }

    if (value.length < 5 || value.length > 255) {
      return 'Mật khẩu phải có từ 5 đến 255 ký tự!';
    }

    return null;
  }

  void xoaLoiTaiKhoan() {
    if (loiTaiKhoan != null) {
      loiTaiKhoan = null;
      notifyListeners();
    }
  }

  void xoaLoiMatKhau() {
    if (loiMatKhau != null) {
      loiMatKhau = null;
      notifyListeners();
    }
  }

  bool get laQuanTriVien {
    final quyen = (nguoiDung?['quyenTruyCap'] ?? '').toString().trim();
    return quyen.toLowerCase() == 'admin';
  }

  Future<bool> dangNhap(String taiKhoan, String matKhau) async {
    loiTaiKhoan = _kiemTraTaiKhoan(taiKhoan);
    loiMatKhau = _kiemTraMatKhau(matKhau);
    loiChung = null;
    laLoiKetNoi = false;

    if (loiTaiKhoan != null || loiMatKhau != null) {
      notifyListeners();
      return false;
    }

    dangTai = true;
    notifyListeners();

    try {
      final response = await http
          .post(
            // Uri.parse('http://localhost:3000/api/auth/dang-nhap'),
            Uri.parse('${ApiConfig.baseUrl}/auth/dang-nhap'),
            // Uri.parse('http://192.168.2.3:3000/api/auth/dang-nhap'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'tenTaiKhoan': taiKhoan.trim(),
              'matKhau': matKhau,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        token = data['data']['token'];

        nguoiDung = Map<String, dynamic>.from(data['data']['nguoiDung']);

        // Lưu mã người dùng hiện tại để sử dụng ở màn hình hồ sơ
        maNguoiDungHienTai = int.tryParse(
          (nguoiDung!['maNguoiDung'] ??
                  nguoiDung!['MaNguoiDung'] ??
                  nguoiDung!['id'])
              .toString(),
        );

        // Lưu thông tin đăng nhập trên máy để đóng app mở lại không bắt đăng nhập nữa
        await _luuPhienDangNhap(token!, nguoiDung!);

        // Cập nhật người dùng và token cho chức năng điểm danh
        final user = NguoiDung.fromJson(nguoiDung!);

        final diemDanhVM = DiemDanhViewModel.instance;

        diemDanhVM.capNhatNguoiDung(user, token!);

        // Tải lại chuỗi điểm danh và trạng thái điểm danh hôm nay từ SQL Server
        try {
          await diemDanhVM.taiThongTinNguoiDung();
        } catch (e) {
          debugPrint('Lỗi tải thông tin điểm danh: $e');
        }

        return true;
      }

      // Lỗi định dạng trả về từ server theo từng trường (400)
      if (response.statusCode == 400 && data['field'] != null) {
        if (data['field'] == 'tenTaiKhoan') {
          loiTaiKhoan = data['message'];
        } else if (data['field'] == 'matKhau') {
          loiMatKhau = data['message'];
        } else {
          loiChung = data['message'] ?? 'Thông tin đăng nhập không hợp lệ!';
        }

        return false;
      }

      // Lỗi máy chủ (500+)
      if (response.statusCode >= 500) {
        laLoiKetNoi = true;
        loiChung = data['message'] ?? 'Máy chủ gặp sự cố, vui lòng thử lại!';
        return false;
      }

      // Lỗi sai tài khoản/mật khẩu hoặc tài khoản bị khóa/xóa/đang đăng nhập nơi khác
      loiChung = data['message'] ?? 'Đăng nhập thất bại!';
      return false;
    } on TimeoutException {
      laLoiKetNoi = true;
      loiChung = 'Kết nối đến máy chủ quá hạn. Vui lòng thử lại!';
      return false;
    } on SocketException {
      laLoiKetNoi = true;
      loiChung = 'Mất kết nối mạng hoặc không thể kết nối máy chủ!';
      return false;
    } catch (e) {
      laLoiKetNoi = true;
      loiChung = 'Không thể kết nối đến máy chủ. Vui lòng thử lại!';
      return false;
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  // Đăng xuất: gọi API chuyển TrangThaiDN từ 0 về lại 1 và xóa dữ liệu lưu trên máy
  static Future<void> dangXuat(int? maNguoiDung) async {
    final int? id = maNguoiDung ?? maNguoiDungHienTai;
    if (id != null && id > 0) {
      try {
        await http
            .post(
              Uri.parse('${ApiConfig.baseUrl}/auth/dang-xuat'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'maNguoiDung': id}),
            )
            .timeout(const Duration(seconds: 10));
      } catch (e) {
        debugPrint('Lỗi cập nhật trạng thái đăng xuất: $e');
      }
    }

    await _xoaPhienDangNhap();
    maNguoiDungHienTai = null;
  }
}