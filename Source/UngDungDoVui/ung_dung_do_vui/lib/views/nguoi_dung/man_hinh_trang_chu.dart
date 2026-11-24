import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/diem_danh_viewmodel.dart';

import '../../models/chu_de.dart';
import '../../viewmodels/nguoi_dung/chu_de_viewmodel.dart';
import 'man_hinh_diem_danh.dart';
import 'man_hinh_lam_bai.dart';

class ManHinhTrangChu extends StatefulWidget {
  const ManHinhTrangChu({super.key});

  @override
  State<ManHinhTrangChu> createState() => _ManHinhTrangChuState();
}

class _ManHinhTrangChuState extends State<ManHinhTrangChu> {
  final DiemDanhViewModel _diemDanhVM = DiemDanhViewModel.instance;
  final ChuDeViewModel _chuDeVM = ChuDeViewModel.instance;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _nen => _isDark ? const Color(0xFF181818) : const Color(0xFFF2F4F8);

  Color get _nenThe => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get _chu => _isDark ? Colors.white : const Color(0xFF1E293B);

  Color get _chuPhu => _isDark ? Colors.white70 : const Color(0xFF64748B);

  Color get _nenChip => _isDark
      ? const Color(0xFF35465A)
      : const Color(0xFF7DD3FC).withValues(alpha: 0.55);

  Color get _nenNgayChuaDiemDanh =>
      _isDark ? const Color(0xFF383838) : const Color(0xFFF1F5F9);

  Color get _nenNgayHomNay =>
      _isDark ? const Color(0xFF39305A) : const Color(0xFFEDE9FE);

  Color get _nenNgayDaDiemDanh =>
      _isDark ? const Color(0xFF254B3B) : const Color(0xFFD1FAE5);

  @override
  void initState() {
    super.initState();

    _diemDanhVM.kiemTraChuoiKhiMoApp();
    _chuDeVM.taiDanhSachChuDe();
    _diemDanhVM.taiThongTinNguoiDung();
  }

  // MỞ MÀN HÌNH LÀM BÀI
  void _moManHinhLamBai({ChuDe? chuDe}) {
    // Nếu chọn Vào thi ngay thì lấy chủ đề đầu tiên
    final ChuDe? chuDeDuocChon =
        chuDe ??
        (_chuDeVM.danhSachChuDe.isNotEmpty
            ? _chuDeVM.danhSachChuDe.first
            : null);

    if (chuDeDuocChon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hiện chưa có chủ đề để thi!')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManHinhLamBai(
          maChuDe: chuDeDuocChon.id.toString(),
          tieuDeHienThi: chuDeDuocChon.tenChuDe,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_diemDanhVM, _chuDeVM]),
      builder: (context, _) {
        final user = _diemDanhVM.nguoiDung;

        return Scaffold(
          backgroundColor: _nen,
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTheThongTinUser(user),
                  const SizedBox(height: 14),
                  _buildTheDiemDanh(context),
                  const SizedBox(height: 14),
                  _buildBannerDauTruong(),
                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.grid_view_rounded,
                            color: Color(0xFF1E73E8),
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Chủ đề',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _chu,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _isDark
                              ? const Color(0xFF263B5A)
                              : const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_chuDeVM.danhSachChuDe.length} loại',
                          style: const TextStyle(
                            color: Color(0xFF60A5FA),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _chuDeVM.danhSachChuDe.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.25,
                        ),
                    itemBuilder: (context, index) {
                      final chuDe = _chuDeVM.danhSachChuDe[index];
                      return _buildTheChuDe(chuDe);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // THÔNG TIN NGƯỜI DÙNG
  Widget _buildTheThongTinUser(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _nenThe,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.15 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFF0F172A),
                child: Icon(Icons.person, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.hoTen,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _chu,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.bacHang,
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              _buildChipChiSo(
                icon: Icons.favorite,
                mauIcon: Colors.pinkAccent,
                tieuDe: 'Chuỗi',
                giaTri: '${user.chuoiNgay} ngày',
              ),
              const SizedBox(width: 8),
              _buildChipChiSo(
                icon: Icons.emoji_events,
                mauIcon: Colors.amber,
                tieuDe: 'Xếp Hạng',
                giaTri: '${user.xepHang}',
              ),
              const SizedBox(width: 8),
              _buildChipChiSo(
                icon: Icons.star_rounded,
                mauIcon: Colors.orange,
                tieuDe: 'Tổng Điểm',
                giaTri: '${user.tongDiem}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CHIP CHỈ SỐ
  Widget _buildChipChiSo({
    required IconData icon,
    required Color mauIcon,
    required String tieuDe,
    required String giaTri,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: _nenChip,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: mauIcon, size: 18),
            const SizedBox(width: 4),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tieuDe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: _chuPhu),
                  ),
                  Text(
                    giaTri,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _chu,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ĐIỂM DANH
  Widget _buildTheDiemDanh(BuildContext context) {
    final daDiemDanh = _diemDanhVM.daDiemDanhHomNay;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ManHinhDiemDanh()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _nenThe,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isDark ? 0.15 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: Color(0xFFD97706),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Điểm Danh 7 Ngày',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: _chu,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, size: 18, color: _chuPhu),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _nenNgayDaDiemDanh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Chuỗi ${_diemDanhVM.nguoiDung.chuoiNgay} ngày',
                    style: const TextStyle(
                      color: Color(0xFF34D399),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: List.generate(_diemDanhVM.danhSach7Ngay.length, (
                index,
              ) {
                final item = _diemDanhVM.danhSach7Ngay[index];
                final laHomNay = index == _diemDanhVM.chiSoHomNay;

                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: index < 6 ? 4 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: item.daDiemDanh
                          ? _nenNgayDaDiemDanh
                          : (laHomNay ? _nenNgayHomNay : _nenNgayChuaDiemDanh),
                      borderRadius: BorderRadius.circular(10),
                      border: laHomNay
                          ? Border.all(
                              color: const Color(0xFF4F46E5),
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(
                          laHomNay ? 'Hôm\nnay' : 'N.${item.ngayThu}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                            color: _chu,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Icon(
                          item.daDiemDanh
                              ? Icons.check_circle
                              : (item.ngayThu == 7
                                    ? Icons.card_giftcard
                                    : Icons.stars_rounded),
                          size: 16,
                          color: item.daDiemDanh
                              ? const Color(0xFF15803D)
                              : (laHomNay
                                    ? const Color(0xFF4F46E5)
                                    : Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+${item.diemThucNhan}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _chu,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton.icon(
                onPressed: daDiemDanh || _diemDanhVM.dangXuLy
                    ? null
                    : () async {
                        final thongBao = await _diemDanhVM.diemDanhTrangChu();

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(thongBao)));
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  disabledBackgroundColor: Colors.grey.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                icon: Icon(
                  daDiemDanh ? Icons.lock_clock : Icons.card_giftcard_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _diemDanhVM.dangXuLy
                        ? 'Đang xử lý...'
                        : daDiemDanh
                        ? 'Đã Điểm Danh Hôm Nay (Đợi Ngày Mai)'
                        : 'Điểm Danh Nhận +1 Điểm',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BANNER ĐẤU TRƯỜNG
  Widget _buildBannerDauTruong() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        '• THỬ THÁCH HÔM NAY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Đấu Trường Trí Tuệ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Chinh phục câu hỏi xoắn não, nhân đôi điểm thưởng và giành vị trí xếp hạng cao nhất!',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.psychology_rounded,
                size: 64,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => _moManHinhLamBai(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              icon: const Icon(Icons.play_circle_fill, color: Colors.white),
              label: const Text(
                'VÀO THI NGAY →',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // THẺ CHỦ ĐỀ
  Widget _buildTheChuDe(ChuDe chuDe) {
    return InkWell(
      onTap: () => _moManHinhLamBai(chuDe: chuDe),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: _nenThe,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isDark ? 0.15 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: chuDe.mauSac,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Icon(chuDe.icon, size: 42, color: Colors.white),
              ),
            ),
            Expanded(
              flex: 2,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    chuDe.tenChuDe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _chu,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
