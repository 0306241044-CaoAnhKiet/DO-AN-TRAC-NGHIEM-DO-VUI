import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/diem_danh.dart';
import '../../models/nguoi_dung.dart';

class DiemDanhViewModel extends ChangeNotifier {
  DiemDanhViewModel._internal();

  static final DiemDanhViewModel instance = DiemDanhViewModel._internal();

  static const String baseUrl = 'http://10.0.2.2:3000';

  late NguoiDung nguoiDung;

  String? _token;
  bool dangXuLy = false;

  List<NgayDiemDanh> danhSach7Ngay = _taoDanhSach7NgayMoi();

  DateTime? _ngayDiemDanhCuoi;

  static List<NgayDiemDanh> _taoDanhSach7NgayMoi() {
    return List.generate(7, (index) {
      final ngayThu = index + 1;

      return NgayDiemDanh(
        ngayThu: ngayThu,
        nhanHienThi: 'Ngày $ngayThu',
        diemCoBan: 1,
        laNgayDacBiet: ngayThu == 5,
        daDiemDanh: false,
      );
    });
  }

  DateTime _chiLayNgay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  // Nhận thông tin người dùng và JWT sau đăng nhập
  void capNhatNguoiDung(NguoiDung user, String token) {
    nguoiDung = user;
    _token = token;
    notifyListeners();
  }

  // Tải lại thông tin từ SQL Server
  Future<void> taiThongTinNguoiDung() async {
    if (_token == null) return;

    final response = await http.get(
      Uri.parse('$baseUrl/api/nguoi-dung/thong-tin'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Không thể tải thông tin!');
    }

    final thongTin = Map<String, dynamic>.from(data['data']);

    nguoiDung = NguoiDung.fromJson({
      'maNguoiDung': thongTin['MaNguoiDung'] ?? thongTin['maNguoiDung'],
      'tenTaiKhoan': thongTin['TenTaiKhoan'] ?? thongTin['tenTaiKhoan'],
      'tenHienThi': thongTin['TenHienThi'] ?? thongTin['tenHienThi'],
      'tenCapBac': thongTin['TenCapBac'] ?? thongTin['tenCapBac'],
      'diemSo': thongTin['DiemSo'] ?? thongTin['diemSo'],
      'chuoiNgay': thongTin['ChuoiNgay'] ?? thongTin['chuoiNgay'],
      'xepHang': thongTin['XepHang'] ?? thongTin['xepHang'],
      'anhDaiDien': thongTin['AnhDaiDien'] ?? thongTin['anhDaiDien'],
    });

    final ngayCuoi =
        thongTin['NgayDiemDanhCuoi'] ?? thongTin['ngayDiemDanhCuoi'];

    _ngayDiemDanhCuoi = ngayCuoi == null
        ? null
        : DateTime.tryParse(ngayCuoi.toString().substring(0, 10));

    _capNhatTrangThai7Ngay();

    notifyListeners();
  }

  void _capNhatTrangThai7Ngay() {
    danhSach7Ngay = _taoDanhSach7NgayMoi();

    if (nguoiDung.chuoiNgay <= 0) return;

    final soNgayTrongChuKy = ((nguoiDung.chuoiNgay - 1) % 7) + 1;

    for (int i = 0; i < soNgayTrongChuKy; i++) {
      danhSach7Ngay[i].daDiemDanh = true;
    }
  }

  void kiemTraChuoiKhiMoApp() {
    if (_ngayDiemDanhCuoi == null) return;

    final homNay = _chiLayNgay(DateTime.now());
    final ngayCuoi = _chiLayNgay(_ngayDiemDanhCuoi!);

    if (homNay.difference(ngayCuoi).inDays > 1) {
      _capNhatTrangThai7Ngay();
      notifyListeners();
    }
  }

  bool get daDiemDanhHomNay {
    if (_ngayDiemDanhCuoi == null) return false;

    return _chiLayNgay(_ngayDiemDanhCuoi!) == _chiLayNgay(DateTime.now());
  }

  int get chiSoHomNay {
    if (daDiemDanhHomNay) {
      return (nguoiDung.chuoiNgay - 1) % 7;
    }

    return nguoiDung.chuoiNgay % 7;
  }

  NgayDiemDanh get thongTinHomNay => danhSach7Ngay[chiSoHomNay];

  // Gọi API điểm danh
  Future<String> _diemDanh() async {
    if (_token == null) {
      return 'Phiên đăng nhập không hợp lệ!';
    }

    if (dangXuLy) {
      return 'Đang xử lý điểm danh!';
    }

    if (daDiemDanhHomNay) {
      return 'Bạn đã điểm danh hôm nay rồi. Hãy quay lại vào ngày mai!';
    }

    dangXuLy = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/diem-danh'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 || data['success'] != true) {
        return data['message'] ?? 'Điểm danh thất bại!';
      }

      final ketQua = data['data'];

      // Lấy lại tổng điểm, chuỗi ngày và cấp bậc từ SQL Server
      final diemNhan = ketQua['diemNhan'] ?? 0;

      try {
        await taiThongTinNguoiDung();
      } catch (e) {
        // Điểm danh đã thành công trên server.
        // Không báo thất bại chỉ vì tải lại hồ sơ không thành công.
      }

      return 'Điểm danh thành công! +$diemNhan điểm '
          '(Chuỗi ${nguoiDung.chuoiNgay} ngày)';
    } catch (e) {
      return 'Không thể kết nối đến máy chủ!';
    } finally {
      dangXuLy = false;
      notifyListeners();
    }
  }

  Future<String> diemDanhTrangChu() async {
    return await _diemDanh();
  }

  Future<String> diemDanhChiTiet() async {
    return await _diemDanh();
  }

  // Điểm thưởng sau khi thi sẽ đồng bộ qua API riêng.
  // Tạm thời không tự cộng điểm ở Flutter nữa.
  void congDiemSauKhiThi(int diemCong) {
    // Sẽ kết nối API cộng điểm sau khi hoàn thiện phần làm bài.
  }
}
