import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ung_dung_do_vui/config/api_config.dart';
import 'package:ung_dung_do_vui/models/cau_hoi.dart';
import 'package:ung_dung_do_vui/models/dap_an.dart';
import 'package:ung_dung_do_vui/models/diem_so.dart';
import 'package:ung_dung_do_vui/models/lich_su.dart';

import 'diem_danh_viewmodel.dart';

typedef TapMaChuoi = Set<String>;

class LamBaiViewModel extends ChangeNotifier {
  static final Map<String, TapMaChuoi> _lichSuCauHoiDaLam = {};
  static final Map<String, TapMaChuoi> _cauHoiTranGanNhat = {};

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
  final Map<int, dynamic> _dapAnBiAn5050 = {};

  bool _daDung5050 = false;
  bool _dangTai = true;
  bool _dangNopBai = false;
  bool _daNopBai = false;

  String? _thongBaoLoi;

  int _thoiGianConLai = 0;
  DateTime? _thoiGianBatDau;

  Timer? _timer;
  VoidCallback? onHetGio;

  List<CauHoi> get danhSachCauHoi => _danhSachCauHoi;

  int get cauHienTaiIndex => _cauHienTaiIndex;

  int get tongSoCau => _danhSachCauHoi.length;

  int get thoiGianConLai => _thoiGianConLai;

  int get soCauChuaLamHienTai => _danhSachCauHoi.length - _dapAnDaChon.length;

  CauHoi? get cauHienTai =>
      _danhSachCauHoi.isEmpty ? null : _danhSachCauHoi[_cauHienTaiIndex];

  bool get dangTai => _dangTai;

  bool get dangNopBai => _dangNopBai;

  String? get thongBaoLoi => _thongBaoLoi;

  bool get daDung5050 => _daDung5050;

  int? get dapAnDaChonHienTai => _dapAnDaChon[_cauHienTaiIndex];

  bool get daTraLoiCauHienTai => _dapAnDaChon.containsKey(_cauHienTaiIndex);

  double get tienDoPhanTram =>
      tongSoCau == 0 ? 0 : (_cauHienTaiIndex + 1) / tongSoCau;

  String get chuoiThoiGianConLai {
    final phut = (_thoiGianConLai ~/ 60).toString().padLeft(2, '0');
    final giay = (_thoiGianConLai % 60).toString().padLeft(2, '0');

    return '$phut:$giay';
  }

  Uri _taoApiUri(List<String> duongDan, [Map<String, String>? queryParams]) {
    final baseUri = Uri.parse(ApiConfig.baseUrl);

    final baseSegments = baseUri.pathSegments
        .where((s) => s.isNotEmpty)
        .toList();

    return baseUri.replace(
      pathSegments: [...baseSegments, ...duongDan],
      queryParameters: queryParams == null || queryParams.isEmpty
          ? null
          : queryParams,
    );
  }

  Future<void> taiDanhSachCauHoi() async {
    _dangTai = true;
    _thongBaoLoi = null;
    _cauHienTaiIndex = 0;

    _dapAnDaChon.clear();
    _dapAnBiAn5050.clear();

    _daDung5050 = false;
    _daNopBai = false;

    notifyListeners();

    try {
      final TapMaChuoi daLam = _lichSuCauHoiDaLam[maChuDe] ?? <String>{};

      final TapMaChuoi ganNhat = _cauHoiTranGanNhat[maChuDe] ?? <String>{};

      final Map<String, String> queryParams = {};

      if (daLam.isNotEmpty) {
        queryParams['excludeIds'] = daLam.join(',');
      }

      if (ganNhat.isNotEmpty) {
        queryParams['recentIds'] = ganNhat.join(',');
      }

      final uri = _taoApiUri(['cau-hoi', 'chu-de', maChuDe], queryParams);

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'Không tải được danh sách câu hỏi: ${response.statusCode}',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;

      final bool resetHistory = body['resetHistory'] == true;

      final List<dynamic> rawList = (body['data'] as List<dynamic>?) ?? [];

      final random = Random();

      const kyHieuList = ['A', 'B', 'C', 'D'];

      final Map<String, CauHoi> daLocTrung = {};

      for (final item in rawList) {
        final ch = CauHoi.fromJson(item as Map<String, dynamic>);

        if (daLocTrung.containsKey(ch.id) || ch.danhSachDapAn.isEmpty) {
          continue;
        }

        final dapAnTron = List<DapAn>.from(ch.danhSachDapAn)..shuffle(random);

        final dapAnCoKyHieu = List<DapAn>.generate(dapAnTron.length, (i) {
          final kh = i < kyHieuList.length ? kyHieuList[i] : (i + 1).toString();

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

      final danhSachTron = daLocTrung.values.toList()..shuffle(random);

      _danhSachCauHoi = danhSachTron.take(20).toList();

      if (_danhSachCauHoi.isNotEmpty) {
        final TapMaChuoi idTranNay = _danhSachCauHoi.map((ch) => ch.id).toSet();

        if (resetHistory) {
          _lichSuCauHoiDaLam[maChuDe] = Set<String>.from(idTranNay);
        } else {
          final TapMaChuoi tapHienCo =
              _lichSuCauHoiDaLam[maChuDe] ?? <String>{};

          tapHienCo.addAll(idTranNay);

          _lichSuCauHoiDaLam[maChuDe] = tapHienCo;
        }

        _cauHoiTranGanNhat[maChuDe] = idTranNay;

        _batDauDemNguoc();
      }
    } catch (e) {
      _thongBaoLoi = 'Lỗi tải dữ liệu câu hỏi: $e';
    } finally {
      _dangTai = false;
      notifyListeners();
    }
  }

  void _batDauDemNguoc() {
    _timer?.cancel();

    _thoiGianBatDau = DateTime.now();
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

  bool laDapAnBiAn5050(int dapAnIndex) {
    final Set<int>? tapAn = _dapAnBiAn5050[_cauHienTaiIndex] as Set<int>?;

    return tapAn?.contains(dapAnIndex) ?? false;
  }

  bool suDung5050() {
    if (_daDung5050 || cauHienTai == null || daTraLoiCauHienTai) {
      return false;
    }

    final danhSachDapAn = cauHienTai!.danhSachDapAn;

    final List<int> chiSoCauSai = [];

    for (int i = 0; i < danhSachDapAn.length; i++) {
      if (!danhSachDapAn[i].laDapAnDung) {
        chiSoCauSai.add(i);
      }
    }

    chiSoCauSai.shuffle(Random());

    _dapAnBiAn5050[_cauHienTaiIndex] = chiSoCauSai.take(2).toSet();

    _daDung5050 = true;

    notifyListeners();

    return true;
  }

  void chonDapAn(int dapAnIndex) {
    if (daTraLoiCauHienTai || laDapAnBiAn5050(dapAnIndex)) {
      return;
    }

    _dapAnDaChon[_cauHienTaiIndex] = dapAnIndex;

    notifyListeners();
  }

  bool chuyenCauTiepTheo() {
    if (_cauHienTaiIndex + 1 < _danhSachCauHoi.length) {
      _cauHienTaiIndex++;

      notifyListeners();

      return true;
    }

    notifyListeners();

    return false;
  }

  // ==================== LƯU KẾT QUẢ LÊN SERVER ====================

  Future<dynamic> _luuKetQuaDongBoLenServer({
    required int diemThayDoi,
    required int soCauDung,
    required int soCauSai,
    required int soCauChuaLam,
    required DateTime thoiGianBatDau,
    required DateTime thoiGianKetThuc,
    required List<dynamic> chiTietPayload,
  }) async {
    try {
      final int? maChuDeInt = int.tryParse(maChuDe);

      if (maChuDeInt == null || maChuDeInt <= 0) {
        throw Exception('Mã chủ đề không hợp lệ: $maChuDe');
      }

      final token = DiemDanhViewModel.instance.token;

      if (token == null || token.isEmpty) {
        throw Exception('Không tìm thấy token đăng nhập.');
      }

      final int? maNguoiDung = int.tryParse(
        '${DiemDanhViewModel.instance.nguoiDung.maNguoiDung}',
      );

      final uri = _taoApiUri(['bai-lam', 'nop-bai']);

      final Map<String, dynamic> body = {
        if (maNguoiDung != null && maNguoiDung > 0) 'maNguoiDung': maNguoiDung,
        'maChuDe': maChuDeInt,
        'diemThayDoi': diemThayDoi,
        'soCauDung': soCauDung,
        'soCauSai': soCauSai,
        'soCauChuaLam': soCauChuaLam,
        'thoiGianBatDau': thoiGianBatDau.toIso8601String(),
        'thoiGianKetThuc': thoiGianKetThuc.toIso8601String(),
        'chiTiet': chiTietPayload,
      };

      debugPrint('===== GỬI BÀI LÀM LÊN SERVER =====');
      debugPrint('URL: $uri');
      debugPrint('Dữ liệu: ${jsonEncode(body)}');

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      debugPrint('HTTP STATUS: ${response.statusCode}');
      debugPrint('SERVER RESPONSE: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          return decoded['data'];
        }

        throw Exception('Dữ liệu trả về từ server không hợp lệ.');
      }

      throw Exception(
        'Server không lưu được bài làm '
        '(${response.statusCode}): ${response.body}',
      );
    } catch (e) {
      debugPrint('===== LỖI LƯU BÀI LÀM =====');
      debugPrint(e.toString());

      return null;
    }
  }

  // ==================== NỘP BÀI ====================

  Future<KetQuaLamBai> nopBai() async {
    if (_daNopBai || _dangNopBai) {
      throw Exception('Bài thi đang được nộp hoặc đã nộp.');
    }

    _daNopBai = true;
    _dangNopBai = true;

    _timer?.cancel();

    notifyListeners();

    final thoiGianKetThuc = DateTime.now();

    final thoiGianBatDau = _thoiGianBatDau ?? thoiGianKetThuc;

    int soCauDung = 0;
    int soCauChuaLam = 0;

    int comboHienTai = 0;
    int comboCaoNhat = 0;

    final List<ChiTietTraLoi> chiTiet = [];
    final List<dynamic> chiTietPayload = [];

    for (int i = 0; i < _danhSachCauHoi.length; i++) {
      final ch = _danhSachCauHoi[i];

      final indexChon = _dapAnDaChon[i];

      final dapAnChon = indexChon != null ? ch.danhSachDapAn[indexChon] : null;

      final bool laDung = dapAnChon?.laDapAnDung ?? false;

      if (dapAnChon != null) {
        if (laDung) {
          soCauDung++;

          comboHienTai++;

          if (comboHienTai > comboCaoNhat) {
            comboCaoNhat = comboHienTai;
          }
        } else {
          comboHienTai = 0;
        }
      } else {
        soCauChuaLam++;

        comboHienTai = 0;
      }

      chiTiet.add(ChiTietTraLoi(cauHoi: ch, maDapAnDaChon: dapAnChon?.maDapAn));

      chiTietPayload.add({
        'maCauHoi': int.tryParse(ch.id),
        'thuTuCau': i + 1,
        'maDapAnDaChon': dapAnChon != null
            ? int.tryParse(dapAnChon.maDapAn)
            : null,
        'trangThaiDungSai': laDung,
      });
    }

    // Không tính câu bỏ trống thành câu sai.
    final int soCauSai = _danhSachCauHoi.length - soCauDung - soCauChuaLam;

    final bool biXuThua = soCauChuaLam > 0;

    int diemChuDeThayDoi = 0;
    int diemCapBacMacDinh = 0;

    if (biXuThua) {
      diemCapBacMacDinh = -5;
      diemChuDeThayDoi = -soCauChuaLam;
    } else {
      final int hieuSo = soCauDung - soCauSai;

      if (hieuSo > 0) {
        diemCapBacMacDinh = 5;
        diemChuDeThayDoi = soCauDung;
      } else if (hieuSo < 0) {
        diemCapBacMacDinh = -5;
        diemChuDeThayDoi = -soCauSai;
      }
    }

    final dynamic rawData = await _luuKetQuaDongBoLenServer(
      diemThayDoi: diemChuDeThayDoi,
      soCauDung: soCauDung,
      soCauSai: soCauSai,
      soCauChuaLam: soCauChuaLam,
      thoiGianBatDau: thoiGianBatDau,
      thoiGianKetThuc: thoiGianKetThuc,
      chiTietPayload: chiTietPayload,
    );

    final Map<String, dynamic>? dataServer = rawData is Map<String, dynamic>
        ? rawData
        : null;

    final int? maBaiLam = (dataServer?['maBaiLam'] as num?)?.toInt();

    final int diemCapBacMoi =
        (dataServer?['diemCapBacMoi'] as num?)?.toInt() ?? 0;

    final int diemCapBacThayDoi =
        (dataServer?['diemCapBacThayDoi'] as num?)?.toInt() ??
        diemCapBacMacDinh;

    final int diemChuDeMoi =
        (dataServer?['diemChuDeMoi'] as num?)?.toInt() ??
        (diemChuDeThayDoi > 0 ? diemChuDeThayDoi : 0);

    final int diemChuDeTuServer =
        (dataServer?['diemChuDeThayDoi'] as num?)?.toInt() ?? diemChuDeThayDoi;

    final String tenCapBac = dataServer?['tenCapBacNguoiDung'] as String? ?? '';

    _dangNopBai = false;

    notifyListeners();

    final int thoiGianDaLam = (tongThoiGianGiay - _thoiGianConLai).clamp(
      1,
      tongThoiGianGiay,
    );

    return KetQuaLamBai(
      maBaiLam: maBaiLam,
      maChuDe: maChuDe,
      tieuDeChuDe: tieuDeHienThi,
      tongDiemDatDuoc: diemChuDeTuServer,
      diemChuDeMoi: diemChuDeMoi,
      diemCapBacChuDe: diemCapBacMoi,
      diemCapBacThayDoi: diemCapBacThayDoi,
      tenCapBacChuDe: tenCapBac,
      soCauDung: soCauDung,
      soCauChuaLam: soCauChuaLam,
      tongSoCau: _danhSachCauHoi.length,
      chuoiComboCaoNhat: comboCaoNhat,
      thoiGianLamGiay: thoiGianDaLam,
      chiTiet: chiTiet,
    );
  }

  // ==================== XEM LẠI BÀI LÀM ====================

  static Future<KetQuaVongThi> layChiTietXemLaiTheoMaBaiLam(
    int maBaiLam,
  ) async {
    final baseUri = Uri.parse(ApiConfig.baseUrl);

    final baseSegments = baseUri.pathSegments
        .where((s) => s.isNotEmpty)
        .toList();

    final uri = baseUri.replace(
      pathSegments: [
        ...baseSegments,
        'bai-lam',
        'xem-lai',
        maBaiLam.toString(),
      ],
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 && body['data'] is Map<String, dynamic>) {
      final chiTiet = ChiTietKetQuaXemLai.fromJson(
        body['data'] as Map<String, dynamic>,
      );

      return chiTiet.toKetQuaVongThi();
    }

    throw Exception(body['message'] ?? 'Không tải được chi tiết bài làm.');
  }

  // ==================== LẤY GHI CHÚ BÀI LÀM ====================

  static Future<String?> layGhiChuTheoMaBaiLam(int maBaiLam) async {
    final baseUri = Uri.parse(ApiConfig.baseUrl);

    final baseSegments = baseUri.pathSegments
        .where((s) => s.isNotEmpty)
        .toList();

    final uri = baseUri.replace(
      pathSegments: [
        ...baseSegments,
        'bai-lam',
        'ghi-chu',
        maBaiLam.toString(),
      ],
    );

    final token = DiemDanhViewModel.instance.token;

    final response = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      final data = body['data'];

      if (data == null) return null;

      if (data is Map<String, dynamic>) {
        return (data['noiDungGhiChu'] ?? data['NoiDungGhiChu']) as String?;
      }

      return null;
    }

    throw Exception(body['message'] ?? 'Không tải được ghi chú.');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
