import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ung_dung_do_vui/config/api_config.dart';
import 'package:ung_dung_do_vui/models/cau_hoi.dart';
import 'package:ung_dung_do_vui/models/dap_an.dart';
import 'package:ung_dung_do_vui/models/lich_su.dart';

class LamBaiViewModel extends ChangeNotifier {
  final String maChuDe;
  final String tieuDeHienThi;
  final int tongThoiGianGiay;

  LamBaiViewModel({
    required this.maChuDe,
    required this.tieuDeHienThi,
    this.tongThoiGianGiay = 600,
  }) {
    taiDanhSachCauHoi();
  }

  List<CauHoi> _danhSachCauHoi = [];
  int _cauHienTaiIndex = 0;
  final Map<int, int> _dapAnDaChon = {};
  final Map<int, Set<int>> _dapAnBiAn5050 = {};
  bool _daDung5050 = false;
  bool _dangTai = true;
  String? _thongBaoLoi;
  int _thoiGianConLai = 0;
  bool _choXacNhanNop = false;
  bool _daNopBai = false;
  Timer? _timer;
  VoidCallback? onHetGio;

  List<CauHoi> get danhSachCauHoi => _danhSachCauHoi;
  int get cauHienTaiIndex => _cauHienTaiIndex;
  int get tongSoCau => _danhSachCauHoi.length;
  CauHoi? get cauHienTai =>
      _danhSachCauHoi.isEmpty ? null : _danhSachCauHoi[_cauHienTaiIndex];

  bool get dangTai => _dangTai;
  String? get thongBaoLoi => _thongBaoLoi;
  bool get daDung5050 => _daDung5050;
  bool get choXacNhanNop => _choXacNhanNop;
  int? get dapAnDaChonHienTai => _dapAnDaChon[_cauHienTaiIndex];
  bool get daTraLoiCauHienTai => _dapAnDaChon.containsKey(_cauHienTaiIndex);

  double get tienDoPhanTram =>
      tongSoCau == 0 ? 0 : (_cauHienTaiIndex + 1) / tongSoCau;

  String get chuoiThoiGianConLai {
    final phut = (_thoiGianConLai ~/ 60).toString().padLeft(2, '0');
    final giay = (_thoiGianConLai % 60).toString().padLeft(2, '0');
    return '$phut:$giay';
  }

  bool laDapAnBiAn5050(int dapAnIndex) {
    return _dapAnBiAn5050[_cauHienTaiIndex]?.contains(dapAnIndex) ?? false;
  }

  Future<void> taiDanhSachCauHoi() async {
    _dangTai = true;
    _thongBaoLoi = null;
    _cauHienTaiIndex = 0;
    _dapAnDaChon.clear();
    _dapAnBiAn5050.clear();
    _daDung5050 = false;
    _choXacNhanNop = false;
    _daNopBai = false;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/cau-hoi/chu-de/$maChuDe'),
      );

      if (response.statusCode != 200) {
        throw Exception('Không tải được danh sách câu hỏi');
      }

      final body = jsonDecode(response.body);
      final List<dynamic> rawList = body['data'] ?? [];
      final random = Random();
      const kyHieuList = ['A', 'B', 'C', 'D'];
      final daLocTrung = <String, CauHoi>{};

      for (final item in rawList) {
        final ch = CauHoi.fromJson(item as Map<String, dynamic>);
        if (!daLocTrung.containsKey(ch.id) && ch.danhSachDapAn.isNotEmpty) {
          final dapAnTron = List<DapAn>.from(ch.danhSachDapAn)..shuffle(random);
          final dapAnCoKyHieu = List<DapAn>.generate(dapAnTron.length, (i) {
            final kh = i < kyHieuList.length ? kyHieuList[i] : '${i + 1}';
            return dapAnTron[i].copyWith(kyHieu: kh);
          });

          daLocTrung[ch.id] = CauHoi(
            id: ch.id,
            chuDeId: ch.chuDeId,
            tenChuDe: ch.tenChuDe,
            noiDung: ch.noiDung,
            diemThuong: ch.diemThuong,
            danhSachDapAn: dapAnCoKyHieu,
            maDapAnDung: ch.maDapAnDung,
          );
        }
      }

      final danhSachTron = daLocTrung.values.toList()..shuffle(random);
      _danhSachCauHoi = danhSachTron.take(20).toList();

      if (_danhSachCauHoi.isNotEmpty) {
        _batDauDemNguoc();
      }
    } catch (e) {
      _thongBaoLoi = 'Lỗi kết nối dữ liệu câu hỏi: $e';
    } finally {
      _dangTai = false;
      notifyListeners();
    }
  }

  void _batDauDemNguoc() {
    _timer?.cancel();
    _thoiGianConLai = tongThoiGianGiay;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_thoiGianConLai > 0) {
        _thoiGianConLai--;
        notifyListeners();
      } else {
        timer.cancel();
        if (!_daNopBai) {
          onHetGio?.call();
        }
      }
    });
  }

  bool suDung5050() {
    if (_daDung5050 || cauHienTai == null || daTraLoiCauHienTai) {
      return false;
    }

    final danhSachDapAn = cauHienTai!.danhSachDapAn;
    final chiSoCauSai = <int>[];

    for (int i = 0; i < danhSachDapAn.length; i++) {
      if (!danhSachDapAn[i].laDapAnDung) {
        chiSoCauSai.add(i);
      }
    }

    chiSoCauSai.shuffle(Random());
    _dapAnBiAn5050[_cauHienTaiIndex] = chiSoCauSai.take(2).toSet();
    _daDung5050 = true;
    _choXacNhanNop = false;
    notifyListeners();
    return true;
  }

  void chonDapAn(int dapAnIndex) {
    if (daTraLoiCauHienTai || laDapAnBiAn5050(dapAnIndex)) return;
    _dapAnDaChon[_cauHienTaiIndex] = dapAnIndex;
    _choXacNhanNop = false;
    notifyListeners();
  }

  bool chuyenCauTiepTheo() {
    _choXacNhanNop = false;
    if (_cauHienTaiIndex + 1 < _danhSachCauHoi.length) {
      _cauHienTaiIndex++;
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  String? kiemTraXacNhanNopBai() {
    if (_thoiGianConLai > 0 && !_choXacNhanNop) {
      _choXacNhanNop = true;
      notifyListeners();
      return 'Bạn còn $chuoiThoiGianConLai thời gian, ấn nộp bài lần nữa để nộp.';
    }
    return null;
  }

  KetQuaLamBai nopBai() {
    _daNopBai = true;
    _timer?.cancel();

    int soCauDung = 0;
    int tongDiem = 0;
    int comboHienTai = 0;
    int comboCaoNhat = 0;
    final chiTiet = <ChiTietTraLoi>[];

    for (int i = 0; i < _danhSachCauHoi.length; i++) {
      final ch = _danhSachCauHoi[i];
      final indexChon = _dapAnDaChon[i];
      final dapAnChon =
          indexChon != null ? ch.danhSachDapAn[indexChon] : null;
      final dung = dapAnChon != null && dapAnChon.laDapAnDung;

      if (dung) {
        soCauDung++;
        tongDiem += ch.diemThuong;
        comboHienTai++;
        if (comboHienTai > comboCaoNhat) {
          comboCaoNhat = comboHienTai;
        }
      } else {
        comboHienTai = 0;
      }

      chiTiet.add(
        ChiTietTraLoi(
          cauHoi: ch,
          maDapAnDaChon: dapAnChon?.maDapAn,
        ),
      );
    }

    final thoiGianDaLam =
        (tongThoiGianGiay - _thoiGianConLai).clamp(1, tongThoiGianGiay);

    return KetQuaLamBai(
      maChuDe: maChuDe,
      tieuDeChuDe: tieuDeHienThi,
      tongDiemDatDuoc: tongDiem,
      soCauDung: soCauDung,
      tongSoCau: _danhSachCauHoi.length,
      chuoiComboCaoNhat: comboCaoNhat,
      thoiGianLamGiay: thoiGianDaLam,
      chiTiet: chiTiet,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}