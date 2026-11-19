import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/cau_hoi.dart';
import '../../models/dap_an.dart';
import '../../models/diem_so.dart';
import '../../models/lich_su.dart';

class LamBaiViewModel extends ChangeNotifier {
  static final LamBaiViewModel instance = LamBaiViewModel._internal();
  LamBaiViewModel._internal();

  List<CauHoi> _danhSachCauHoi = [];
  int _chiSoCauHienTai = 0;
  final Map<int, String> _dapAnDaChon = {};
  int _soLanDungGoiY = 0;
  final int toiDaGoiY = 2;

  Timer? _timer;
  int _giayConLai = 21 * 60 + 30;
  int _tongThoiGianBanDau = 21 * 60 + 30;
  String _tenBoDe = 'ĐẤU TRƯỜNG TRÍ TUỆ';

  List<CauHoi> get danhSachCauHoi => _danhSachCauHoi;
  int get chiSoCauHienTai => _chiSoCauHienTai;
  CauHoi get cauHienTai => _danhSachCauHoi[_chiSoCauHienTai];
  String? get maDapAnDaChonHienTai => _dapAnDaChon[_chiSoCauHienTai];
  bool get daTraLoiCauHienTai => _dapAnDaChon.containsKey(_chiSoCauHienTai);
  int get soLanDungGoiY => _soLanDungGoiY;
  int get giayConLai => _giayConLai;
  String get tenBoDe => _tenBoDe;

  String get thoiGianHienThi {
    final phut = _giayConLai ~/ 60;
    final giay = _giayConLai % 60;
    return 'Còn $phut phút ${giay.toString().padLeft(2, '0')} giây';
  }

  void batDauBaiThi({String? chuDeId, String? tenChuDe}) {
    _timer?.cancel();
    _chiSoCauHienTai = 0;
    _dapAnDaChon.clear();
    _soLanDungGoiY = 0;
    _tongThoiGianBanDau = 21 * 60 + 30;
    _giayConLai = _tongThoiGianBanDau;
    _tenBoDe = (tenChuDe ?? 'ĐẤU TRƯỜNG TRÍ TUỆ').toUpperCase();

    final tatCa = _duLieuCauHoiMau();
    if (chuDeId == null) {
      _danhSachCauHoi = tatCa;
    } else {
      final locTheoChuDe = tatCa.where((c) => c.chuDeId == chuDeId).toList();
      _danhSachCauHoi = locTheoChuDe.isNotEmpty ? locTheoChuDe : tatCa;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_giayConLai > 0) {
        _giayConLai--;
        notifyListeners();
      } else {
        timer.cancel();
      }
    });
    notifyListeners();
  }

  void chonDapAn(String maDapAn) {
    if (daTraLoiCauHienTai) return;
    _dapAnDaChon[_chiSoCauHienTai] = maDapAn;
    notifyListeners();
  }

  String? suDungGoiY() {
    if (_soLanDungGoiY >= toiDaGoiY) return null;
    _soLanDungGoiY++;
    notifyListeners();
    return cauHienTai.goiY;
  }

  bool sangCauTiepTheo() {
    if (_chiSoCauHienTai < _danhSachCauHoi.length - 1) {
      _chiSoCauHienTai++;
      notifyListeners();
      return true;
    }
    return false;
  }

  KetQuaVongThi nopBai() {
    _timer?.cancel();
    int soCauDung = 0;
    int tongDiem = 0;
    int comboHienTai = 0;
    int comboMax = 0;
    final List<ChiTietTraLoi> chiTiet = [];

    for (int i = 0; i < _danhSachCauHoi.length; i++) {
      final cau = _danhSachCauHoi[i];
      final chon = _dapAnDaChon[i];
      final dung = chon == cau.maDapAnDung;

      if (dung) {
        soCauDung++;
        tongDiem += cau.diemThuong;
        comboHienTai++;
        if (comboHienTai > comboMax) comboMax = comboHienTai;
      } else {
        comboHienTai = 0;
      }

      chiTiet.add(ChiTietTraLoi(cauHoi: cau, maDapAnDaChon: chon));
    }

    final thoiGianLam =
        Duration(seconds: (_tongThoiGianBanDau - _giayConLai).clamp(1, 3600));

    return KetQuaVongThi(
      tenBoDe: _tenBoDe,
      tongDiem: tongDiem,
      soCauDung: soCauDung,
      tongSoCau: _danhSachCauHoi.length,
      chuoiComboCaoNhat: comboMax,
      thoiGianHoanThanh: thoiGianLam,
      chiTiet: chiTiet,
    );
  }

  List<CauHoi> _duLieuCauHoiMau() {
    return const [
      CauHoi(
        id: 'Q1',
        chuDeId: 'van_hoa_dan_gian',
        tenChuDe: 'Văn hóa dân gian',
        noiDung:
            'Câu "Gần mực thì đen, gần đèn thì rạng" thuộc thể loại văn học dân gian nào?',
        diemThuong: 100,
        danhSachDapAn: [
          DapAn(maDapAn: 'A', noiDung: 'Ca dao'),
          DapAn(maDapAn: 'B', noiDung: 'Tục ngữ'),
          DapAn(maDapAn: 'C', noiDung: 'Thành ngữ'),
          DapAn(maDapAn: 'D', noiDung: 'Vè'),
        ],
        maDapAnDung: 'B',
        goiY: 'Đây là câu đúc kết kinh nghiệm sống ngắn gọn của ông cha.',
      ),
      CauHoi(
        id: 'Q2',
        chuDeId: 'am_nhac',
        tenChuDe: 'Âm nhạc',
        noiDung: 'Nhạc cụ nào sau đây thuộc bộ gõ truyền thống của Việt Nam?',
        diemThuong: 100,
        danhSachDapAn: [
          DapAn(maDapAn: 'A', noiDung: 'Đàn bầu'),
          DapAn(maDapAn: 'B', noiDung: 'Trống đồng'),
          DapAn(maDapAn: 'C', noiDung: 'Sáo trúc'),
          DapAn(maDapAn: 'D', noiDung: 'Đàn tranh'),
        ],
        maDapAnDung: 'B',
        goiY: 'Nhạc cụ tiêu biểu của văn hóa Đông Sơn.',
      ),
      CauHoi(
        id: 'Q3',
        chuDeId: 'thien_nhien',
        tenChuDe: 'Thiên nhiên',
        noiDung: 'Vườn quốc gia Phong Nha - Kẻ Bàng thuộc tỉnh nào của Việt Nam?',
        diemThuong: 100,
        danhSachDapAn: [
          DapAn(maDapAn: 'A', noiDung: 'Quảng Bình'),
          DapAn(maDapAn: 'B', noiDung: 'Quảng Trị'),
          DapAn(maDapAn: 'C', noiDung: 'Ninh Bình'),
          DapAn(maDapAn: 'D', noiDung: 'Nghệ An'),
        ],
        maDapAnDung: 'A',
        goiY: 'Nơi có hang Sơn Đoòng lớn nhất thế giới.',
      ),
      CauHoi(
        id: 'Q4',
        chuDeId: 'am_thuc',
        tenChuDe: 'Ẩm thực',
        noiDung: 'Món "Bún bò Huế" có nguồn gốc từ vùng miền nào?',
        diemThuong: 100,
        danhSachDapAn: [
          DapAn(maDapAn: 'A', noiDung: 'Miền Bắc'),
          DapAn(maDapAn: 'B', noiDung: 'Miền Trung'),
          DapAn(maDapAn: 'C', noiDung: 'Miền Nam'),
          DapAn(maDapAn: 'D', noiDung: 'Tây Nguyên'),
        ],
        maDapAnDung: 'B',
        goiY: 'Cố đô của Việt Nam nằm ở miền Trung.',
      ),
      CauHoi(
        id: 'Q5',
        chuDeId: 'dong_vat',
        tenChuDe: 'Động vật',
        noiDung: 'Loài động vật có vú nào biết bay duy nhất trên thế giới?',
        diemThuong: 100,
        danhSachDapAn: [
          DapAn(maDapAn: 'A', noiDung: 'Sóc bay'),
          DapAn(maDapAn: 'B', noiDung: 'Chim cánh cụt'),
          DapAn(maDapAn: 'C', noiDung: 'Dơi'),
          DapAn(maDapAn: 'D', noiDung: 'Đà điểu'),
        ],
        maDapAnDung: 'C',
        goiY: 'Loài vật hoạt động về đêm và định vị bằng sóng âm.',
      ),
    ];
  }
}