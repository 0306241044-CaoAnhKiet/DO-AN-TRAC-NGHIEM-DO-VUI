import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/cau_hoi.dart';
import '../../models/dap_an.dart';
import '../../models/lich_su.dart';
import 'chu_de_viewmodel.dart';
import 'diem_danh_viewmodel.dart';

class LamBaiViewModel extends ChangeNotifier {
  final String maChuDe;
  final String tieuDeHienThi;

  late final List<CauHoi> _danhSachCauHoi;
  late final List<int?> _dapAnNguoiDungChon;

  int _cauHienTaiIndex = 0;
  int _soLanDungGoiY = 0;
  final int toiDaGoiY = 2;
  bool _daHienGoiYOCauHienTai = false;

  static const int tongThoiGianGiay = 15 * 60;
  int _thoiGianConLaiGiay = tongThoiGianGiay;
  Timer? _timer;
  bool _daNopBai = false;

  LamBaiViewModel({
    required this.maChuDe,
    required this.tieuDeHienThi,
  }) {
    _danhSachCauHoi = _layDanhSachCauHoiTheoChuDe(maChuDe);
    _dapAnNguoiDungChon = List<int?>.filled(_danhSachCauHoi.length, null);
    _batDauDemNguoc();
  }

  List<CauHoi> get danhSachCauHoi => _danhSachCauHoi;
  int get tongSoCau => _danhSachCauHoi.length;
  int get cauHienTaiIndex => _cauHienTaiIndex;
  CauHoi get cauHienTai => _danhSachCauHoi[_cauHienTaiIndex];
  int? get dapAnDaChonHienTai => _dapAnNguoiDungChon[_cauHienTaiIndex];
  bool get daTraLoiCauHienTai => dapAnDaChonHienTai != null;
  int get soLanDungGoiY => _soLanDungGoiY;
  bool get daHienGoiYOCauHienTai => _daHienGoiYOCauHienTai;
  int get thoiGianConLaiGiay => _thoiGianConLaiGiay;

  double get tienDoPhanTram =>
      tongSoCau == 0 ? 0 : (_cauHienTaiIndex + 1) / tongSoCau;

  String get chuoiThoiGianConLai {
    final int phut = _thoiGianConLaiGiay ~/ 60;
    final int giay = _thoiGianConLaiGiay % 60;
    return 'Còn $phut phút ${giay.toString().padLeft(2, '0')} giây';
  }

  void _batDauDemNguoc() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_thoiGianConLaiGiay > 0) {
        _thoiGianConLaiGiay--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
  }

  void chonDapAn(int indexDapAn) {
    if (_dapAnNguoiDungChon[_cauHienTaiIndex] != null) return;
    _dapAnNguoiDungChon[_cauHienTaiIndex] = indexDapAn;
    notifyListeners();
  }

  bool suDungGoiY() {
    if (_daHienGoiYOCauHienTai || _soLanDungGoiY >= toiDaGoiY) {
      return false;
    }
    _soLanDungGoiY++;
    _daHienGoiYOCauHienTai = true;
    notifyListeners();
    return true;
  }

  bool chuyenCauTiepTheo() {
    if (_cauHienTaiIndex < tongSoCau - 1) {
      _cauHienTaiIndex++;
      _daHienGoiYOCauHienTai = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  KetQuaLamBai nopBai() {
    if (!_daNopBai) {
      _daNopBai = true;
      _timer?.cancel();
    }

    int soCauDung = 0;
    int tongDiem = 0;
    int comboHienTai = 0;
    int comboCaoNhat = 0;
    final List<ChiTietTraLoi> chiTiet = [];

    for (int i = 0; i < _danhSachCauHoi.length; i++) {
      final cauHoi = _danhSachCauHoi[i];
      final daChon = _dapAnNguoiDungChon[i];
      final item = ChiTietTraLoi(cauHoi: cauHoi, indexDaChon: daChon);
      chiTiet.add(item);

      if (item.laDung) {
        soCauDung++;
        tongDiem += cauHoi.diemThuong;
        comboHienTai++;
        if (comboHienTai > comboCaoNhat) {
          comboCaoNhat = comboHienTai;
        }
      } else {
        comboHienTai = 0;
      }
    }

    final int thoiGianDaLam = tongThoiGianGiay - _thoiGianConLaiGiay;

    // Cập nhật điểm tổng & thống kê chủ đề sang ViewModel dùng chung
    DiemDanhViewModel.instance.congDiem(tongDiem);
    ChuDeViewModel.instance.ghiNhanKetQua(maChuDe, tongDiem);

    return KetQuaLamBai(
      maChuDe: maChuDe,
      tieuDeChuDe: tieuDeHienThi,
      tongDiemDatDuoc: tongDiem,
      soCauDung: soCauDung,
      tongSoCau: tongSoCau,
      chuoiComboCaoNhat: comboCaoNhat,
      thoiGianLamGiay: thoiGianDaLam > 0 ? thoiGianDaLam : 1,
      danhSachChiTiet: chiTiet,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<CauHoi> _layDanhSachCauHoiTheoChuDe(String chuDe) {
    switch (chuDe) {
      case 'Âm nhạc':
        return const [
          CauHoi(
            maCauHoi: 1,
            maChuDe: 'Âm nhạc',
            noiDung:
                'Câu "Gần mực thì đen, gần đèn thì rạng" thuộc thể loại văn học dân gian nào?',
            goiY:
                'Đây là câu nói ngắn gọn đúc kết kinh nghiệm dân gian về môi trường sống.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Ca dao', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Tục ngữ', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Thành ngữ', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Vè', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 2,
            maChuDe: 'Âm nhạc',
            noiDung: 'Nhạc cụ dân tộc nào của Việt Nam chỉ có một dây đàn?',
            goiY: 'Tên nhạc cụ gắn liền với âm thanh "tiếng bầu".',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Đàn tranh', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Đàn nguyệt', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Đàn bầu', laDapAnDung: true),
              DapAn(kyHieu: 'D', noiDung: 'Đàn tỳ bà', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 3,
            maChuDe: 'Âm nhạc',
            noiDung:
                'Tác giả của ca khúc "Tiến Quân Ca" (Quốc ca Việt Nam) là ai?',
            goiY: 'Ông cũng là tác giả của Thiên Thai và Suối Mơ.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Văn Cao', laDapAnDung: true),
              DapAn(kyHieu: 'B', noiDung: 'Phạm Tuyên', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Trịnh Công Sơn', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Lưu Hữu Phước', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 4,
            maChuDe: 'Âm nhạc',
            noiDung:
                'Loại hình nghệ thuật truyền thống nào của Bắc Ninh được UNESCO công nhận là Di sản văn hóa phi vật thể?',
            goiY: 'Nổi tiếng với các liền anh, liền chị hát đối đáp.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Đờn ca tài tử', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Dân ca Quan họ', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Hát Xoan', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Nhã nhạc cung đình', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 5,
            maChuDe: 'Âm nhạc',
            noiDung: 'Trong khuông nhạc cơ bản có bao nhiêu dòng kẻ song song?',
            goiY: 'Số dòng kẻ bằng số ngón trên một bàn tay.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: '4 dòng', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: '5 dòng', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: '6 dòng', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: '7 dòng', laDapAnDung: false),
            ],
          ),
        ];

      case 'Thiên nhiên':
        return const [
          CauHoi(
            maCauHoi: 1,
            maChuDe: 'Thiên nhiên',
            noiDung: 'Đỉnh núi nào cao nhất Việt Nam và được mệnh danh là "Nóc nhà Đông Dương"?',
            goiY: 'Nằm trên dãy Hoàng Liên Sơn ở Lào Cai.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Fansipan', laDapAnDung: true),
              DapAn(kyHieu: 'B', noiDung: 'Pu Ta Leng', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Bà Đen', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Ngọc Linh', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 2,
            maChuDe: 'Thiên nhiên',
            noiDung: 'Khí nào chiếm tỷ lệ lớn nhất trong bầu khí quyển Trái Đất?',
            goiY: 'Chiếm khoảng 78% thể tích không khí.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Oxy', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Nitơ', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Cacbonic', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Hydro', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 3,
            maChuDe: 'Thiên nhiên',
            noiDung: 'Hang động tự nhiên lớn nhất thế giới nằm ở tỉnh nào của Việt Nam?',
            goiY: 'Hang Sơn Đoòng thuộc Vườn quốc gia Phong Nha - Kẻ Bàng.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Quảng Ninh', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Ninh Bình', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Quảng Bình', laDapAnDung: true),
              DapAn(kyHieu: 'D', noiDung: 'Thanh Hóa', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 4,
            maChuDe: 'Thiên nhiên',
            noiDung: 'Hiện tượng cầu vồng xuất hiện là do sự tán sắc ánh sáng mặt trời qua đâu?',
            goiY: 'Thường thấy sau cơn mưa khi trời hửng nắng.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Các hạt bụi khô', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Các giọt nước mưa trong không khí', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Tầng ozon', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Khói mây', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 5,
            maChuDe: 'Thiên nhiên',
            noiDung: 'Quá trình cây xanh hấp thụ khí CO2 và giải phóng khí O2 dưới ánh sáng gọi là gì?',
            goiY: 'Diễn ra chủ yếu ở lục lạp của lá cây.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Hô hấp', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Quang hợp', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Thoát hơi nước', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Trao đổi khoáng', laDapAnDung: false),
            ],
          ),
        ];

      case 'Ẩm thực':
        return const [
          CauHoi(
            maCauHoi: 1,
            maChuDe: 'Ẩm thực',
            noiDung: 'Món "Bánh xèo" truyền thống có màu vàng đặc trưng chủ yếu nhờ nguyên liệu nào?',
            goiY: 'Một loại gia vị dạng bột màu vàng tươi.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Bột nghệ', laDapAnDung: true),
              DapAn(kyHieu: 'B', noiDung: 'Hạt điều màu', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Bột ớt', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Trứng vịt muối', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 2,
            maChuDe: 'Ẩm thực',
            noiDung: 'Món "Bún bò" nổi tiếng nhất Việt Nam gắn liền với địa danh nào?',
            goiY: 'Cố đô của Việt Nam bên dòng sông Hương.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Hà Nội', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Huế', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Đà Nẵng', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Cần Thơ', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 3,
            maChuDe: 'Ẩm thực',
            noiDung: 'Đặc sản "Cốm làng Vòng" thường gắn liền với mùa nào ở Hà Nội?',
            goiY: 'Mùa hoa sữa nở và gió heo may.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Mùa xuân', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Mùa hạ', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Mùa thu', laDapAnDung: true),
              DapAn(kyHieu: 'D', noiDung: 'Mùa đông', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 4,
            maChuDe: 'Ẩm thực',
            noiDung: 'Nước mắm truyền thống Phú Quốc được ủ chượp chủ yếu từ loại cá nào?',
            goiY: 'Loài cá biển nhỏ giàu đạm sống thành đàn lớn.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Cá cơm', laDapAnDung: true),
              DapAn(kyHieu: 'B', noiDung: 'Cá thu', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Cá ngừ', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Cá lóc', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 5,
            maChuDe: 'Ẩm thực',
            noiDung: 'Món "Cao lầu" là đặc sản ẩm thực nổi tiếng của phố cổ nào?',
            goiY: 'Phố cổ thuộc tỉnh Quảng Nam.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Đồng Văn', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Hội An', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Phố Hiến', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Gia Định', laDapAnDung: false),
            ],
          ),
        ];

      default:
        return const [
          CauHoi(
            maCauHoi: 1,
            maChuDe: 'Động vật',
            noiDung: 'Loài động vật trên cạn nào có tốc độ chạy nhanh nhất thế giới?',
            goiY: 'Thuộc họ Mèo, có thể đạt tốc độ hơn 110 km/h.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Sư tử', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Báo săn (Cheetah)', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Linh dương', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Ngựa vằn', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 2,
            maChuDe: 'Động vật',
            noiDung: 'Loài động vật nào lớn nhất từng tồn tại trên Trái Đất?',
            goiY: 'Sống ở đại dương và thuộc lớp Thú.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Voi châu Phi', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Cá voi xanh', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Cá mập trắng', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Khủng long bạo chúa', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 3,
            maChuDe: 'Động vật',
            noiDung: 'Loài chim nào có khả năng bay lùi về phía sau?',
            goiY: 'Loài chim rất nhỏ thường hút mật hoa.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Chim ruồi', laDapAnDung: true),
              DapAn(kyHieu: 'B', noiDung: 'Chim én', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: 'Chim bói cá', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Chim sẻ', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 4,
            maChuDe: 'Động vật',
            noiDung: 'Bạch tuộc có bao nhiêu trái tim trong cơ thể?',
            goiY: 'Nhiều hơn 1 và ít hơn 5.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: '1 trái tim', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: '2 trái tim', laDapAnDung: false),
              DapAn(kyHieu: 'C', noiDung: '3 trái tim', laDapAnDung: true),
              DapAn(kyHieu: 'D', noiDung: '4 trái tim', laDapAnDung: false),
            ],
          ),
          CauHoi(
            maCauHoi: 5,
            maChuDe: 'Động vật',
            noiDung: 'Loài thú có túi đặc trưng của nước Úc chỉ ăn lá bạch đàn là con gì?',
            goiY: 'Còn gọi là gấu túi.',
            danhSachDapAn: [
              DapAn(kyHieu: 'A', noiDung: 'Kangaroo', laDapAnDung: false),
              DapAn(kyHieu: 'B', noiDung: 'Koala', laDapAnDung: true),
              DapAn(kyHieu: 'C', noiDung: 'Thú mỏ vịt', laDapAnDung: false),
              DapAn(kyHieu: 'D', noiDung: 'Gấu trúc', laDapAnDung: false),
            ],
          ),
        ];
    }
  }
}