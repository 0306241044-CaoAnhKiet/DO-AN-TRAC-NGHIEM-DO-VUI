import 'package:flutter/material.dart';

import 'package:ung_dung_do_vui/models/lich_su.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/lich_su_tra_loi.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/diem_danh_viewmodel.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/chu_de_viewmodel.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/chi_tiet_bai_lam.dart';

class ManHinhLichSuTraLoi extends StatefulWidget {
  const ManHinhLichSuTraLoi({super.key});

  @override
  State<ManHinhLichSuTraLoi> createState() => _ManHinhLichSuTraLoiState();
}

class _ManHinhLichSuTraLoiState extends State<ManHinhLichSuTraLoi> {
  final LichSuTraLoiViewModel _viewModel = LichSuTraLoiViewModel();

  final ChuDeViewModel _chuDeVM = ChuDeViewModel.instance;

  static const Color xanh = Color(0xFF2879E8);

  String? _maChuDeDangChon;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get nen => _isDark ? const Color(0xFF242424) : const Color(0xFFF0F0F0);

  Color get chu => _isDark ? Colors.white : const Color(0xFF10243A);

  Color get nenThe => _isDark ? const Color(0xFF303030) : Colors.white;

  Color get nenPhu =>
      _isDark ? const Color(0xFF3A4558) : const Color(0xFFEEF2FF);

  Color get chuPhu => _isDark ? Colors.white70 : const Color(0xFF454557);

  @override
  void initState() {
    super.initState();
    _viewModel.taiLichSu();
    _chuDeVM.taiDanhSachChuDe();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // LỌC LỊCH SỬ THEO CHỦ ĐỀ
  List<TranDauModel> get _danhSachLoc {
    if (_maChuDeDangChon == null) {
      return _viewModel.danhSach;
    }

    return _viewModel.danhSach
        .where((tran) => tran.maChuDe.toString() == _maChuDeDangChon)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nen,
      appBar: AppBar(
        backgroundColor: nenThe,
        elevation: 1,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: chu, size: 22),
        ),
        title: Text(
          'Lịch sử trả lời',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: chu,
          ),
        ),
        titleSpacing: 0,
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, child) {
          if (_viewModel.dangTai) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_viewModel.loi != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _viewModel.loi!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: chu),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _viewModel.taiLichSu,
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(35, 10, 35, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _thePhongDo(_danhSachLoc),
                  const SizedBox(height: 16),
                  _cacTab(),
                  const SizedBox(height: 14),
                  _phanLichSuTheoNgay(_danhSachLoc),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _thePhongDo(List<TranDauModel> danhSach) {
    final diemDanhVM = DiemDanhViewModel.instance;
    final nguoiDung = diemDanhVM.nguoiDung;
    final chuoiNgay = nguoiDung.chuoiNgay;

    final soLuotThi = danhSach.length;

    // Một lượt thắng khi nhận được điểm dương.
    final soTranThang = danhSach.where((tran) => tran.diemElo > 0).length;

    double tyLeThang = 0;

    if (_maChuDeDangChon == null) {
      // TẤT CẢ: tính trung bình tỷ lệ thắng của 5 chủ đề.
      double tongTyLe = 0;

      for (final chuDe in _chuDeVM.danhSachChuDe) {
        final maChuDe = chuDe.id;

        final tranChuDe = _viewModel.danhSach
            .where((tran) => tran.maChuDe.toString() == maChuDe)
            .toList();

        if (tranChuDe.isNotEmpty) {
          final soThang = tranChuDe.where((tran) => tran.diemElo > 0).length;
          tongTyLe += soThang / tranChuDe.length * 100;
        }
      }

      tyLeThang = tongTyLe / 5;
    } else {
      // CHỌN MỘT CHỦ ĐỀ.
      tyLeThang = soLuotThi == 0 ? 0 : soTranThang / soLuotThi * 100;
    }

    // Lấy tổng điểm tích lũy SQL của từng chủ đề.
    // Không cộng lặp lại điểm của nhiều bài làm cùng chủ đề.
    final Map<int, int> diemTheoChuDe = {};

    for (final tran in _viewModel.danhSach) {
      diemTheoChuDe[tran.maChuDe] = tran.tongDiemChuDe;
    }

    // Tổng điểm theo chủ đề đang chọn.
    final int tongDiem;

    if (_maChuDeDangChon == null) {
      // Tất cả: cộng điểm tích lũy của các chủ đề.
      tongDiem = diemTheoChuDe.values.fold<int>(0, (tong, diem) => tong + diem);
    } else {
      // Một chủ đề: lấy đúng điểm tích lũy của chủ đề đó.
      final maChuDe = int.tryParse(_maChuDeDangChon!);
      tongDiem = diemTheoChuDe[maChuDe] ?? 0;
    }

    final tyLeThangHienThi = '${tyLeThang.round()}%';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: nenThe,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFA51B),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Color(0xFF604000),
                  size: 22,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phong Độ Của Bạn',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: chu,
                      ),
                    ),
                    Text(
                      'Thống kê bài làm của bạn',
                      style: TextStyle(fontSize: 14, color: chuPhu),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: nenPhu,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.orange,
                      size: 17,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Streak $chuoiNgay\nngày',
                      style: TextStyle(fontSize: 11, color: chu),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: _oPhongDo(
                  Icons.sports_esports,
                  Colors.deepPurple,
                  '$soLuotThi',
                  'Lượt thi',
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _oPhongDo(
                  Icons.verified,
                  const Color(0xFF176C27),
                  tyLeThangHienThi,
                  'Tỷ lệ thắng',
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _oPhongDo(
                  Icons.star,
                  Colors.orange,
                  '$tongDiem',
                  'Tổng điểm',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: nenPhu,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                Text(
                  'Bậc: ${nguoiDung.bacHang}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (nguoiDung.tongDiem / 100).clamp(0.0, 1.0),
                      minHeight: 9,
                      backgroundColor: _isDark
                          ? const Color(0xFF596780)
                          : const Color(0xFFD9E5FF),
                      valueColor: const AlwaysStoppedAnimation<Color>(xanh),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${nguoiDung.tongDiem.clamp(0, 100)}/100',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: chuPhu,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _oPhongDo(IconData icon, Color mau, String giaTri, String tieuDe) {
    return Container(
      height: 82,
      color: nenPhu,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 21, color: mau),
          const SizedBox(height: 3),
          Text(
            giaTri,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: mau,
            ),
          ),
          Text(tieuDe, style: TextStyle(fontSize: 12, color: chuPhu)),
        ],
      ),
    );
  }

  // TAB TẤT CẢ VÀ CÁC CHỦ ĐỀ
  Widget _cacTab() {
    return AnimatedBuilder(
      animation: _chuDeVM,
      builder: (context, child) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _tabTen('Tất cả', 'tat_ca'),
              ..._chuDeVM.danhSachChuDe.map(
                (chuDe) => _tabTen(chuDe.tenChuDe, chuDe.id),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabTen(String ten, String id) {
    final dangChon = id == 'tat_ca'
        ? _maChuDeDangChon == null
        : _maChuDeDangChon == id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _maChuDeDangChon = id == 'tat_ca' ? null : id;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 9),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: dangChon
              ? xanh
              : (_isDark ? const Color(0xFF424242) : const Color(0xFFD0D6E0)),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          ten,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: dangChon ? Colors.white : chu,
          ),
        ),
      ),
    );
  }

  // PHÂN NHÓM LỊCH SỬ THEO NGÀY
  Widget _phanLichSuTheoNgay(List<TranDauModel> danhSach) {
    final homNay = DateTime.now();
    final ngayHomNay = DateTime(homNay.year, homNay.month, homNay.day);

    final homQua = ngayHomNay.subtract(const Duration(days: 1));

    DateTime? layNgay(TranDauModel tran) {
      final ngay = tran.thoiGianKetThuc ?? tran.thoiGianBatDau;

      if (ngay == null) return null;

      return DateTime(ngay.year, ngay.month, ngay.day);
    }

    final dsHomNay = danhSach.where((tran) {
      return layNgay(tran) == ngayHomNay;
    }).toList();

    final dsHomQua = danhSach.where((tran) {
      return layNgay(tran) == homQua;
    }).toList();

    final dsTruocDo = danhSach.where((tran) {
      final ngay = layNgay(tran);
      return ngay == null || ngay.isBefore(homQua);
    }).toList();

    if (danhSach.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text('Chưa có lịch sử làm bài.', style: TextStyle(color: chu)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tieuDeNgay('Hôm nay', dsHomNay.length),
        const SizedBox(height: 8),
        ...dsHomNay.map(_theTranDau),

        const SizedBox(height: 25),
        _tieuDeNgay('Hôm qua', dsHomQua.length),
        const SizedBox(height: 8),
        ...dsHomQua.map(_theTranDau),

        const SizedBox(height: 25),
        _tieuDeNgay('Trước đó', dsTruocDo.length),
        const SizedBox(height: 8),
        ...dsTruocDo.map(_theTranDau),
      ],
    );
  }

  // TIÊU ĐỀ NGÀY
  Widget _tieuDeNgay(String ngay, int soTran) {
    return Row(
      children: [
        const Icon(Icons.circle, size: 11, color: Color(0xFF3828D8)),
        const SizedBox(width: 6),
        Text(
          ngay,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: chu,
          ),
        ),
        const Spacer(),
        Text(
          '$soTran lượt làm bài',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: chuPhu,
          ),
        ),
      ],
    );
  }

  // THẺ BÀI LÀM
  Widget _theTranDau(TranDauModel tran) {
    final thoiGian = tran.thoiGianKetThuc ?? tran.thoiGianBatDau;
    final diem = tran.diemElo;

    final diemHienThi = diem > 0 ? '+$diem' : '$diem';

    final mauDiem = diem > 0
        ? Colors.green
        : diem < 0
        ? Colors.red
        : chuPhu;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: nenThe,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                color: const Color(0xFF2879E8),
                child: const Icon(
                  Icons.menu_book,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tran.tenChuDe,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: chu,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: chuPhu),
                        const SizedBox(width: 3),
                        Text(
                          thoiGian != null
                              ? '${thoiGian.hour.toString().padLeft(2, '0')}:'
                                    '${thoiGian.minute.toString().padLeft(2, '0')}'
                              : 'Không rõ thời gian',
                          style: TextStyle(fontSize: 13, color: chuPhu),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                diemHienThi,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: mauDiem,
                ),
              ),
              const Icon(Icons.star, size: 17, color: Colors.orange),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            color: nenPhu,
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: Color(0xFF006044),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${tran.soCauDung}/${tran.tongSoCau} câu đúng',
                    style: TextStyle(fontSize: 14, color: chu),
                  ),
                ),
                Text(
                  '${tran.soCauSai} câu sai',
                  style: TextStyle(fontSize: 13, color: chuPhu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.circle, size: 9, color: Color(0xFF2879E8)),
              const SizedBox(width: 4),
              Text(
                'Mã bài làm: ${tran.maBaiLam}',
                style: TextStyle(fontSize: 12, color: chuPhu),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  _xemChiTiet(tran);
                },
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: nenPhu,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Chi tiết',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(Icons.chevron_right, size: 17, color: Colors.blue),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CHUYỂN SANG MÀN HÌNH CHI TIẾT BÀI LÀM
  void _xemChiTiet(TranDauModel tran) {
    debugPrint('Đang mở chi tiết bài làm: ${tran.maBaiLam}');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return ChiTietBaiLam(maBaiLam: tran.maBaiLam);
        },
      ),
    );
  }
}
