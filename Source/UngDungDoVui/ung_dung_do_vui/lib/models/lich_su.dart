
import 'cau_hoi.dart';
import 'dap_an.dart';
import 'diem_so.dart';

// ==================== CHI TIẾT TRẢ LỜI ====================

class ChiTietTraLoi {
  final CauHoi cauHoi;
  final String? maDapAnDaChon;

  ChiTietTraLoi({
    required this.cauHoi,
    this.maDapAnDaChon,
  });

  bool get laDapAnDung =>
      maDapAnDaChon == cauHoi.maDapAnDung;
}

// ==================== KẾT QUẢ LÀM BÀI ====================

class KetQuaLamBai {
  final int? maBaiLam;
  final String maChuDe;
  final String tieuDeChuDe;
  final int tongDiemDatDuoc;
  final int diemChuDeMoi;
  final int diemCapBacChuDe;
  final int diemCapBacThayDoi;
  final String tenCapBacChuDe;
  final int soCauDung;
  final int soCauChuaLam;
  final int tongSoCau;
  final int chuoiComboCaoNhat;
  final int thoiGianLamGiay;
  final List<ChiTietTraLoi> chiTiet;

  KetQuaLamBai({
    this.maBaiLam,
    required this.maChuDe,
    required this.tieuDeChuDe,
    required this.tongDiemDatDuoc,
    this.diemChuDeMoi = 0,
    this.diemCapBacChuDe = 0,
    this.diemCapBacThayDoi = 0,
    this.tenCapBacChuDe = '',
    required this.soCauDung,
    this.soCauChuaLam = 0,
    required this.tongSoCau,
    required this.chuoiComboCaoNhat,
    required this.thoiGianLamGiay,
    required this.chiTiet,
  });

  bool get biXuThua => soCauChuaLam > 0;

  int get soCauSai => tongSoCau - soCauDung;

  int get doChuanXacPhanTram =>
      tongSoCau == 0
          ? 0
          : ((soCauDung / tongSoCau) * 100).round();

  double get tocDoTrungBinhGiay =>
      tongSoCau == 0
          ? 0
          : thoiGianLamGiay / tongSoCau;

  String get danhGiaXepLoai {
    if (biXuThua) return 'Bị Xử Thua!';
    if (doChuanXacPhanTram >= 80) return 'Xuất Sắc!';
    if (doChuanXacPhanTram >= 50) return 'Khá Tốt!';
    return 'Cố Gắng Lên!';
  }
}

// ==================== PHONG ĐỘ ====================

class PhongDoModel {
  final int soLuotThi;
  final int tyLeThang;
  final String tongDiem;
  final String hang;
  final int diemHang;

  PhongDoModel({
    required this.soLuotThi,
    required this.tyLeThang,
    required this.tongDiem,
    required this.hang,
    required this.diemHang,
  });
}

// ==================== TRẬN ĐẤU ====================

class TranDauModel {
  // Thông tin trận đấu của phiên bản cũ
  final int maBaiLam;
  final int maChuDe;
  final DateTime? thoiGianBatDau;
  final DateTime? thoiGianKetThuc;
  final int soCauSai;
  final int tongDiem;

  // Thông tin trận đấu của phiên bản mới
  final String tenThoiGian;
  final int diemElo;
  final String diem;
  final bool chienThang;
  final bool luyenTheoChuDe;
  final String loaiChuDe;

  // Tổng điểm tích lũy của chủ đề lấy từ SQL
  final int tongDiemChuDe;

  // Thông tin dùng chung
  final String tenChuDe;
  final int soCauDung;
  final int tongSoCau;

  TranDauModel({
    this.maBaiLam = 0,
    this.maChuDe = 0,
    required this.tenChuDe,
    this.thoiGianBatDau,
    this.thoiGianKetThuc,
    required this.soCauDung,
    this.soCauSai = 0,
    required this.tongSoCau,
    this.tongDiem = 0,
    this.tongDiemChuDe = 0,
    String? thoiGian,
    String? tenThoiGian,
    this.diemElo = 0,
    this.diem = '',
    this.chienThang = false,
    this.luyenTheoChuDe = false,
    this.loaiChuDe = '',
  }) : tenThoiGian = tenThoiGian ?? thoiGian ?? '';

  String get thoiGian => tenThoiGian;

  factory TranDauModel.fromJson(Map<String, dynamic> json) {
    dynamic layGiaTri(String key1, [String? key2]) {
      return json[key1] ?? (key2 != null ? json[key2] : null);
    }

    int laySo(String key1, [String? key2]) {
      final value = layGiaTri(key1, key2);
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    bool layBool(String key1, [String? key2]) {
      final value = layGiaTri(key1, key2);
      return value == true || value == 1 || value == '1';
    }

    return TranDauModel(
      maBaiLam: laySo('MaBaiLam', 'maBaiLam'),
      maChuDe: laySo('MaChuDe', 'maChuDe'),
      tenChuDe: layGiaTri('TenChuDe', 'tenChuDe')?.toString()
              ?? 'Chủ đề không xác định',
      thoiGianBatDau: layGiaTri(
                'ThoiGianBatDau',
                'thoiGianBatDau',
              ) != null
          ? DateTime.tryParse(
              layGiaTri(
                'ThoiGianBatDau',
                'thoiGianBatDau',
              ).toString(),
            )
          : null,
      thoiGianKetThuc: layGiaTri(
                'ThoiGianKetThuc',
                'thoiGianKetThuc',
              ) != null
          ? DateTime.tryParse(
              layGiaTri(
                'ThoiGianKetThuc',
                'thoiGianKetThuc',
              ).toString(),
            )
          : null,
      soCauDung: laySo('SoCauDung', 'soCauDung'),
      soCauSai: laySo('SoCauSai', 'soCauSai'),
      tongSoCau: laySo('TongSoCau', 'tongSoCau'),
      tongDiem: laySo('DiemElo', 'diemElo'),
      tongDiemChuDe: laySo('TongDiemChuDe', 'tongDiemChuDe'),
      thoiGian: layGiaTri('ThoiGian', 'thoiGian')?.toString() ?? '',
      tenThoiGian:
          layGiaTri('TenThoiGian', 'tenThoiGian')?.toString(),
      diemElo: laySo('DiemElo', 'diemElo'),
      diem: layGiaTri('Diem', 'diem')?.toString() ?? '',
      chienThang: layBool('ChienThang', 'chienThang'),
      luyenTheoChuDe: layBool('LuyenTheoChuDe', 'luyenTheoChuDe'),
      loaiChuDe: layGiaTri('LoaiChuDe', 'loaiChuDe')?.toString() ?? '',
    );
  }
}

// ==================== ĐÁP ÁN XEM LẠI ====================

class DapAnXemLai {
  final int maDapAn;
  final String noiDungDapAn;
  final bool laDapAnDung;

  DapAnXemLai({
    required this.maDapAn,
    required this.noiDungDapAn,
    required this.laDapAnDung,
  });

  factory DapAnXemLai.fromJson(Map<String, dynamic> json) {
    return DapAnXemLai(
      maDapAn: (json['maDapAn'] as num?)?.toInt() ?? 0,
      noiDungDapAn: json['noiDungDapAn'] as String? ?? '',
      laDapAnDung:
          json['laDapAnDung'] == true || json['laDapAnDung'] == 1,
    );
  }
}

// ==================== CÂU HỎI XEM LẠI ====================

class CauHoiXemLai {
  final int thuTuCau;
  final int maCauHoi;
  final int maChuDe;
  final String tenChuDe;
  final String noiDungCauHoi;
  final int? maDapAnDaChon;
  final int? maDapAnDung;
  final bool trangThaiDungSai;
  final List<DapAnXemLai> danhSachDapAn;

  CauHoiXemLai({
    required this.thuTuCau,
    required this.maCauHoi,
    required this.maChuDe,
    required this.tenChuDe,
    required this.noiDungCauHoi,
    this.maDapAnDaChon,
    this.maDapAnDung,
    required this.trangThaiDungSai,
    required this.danhSachDapAn,
  });

  factory CauHoiXemLai.fromJson(Map<String, dynamic> json) {
    final rawList =
        (json['danhSachDapAn'] as List<dynamic>?) ?? [];

    return CauHoiXemLai(
      thuTuCau: (json['thuTuCau'] as num?)?.toInt() ?? 0,
      maCauHoi: (json['maCauHoi'] as num?)?.toInt() ?? 0,
      maChuDe: (json['maChuDe'] as num?)?.toInt() ?? 0,
      tenChuDe: json['tenChuDe'] as String? ?? '',
      noiDungCauHoi: json['noiDungCauHoi'] as String? ?? '',
      maDapAnDaChon: (json['maDapAnDaChon'] as num?)?.toInt(),
      maDapAnDung: (json['maDapAnDung'] as num?)?.toInt(),
      trangThaiDungSai:
          json['trangThaiDungSai'] == true ||
          json['trangThaiDungSai'] == 1,
      danhSachDapAn: rawList
          .map((e) => DapAnXemLai.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }
}

// ==================== CHI TIẾT KẾT QUẢ XEM LẠI ====================

class ChiTietKetQuaXemLai {
  final int maBaiLam;
  final String tenChuDe;
  final int tongDiem;
  final int soCauDung;
  final int soCauSai;
  final int tongSoCau;
  final int thoiGianLamGiay;
  final List<CauHoiXemLai> danhSachCauHoi;

  ChiTietKetQuaXemLai({
    required this.maBaiLam,
    required this.tenChuDe,
    required this.tongDiem,
    required this.soCauDung,
    required this.soCauSai,
    required this.tongSoCau,
    required this.thoiGianLamGiay,
    required this.danhSachCauHoi,
  });

  factory ChiTietKetQuaXemLai.fromJson(Map<String, dynamic> json) {
    final rawQuestions =
        (json['danhSachCauHoi'] as List<dynamic>?) ?? [];

    return ChiTietKetQuaXemLai(
      maBaiLam: (json['maBaiLam'] as num?)?.toInt() ?? 0,
      tenChuDe: json['tenChuDe'] as String? ?? '',
      tongDiem: (json['tongDiem'] as num?)?.toInt() ?? 0,
      soCauDung: (json['soCauDung'] as num?)?.toInt() ?? 0,
      soCauSai: (json['soCauSai'] as num?)?.toInt() ?? 0,
      tongSoCau:
          (json['tongSoCau'] as num?)?.toInt() ?? rawQuestions.length,
      thoiGianLamGiay:
          (json['thoiGianLamGiay'] as num?)?.toInt() ?? 0,
      danhSachCauHoi: rawQuestions
          .map((e) => CauHoiXemLai.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList(),
    );
  }

  KetQuaVongThi toKetQuaVongThi() {
    const kyHieuList = ['A', 'B', 'C', 'D'];

    final chiTietList = danhSachCauHoi.map((item) {
      final dapAnList = List<DapAn>.generate(
        item.danhSachDapAn.length,
        (i) {
          final da = item.danhSachDapAn[i];

          return DapAn(
            maDapAn: da.maDapAn.toString(),
            kyHieu: i < kyHieuList.length
                ? kyHieuList[i]
                : (i + 1).toString(),
            noiDung: da.noiDungDapAn,
            laDapAnDung: da.laDapAnDung,
          );
        },
      );

      final ch = CauHoi(
        id: item.maCauHoi.toString(),
        chuDeId: item.maChuDe.toString(),
        tenChuDe: item.tenChuDe,
        noiDung: item.noiDungCauHoi,
        diemThuong: 10,
        danhSachDapAn: dapAnList,
        maDapAnDung: item.maDapAnDung?.toString() ?? '',
      );

      return ChiTietTraLoi(
        cauHoi: ch,
        maDapAnDaChon: item.maDapAnDaChon?.toString(),
      );
    }).toList();

    return KetQuaVongThi(
      tenBoDe: tenChuDe,
      tongDiem: tongDiem,
      soCauDung: soCauDung,
      tongSoCau: tongSoCau,
      chuoiComboCaoNhat: 0,
      thoiGianHoanThanh: Duration(seconds: thoiGianLamGiay),
      chiTiet: chiTietList,
    );
  }
}
