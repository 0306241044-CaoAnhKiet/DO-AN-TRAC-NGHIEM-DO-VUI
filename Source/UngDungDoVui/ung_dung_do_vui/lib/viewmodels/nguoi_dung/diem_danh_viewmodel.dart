import 'package:flutter/foundation.dart';
import '../../models/diem_danh.dart';
import '../../models/nguoi_dung.dart';

class DiemDanhViewModel extends ChangeNotifier {
  DiemDanhViewModel._internal();

  static final DiemDanhViewModel instance = DiemDanhViewModel._internal();

  NguoiDung nguoiDung = NguoiDung(
    id: 'user_01',
    hoTen: 'Nguyễn Văn A',
    bacHang: 'Bậc Hạng Vàng',
    chuoiNgay: 0,
    xepHang: 12450,
    tongDiem: 40,
  );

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

  void kiemTraChuoiKhiMoApp() {
    final lanCuoi = _ngayDiemDanhCuoi;
    if (lanCuoi == null) return;

    final homNay = _chiLayNgay(DateTime.now());
    final ngayCuoi = _chiLayNgay(lanCuoi);
    final soNgayChenhLech = homNay.difference(ngayCuoi).inDays;

    if (soNgayChenhLech > 1) {
      nguoiDung.chuoiNgay = 0;
      _ngayDiemDanhCuoi = null;
      danhSach7Ngay = _taoDanhSach7NgayMoi();
      notifyListeners();
    } else if (soNgayChenhLech == 1 && nguoiDung.chuoiNgay % 7 == 0) {
      danhSach7Ngay = _taoDanhSach7NgayMoi();
      notifyListeners();
    }
  }

  bool get daDiemDanhHomNay {
    final lanCuoi = _ngayDiemDanhCuoi;
    if (lanCuoi == null) return false;
    return _chiLayNgay(lanCuoi) == _chiLayNgay(DateTime.now());
  }

  int get chiSoHomNay {
    if (daDiemDanhHomNay) {
      if (nguoiDung.chuoiNgay == 0) return 0;
      return (nguoiDung.chuoiNgay - 1) % 7;
    }
    return nguoiDung.chuoiNgay % 7;
  }

  NgayDiemDanh get thongTinHomNay => danhSach7Ngay[chiSoHomNay];

  String diemDanhTrangChu() {
    if (daDiemDanhHomNay) {
      return 'Bạn đã điểm danh hôm nay rồi. Hãy quay lại vào ngày mai!';
    }

    kiemTraChuoiKhiMoApp();
    final index = chiSoHomNay;
    final ngayHienTai = danhSach7Ngay[index];

    ngayHienTai.daDiemDanh = true;
    nguoiDung.chuoiNgay += 1;
    nguoiDung.tongDiem += 1;
    _ngayDiemDanhCuoi = DateTime.now();

    notifyListeners();
    return 'Điểm danh ${ngayHienTai.nhanHienThi} thành công! +1 điểm (Chuỗi ${nguoiDung.chuoiNgay} ngày)';
  }

  String diemDanhChiTiet() {
    if (daDiemDanhHomNay) {
      return 'Bạn đã điểm danh hôm nay rồi. Hãy quay lại vào ngày mai!';
    }

    kiemTraChuoiKhiMoApp();
    final index = chiSoHomNay;
    final ngayHienTai = danhSach7Ngay[index];
    final diemNhan = ngayHienTai.diemThucNhan;

    ngayHienTai.daDiemDanh = true;
    nguoiDung.chuoiNgay += 1;
    nguoiDung.tongDiem += diemNhan;
    _ngayDiemDanhCuoi = DateTime.now();

    notifyListeners();
    if (ngayHienTai.laNgayDacBiet) {
      return 'Chúc mừng Ngày đặc biệt! Nhận X2 = +$diemNhan điểm!';
    }
    return 'Điểm danh ${ngayHienTai.nhanHienThi} thành công! +$diemNhan điểm';
  }

  void congDiemSauKhiThi(int diemCong) {
    if (diemCong <= 0) return;
    nguoiDung.tongDiem += diemCong;
    notifyListeners();
  }
}