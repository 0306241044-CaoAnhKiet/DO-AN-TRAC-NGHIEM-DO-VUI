import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/diem_danh.dart';
import '../../models/nguoi_dung.dart';
import '../../config/api_config.dart';


class DiemDanhViewModel extends ChangeNotifier {
  DiemDanhViewModel._internal();

  static final DiemDanhViewModel instance = DiemDanhViewModel._internal();

static String get baseUrl => ApiConfig.baseUrl;

 NguoiDung nguoiDung = NguoiDung();

  String? _token;
  String? get token => _token;
  bool dangXuLy = false;

  List<NgayDiemDanh> danhSach7Ngay = _taoDanhSach7NgayMoi();

  DateTime? _ngayDiemDanhCuoi;
  bool _daDiemDanhHomNay = false;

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

  DateTime _chiLayNgay(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day);
  }

  // Cập nhật người dùng và token sau đăng nhập
  void capNhatNguoiDung(NguoiDung user, String token) {
    nguoiDung = user;
    _token = token;

    _ngayDiemDanhCuoi = null;
    _daDiemDanhHomNay = false;
    danhSach7Ngay = _taoDanhSach7NgayMoi();

    notifyListeners();
  }

  // Đọc trạng thái boolean hoặc số từ API
  bool _docTrangThai(dynamic value) {
    return value == true || value == 1 || value == '1';
  }

  // Tải thông tin tài khoản và điểm danh từ SQL Server
  Future<void> taiThongTinNguoiDung() async {
    if (_token == null) {
      throw Exception('Phiên đăng nhập không hợp lệ!');
    }

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_token',
    };

    // 1. Lấy thông tin tài khoản
    final response = await http
        .get(Uri.parse('$baseUrl/api/nguoi-dung/thong-tin'), headers: headers)
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Không thể tải thông tin!');
    }

    final thongTin = Map<String, dynamic>.from(data['data']);

    // 2. Lấy thông tin điểm danh
    final responseDiemDanh = await http
        .get(Uri.parse('$baseUrl/api/diem-danh/thong-tin'), headers: headers)
        .timeout(const Duration(seconds: 15));

    final dataDiemDanh = jsonDecode(responseDiemDanh.body);

    if (responseDiemDanh.statusCode != 200 || dataDiemDanh['success'] != true) {
      throw Exception(
        dataDiemDanh['message'] ?? 'Không thể tải thông tin điểm danh!',
      );
    }

    final thongTinDiemDanh = Map<String, dynamic>.from(dataDiemDanh['data']);

    // 3. Lấy chuỗi điểm danh
    final chuoiNgay =
        int.tryParse(
          '${thongTinDiemDanh['chuoiNgay'] ?? thongTinDiemDanh['ChuoiNgay'] ?? 0}',
        ) ??
        0;

    // 4. Lấy ngày điểm danh cuối
    final ngayCuoi =
        thongTinDiemDanh['ngayDiemDanh'] ?? thongTinDiemDanh['NgayDiemDanh'];

    if (ngayCuoi == null) {
      _ngayDiemDanhCuoi = null;
    } else {
      // Chỉ lấy phần YYYY-MM-DD để tránh sai lệch múi giờ
      final ngayText = ngayCuoi.toString().substring(0, 10);
      _ngayDiemDanhCuoi = DateTime.tryParse(ngayText);
    }

    // 5. Trạng thái điểm danh hôm nay từ server
    final trangThai =
        thongTinDiemDanh['daDiemDanh'] ?? thongTinDiemDanh['DaDiemDanh'];

    _daDiemDanhHomNay = _docTrangThai(trangThai);

    // 6. Kiểm tra chuỗi có bị đứt không
    int chuoiHienThi = chuoiNgay;

    if (_ngayDiemDanhCuoi != null) {
      final homNay = _chiLayNgay(DateTime.now());
      final ngayCuoi = _chiLayNgay(_ngayDiemDanhCuoi!);

      if (homNay.difference(ngayCuoi).inDays > 1) {
        chuoiHienThi = 0;
        _daDiemDanhHomNay = false;
      }
    }

    // 7. Cập nhật thông tin người dùng
    nguoiDung = NguoiDung.fromJson({
      'maNguoiDung': thongTin['MaNguoiDung'] ?? thongTin['maNguoiDung'],
      'tenTaiKhoan': thongTin['TenTaiKhoan'] ?? thongTin['tenTaiKhoan'],
      'tenHienThi': thongTin['TenHienThi'] ?? thongTin['tenHienThi'],
      'tenCapBac': thongTin['TenCapBac'] ?? thongTin['tenCapBac'],
      'diemSo': thongTin['DiemSo'] ?? thongTin['diemSo'],
      'chuoiNgay': chuoiHienThi,
      'xepHang': thongTin['XepHang'] ?? thongTin['xepHang'],
      'anhDaiDien': thongTin['AnhDaiDien'] ?? thongTin['anhDaiDien'],
    });

    _capNhatTrangThai7Ngay();

    notifyListeners();
  }

  // Cập nhật trạng thái 7 ngày
  void _capNhatTrangThai7Ngay() {
    danhSach7Ngay = _taoDanhSach7NgayMoi();

    if (nguoiDung.chuoiNgay <= 0) return;

    final soNgayTrongChuKy = ((nguoiDung.chuoiNgay - 1) % 7) + 1;

    for (int i = 0; i < soNgayTrongChuKy; i++) {
      danhSach7Ngay[i].daDiemDanh = true;
    }
  }

  // Kiểm tra chuỗi khi mở ứng dụng
  void kiemTraChuoiKhiMoApp() {
    if (_ngayDiemDanhCuoi == null) return;

    final homNay = _chiLayNgay(DateTime.now());
    final ngayCuoi = _chiLayNgay(_ngayDiemDanhCuoi!);

    if (homNay.difference(ngayCuoi).inDays > 1) {
      _daDiemDanhHomNay = false;

      danhSach7Ngay = _taoDanhSach7NgayMoi();

      notifyListeners();
    }
  }

  // Đã điểm danh hôm nay chưa?
  bool get daDiemDanhHomNay => _daDiemDanhHomNay;

  // Xác định ngày hiện tại trong chu kỳ 7 ngày
  int get chiSoHomNay {
    if (nguoiDung.chuoiNgay <= 0) return 0;

    if (daDiemDanhHomNay) {
      return (nguoiDung.chuoiNgay - 1) % 7;
    }

    return nguoiDung.chuoiNgay % 7;
  }

  NgayDiemDanh get thongTinHomNay {
    return danhSach7Ngay[chiSoHomNay];
  }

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
      final response = await http
          .post(
            Uri.parse('$baseUrl/api/diem-danh'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_token',
            },
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 || data['success'] != true) {
        // Server báo đã điểm danh thì tải lại trạng thái
        if (response.statusCode == 400) {
          await taiThongTinNguoiDung();
        }

        return data['message'] ?? 'Điểm danh thất bại!';
      }

      final ketQua = data['data'];
      final diemNhan = ketQua['diemNhan'] ?? 0;

      // Tải lại dữ liệu mới nhất từ SQL Server
      await taiThongTinNguoiDung();

      return 'Điểm danh thành công! +$diemNhan điểm '
          '(Chuỗi ${nguoiDung.chuoiNgay} ngày)';
    } catch (e) {
      return 'Không thể đồng bộ dữ liệu: $e';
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

  // Điểm thưởng sau khi thi sẽ đồng bộ qua API riêng
  void congDiemSauKhiThi(int diemCong) {
    // Không tự cộng điểm ở Flutter
  }
}
