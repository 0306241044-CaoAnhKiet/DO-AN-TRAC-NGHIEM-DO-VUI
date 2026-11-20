import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class QuenMatKhauViewModel extends ChangeNotifier {
  String? loi;

  String? _verificationId;
  bool _dangGuiMa = false;
  bool _daTuDongXacMinh = false;

  // Android Emulator kết nối Backend trên máy tính
  static const String baseUrl = 'http://10.0.2.2:3000';

  static const String apiPrefix = '/api/auth';

  // Chuẩn hóa số điện thoại Việt Nam sang +84
  String chuanHoaSDT(String sdt) {
    String so = sdt.replaceAll(RegExp(r'\D'), '');

    if (so.startsWith('0')) {
      so = '+84${so.substring(1)}';
    } else if (so.startsWith('84')) {
      so = '+$so';
    } else {
      so = '+84$so';
    }

    return so;
  }

  // Đọc lỗi Backend
  String docLoiBackend(String body) {
    try {
      final data = jsonDecode(body);

      if (data is Map) {
        return data['message']?.toString() ??
            data['loi']?.toString() ??
            data['error']?.toString() ??
            'Có lỗi xảy ra!';
      }
    } catch (_) {}

    return 'Có lỗi xảy ra, vui lòng thử lại!';
  }

  // KIỂM TRA SỐ ĐIỆN THOẠI TRONG SQL SERVER
  Future<bool> kiemTraSoDienThoai(String sdt) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$apiPrefix/quen-mat-khau/kiem-tra-sdt'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'sdt': sdt.trim()}),
      );

      if (response.statusCode != 200) {
        loi = docLoiBackend(response.body);
        return false;
      }

      return true;
    } catch (e) {
      loi = 'Lỗi kết nối Backend: $e';
      return false;
    }
  }

  // GỬI MÃ OTP
  Future<bool> guiMa(String soDienThoai) async {
    if (_dangGuiMa) return false;

    if (soDienThoai.trim().isEmpty) {
      loi = 'Vui lòng nhập số điện thoại!';
      notifyListeners();
      return false;
    }

    final sdt = soDienThoai.replaceAll(RegExp(r'[\s.-]'), '');

    if (!RegExp(r'^(0|\+?84)\d{9,10}$').hasMatch(sdt)) {
      loi = 'Số điện thoại không hợp lệ!';
      notifyListeners();
      return false;
    }

    loi = null;
    _verificationId = null;
    _daTuDongXacMinh = false;
    _dangGuiMa = true;
    notifyListeners();

    // Kiểm tra số điện thoại trong SQL Server
    final tonTai = await kiemTraSoDienThoai(soDienThoai);

    if (!tonTai) {
      _dangGuiMa = false;
      notifyListeners();
      return false;
    }

    final completer = Completer<bool>();

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: chuanHoaSDT(soDienThoai),

        // Firebase tự xác minh trên Android
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);

            _daTuDongXacMinh = true;

            if (!completer.isCompleted) {
              completer.complete(true);
            }
          } catch (e) {
            if (!completer.isCompleted) {
              completer.completeError(e);
            }
          }
        },

        // Xác minh thất bại
        verificationFailed: (FirebaseAuthException e) {
          if (!completer.isCompleted) {
            completer.completeError(
              Exception(e.message ?? 'Không thể gửi mã OTP!'),
            );
          }
        },

        // Gửi OTP thành công
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;

          if (!completer.isCompleted) {
            completer.complete(true);
          }
        },

        // Hết thời gian tự động xác minh
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },

        timeout: const Duration(seconds: 60),
      );

      final ketQua = await completer.future.timeout(
        const Duration(seconds: 65),
      );

      loi = null;
      _dangGuiMa = false;
      notifyListeners();

      return ketQua;
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      _dangGuiMa = false;
      notifyListeners();
      return false;
    }
  }

  // XÁC NHẬN OTP VÀ ĐỔI MẬT KHẨU
  Future<bool> xacNhan(
    String soDienThoai,
    String otp,
    String matKhauMoi,
    String xacNhanMatKhau,
  ) async {
    if (soDienThoai.trim().isEmpty ||
        matKhauMoi.isEmpty ||
        xacNhanMatKhau.isEmpty ||
        (!_daTuDongXacMinh && otp.trim().isEmpty)) {
      loi = 'Vui lòng nhập đầy đủ thông tin!';
      notifyListeners();
      return false;
    }

    if (matKhauMoi.length < 6) {
      loi = 'Mật khẩu phải có ít nhất 6 ký tự!';
      notifyListeners();
      return false;
    }

    if (matKhauMoi != xacNhanMatKhau) {
      loi = 'Mật khẩu xác nhận không khớp!';
      notifyListeners();
      return false;
    }

    if (!_daTuDongXacMinh && _verificationId == null) {
      loi = 'Vui lòng gửi mã OTP trước!';
      notifyListeners();
      return false;
    }

    try {
      User? user;

      if (_daTuDongXacMinh) {
        // Đã được Firebase tự động xác minh
        user = FirebaseAuth.instance.currentUser;
      } else {
        // Xác minh OTP người dùng nhập
        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: otp.trim(),
        );

        final userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );

        user = userCredential.user;
      }

      if (user == null) {
        throw Exception('Không thể xác minh số điện thoại!');
      }

      // Lấy Firebase ID Token
      final firebaseToken = await user.getIdToken(true);

      if (firebaseToken == null) {
        throw Exception('Không lấy được mã xác thực Firebase!');
      }

      // Gửi yêu cầu đổi mật khẩu về Backend
      final response = await http.post(
        Uri.parse('$baseUrl$apiPrefix/quen-mat-khau/doi-mat-khau'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $firebaseToken',
        },
        body: jsonEncode({'matKhauMoi': matKhauMoi}),
      );

      if (response.statusCode != 200) {
        throw Exception(docLoiBackend(response.body));
      }

      loi = null;
      _verificationId = null;
      _daTuDongXacMinh = false;

      await FirebaseAuth.instance.signOut();

      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      loi = e.message ?? 'Mã OTP không chính xác hoặc đã hết hạn!';
      notifyListeners();
      return false;
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
