import 'package:flutter/foundation.dart';

import 'package:ung_dung_do_vui/models/cau_hoi.dart';
import 'package:ung_dung_do_vui/repositories/cau_hoi_repository.dart';

class CauHoiViewModel extends ChangeNotifier {
  final CauHoiRepository repository;

  CauHoiViewModel({CauHoiRepository? repository})
      : repository = repository ?? CauHoiRepository();

  // Danh sách câu hỏi đang hiển thị
  List<CauHoi> danhSachCauHoi = [];

  // Trạng thái tải dữ liệu
  bool dangTai = false;
  bool dangTaiThem = false;
  String? loi;

  // Phân trang
  int trangHienTai = 1;
  int kichThuocTrang = 20;
  int tongSoCauHoi = 0;
  int tongSoTrang = 0;

  // Bộ lọc
  String tuKhoa = '';
  int? maChuDeDangLoc;

  bool get coTheTaiThem => trangHienTai < tongSoTrang;

  // Tải danh sách câu hỏi
  Future<void> taiDanhSach({bool lamMoi = false}) async {
    if (dangTai) return;

    if (lamMoi) {
      trangHienTai = 1;
      danhSachCauHoi = [];
    }

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final result = await repository.getDanhSach(
        page: trangHienTai,
        pageSize: kichThuocTrang,
        search: tuKhoa,
        maChuDe: maChuDeDangLoc,
      );

      final items = result['items'] as List<CauHoi>;
      final pagination =
          result['pagination'] as Map<String, dynamic>;

      danhSachCauHoi = items;

      tongSoCauHoi =
          int.tryParse(pagination['total']?.toString() ?? '') ?? 0;

      tongSoTrang =
          int.tryParse(pagination['totalPages']?.toString() ?? '') ?? 0;

      trangHienTai =
          int.tryParse(pagination['page']?.toString() ?? '') ?? 1;
    } catch (e) {
      loi = e.toString();
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  // Tìm kiếm
  Future<void> timKiem(String keyword) async {
    tuKhoa = keyword.trim();
    await taiDanhSach(lamMoi: true);
  }

  // Lọc theo chủ đề
  Future<void> locTheoChuDe(int? maChuDe) async {
    maChuDeDangLoc = maChuDe;
    await taiDanhSach(lamMoi: true);
  }

  // Tải trang tiếp theo
  Future<void> taiTrangTiepTheo() async {
    if (!coTheTaiThem || dangTai || dangTaiThem) return;

    dangTaiThem = true;
    loi = null;
    notifyListeners();

    try {
      final trangMoi = trangHienTai + 1;

      final result = await repository.getDanhSach(
        page: trangMoi,
        pageSize: kichThuocTrang,
        search: tuKhoa,
        maChuDe: maChuDeDangLoc,
      );

      final items = result['items'] as List<CauHoi>;
      final pagination =
          result['pagination'] as Map<String, dynamic>;

      danhSachCauHoi.addAll(items);

      trangHienTai =
          int.tryParse(pagination['page']?.toString() ?? '') ??
              trangMoi;

      tongSoCauHoi =
          int.tryParse(pagination['total']?.toString() ?? '') ??
              tongSoCauHoi;

      tongSoTrang =
          int.tryParse(pagination['totalPages']?.toString() ?? '') ??
              tongSoTrang;
    } catch (e) {
      loi = e.toString();
    } finally {
      dangTaiThem = false;
      notifyListeners();
    }
  }

  // Thêm câu hỏi
  Future<void> themCauHoi({
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    await repository.them(
      maChuDe: maChuDe,
      noiDungCauHoi: noiDungCauHoi,
      dapAn: dapAn,
    );

    await taiDanhSach(lamMoi: true);
  }

  // Sửa câu hỏi
  Future<void> suaCauHoi({
    required int maCauHoi,
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    await repository.sua(
      maCauHoi: maCauHoi,
      maChuDe: maChuDe,
      noiDungCauHoi: noiDungCauHoi,
      dapAn: dapAn,
    );

    await taiDanhSach(lamMoi: true);
  }

  // Xóa câu hỏi
  Future<void> xoaCauHoi(int maCauHoi) async {
    await repository.xoa(maCauHoi);
    await taiDanhSach(lamMoi: true);
  }
}