import 'package:flutter/material.dart';
import '../../models/diem_so.dart';
import '../../viewmodels/nguoi_dung/lam_bai_viewmodel.dart';
import 'sang_toi.dart';

class ManHinhXemLaiKetQua extends StatefulWidget {
  final KetQuaVongThi? ketQua;
  final int? maBaiLam;

  const ManHinhXemLaiKetQua({super.key, this.ketQua, this.maBaiLam})
    : assert(ketQua != null || maBaiLam != null);

  @override
  State<ManHinhXemLaiKetQua> createState() => _ManHinhXemLaiKetQuaState();
}

class _ManHinhXemLaiKetQuaState extends State<ManHinhXemLaiKetQua> {
  int _boLoc = 0;
  KetQuaVongThi? _ketQuaHienThi;
  bool _dangTai = false;
  String? _thongBaoLoi;

  bool get _isDark => appThemeNotifier.value == ThemeMode.dark;

  Color get mauNen =>
      _isDark ? const Color(0xFF181818) : const Color(0xFFF2F4F8);

  Color get mauThe => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get mauChu => _isDark ? Colors.white : const Color(0xFF1E293B);

  Color get mauChuPhu => _isDark ? Colors.white70 : const Color(0xFF64748B);

  Color get mauDapAn =>
      _isDark ? const Color(0xFF383838) : const Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();

    if (widget.ketQua != null) {
      _ketQuaHienThi = widget.ketQua;
    } else if (widget.maBaiLam != null) {
      _taiDuLieuTuServer(widget.maBaiLam!);
    }
  }

  Future<void> _taiDuLieuTuServer(int maBaiLam) async {
    setState(() {
      _dangTai = true;
      _thongBaoLoi = null;
    });

    try {
      final duLieu = await LamBaiViewModel.layChiTietXemLaiTheoMaBaiLam(
        maBaiLam,
      );

      if (!mounted) return;

      setState(() {
        _ketQuaHienThi = duLieu;
        _dangTai = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _thongBaoLoi = e.toString().replaceFirst('Exception: ', '');
        _dangTai = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        if (_dangTai) {
          return _buildManHinhTrangThai(
            noiDung: 'Đang tải dữ liệu...',
            dangTai: true,
          );
        }

        if (_thongBaoLoi != null || _ketQuaHienThi == null) {
          return _buildManHinhLoi();
        }

        final kq = _ketQuaHienThi!;

        final danhSachHienThi = kq.chiTiet.where((item) {
          if (_boLoc == 1) return item.laDapAnDung;
          if (_boLoc == 2) return !item.laDapAnDung;
          return true;
        }).toList();

        final phut = kq.thoiGianHoanThanh.inMinutes;
        final giay = kq.thoiGianHoanThanh.inSeconds % 60;

        return Scaffold(
          backgroundColor: mauNen,
          appBar: _buildAppBar(),
          body: SafeArea(
            child: Column(
              children: [
                // THẺ TỔNG KẾT
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: mauThe,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '🏆 Kết quả chung cuộc',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: mauChu,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              kq.danhGiaXepLoai.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF15803D),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Đúng: ${kq.soCauDung}/${kq.tongSoCau} câu',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: mauChu,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Thời gian: ${phut}p ${giay}s',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: mauChu,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: kq.tyLeChinhXac / 100,
                          minHeight: 8,
                          backgroundColor: _isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // BỘ LỌC
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildTabLoc(0, 'Tất cả (${kq.tongSoCau})'),
                      const SizedBox(width: 8),
                      _buildTabLoc(1, 'Đúng (${kq.soCauDung})'),
                      const SizedBox(width: 8),
                      _buildTabLoc(2, 'Sai (${kq.soCauSai})'),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // DANH SÁCH CHI TIẾT
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: danhSachHienThi.length,
                    itemBuilder: (context, index) {
                      final item = danhSachHienThi[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: mauThe,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Câu ${index + 1} • ${item.cauHoi.tenChuDe}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: mauChuPhu,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.laDapAnDung
                                        ? const Color(0xFFDCFCE7)
                                        : const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    item.laDapAnDung
                                        ? '✓ Chính xác'
                                        : '✕ Chưa đúng',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: item.laDapAnDung
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFFDC2626),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.cauHoi.noiDung,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: mauChu,
                              ),
                            ),
                            const SizedBox(height: 10),

                            ...item.cauHoi.danhSachDapAn.map((da) {
                              final laDapAnChuan =
                                  da.maDapAn == item.cauHoi.maDapAnDung;

                              final laUserChonSai =
                                  da.maDapAn == item.maDapAnDaChon &&
                                  !laDapAnChuan;

                              final mauNenDapAn = laDapAnChuan
                                  ? const Color(0xFFD1FAE5)
                                  : laUserChonSai
                                  ? const Color(0xFFFEE2E2)
                                  : mauDapAn;

                              final mauChuDapAn = laDapAnChuan
                                  ? const Color(0xFF15803D)
                                  : laUserChonSai
                                  ? const Color(0xFFDC2626)
                                  : mauChu;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: mauNenDapAn,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      laDapAnChuan
                                          ? Icons.check_circle
                                          : laUserChonSai
                                          ? Icons.cancel
                                          : Icons.circle_outlined,
                                      size: 18,
                                      color: laDapAnChuan
                                          ? const Color(0xFF15803D)
                                          : laUserChonSai
                                          ? const Color(0xFFDC2626)
                                          : mauChuPhu,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        laDapAnChuan
                                            ? 'Đáp án chuẩn: ${da.noiDung}'
                                            : da.noiDung,
                                        style: TextStyle(
                                          fontWeight: laDapAnChuan
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: mauChuDapAn,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D6CE0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.undo, color: Colors.white),
                        label: const Text(
                          'Quay lại kết quả',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                    icon: const Icon(Icons.home_outlined),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: mauThe,
      elevation: 0.5,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: mauChu),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Đáp án chi tiết',
        style: TextStyle(
          color: mauChu,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
    );
  }

  Widget _buildManHinhTrangThai({
    required String noiDung,
    required bool dangTai,
  }) {
    return Scaffold(
      backgroundColor: mauNen,
      appBar: _buildAppBar(),
      body: Center(
        child: dangTai
            ? const CircularProgressIndicator()
            : Text(noiDung, style: TextStyle(color: mauChu)),
      ),
    );
  }

  Widget _buildManHinhLoi() {
    return Scaffold(
      backgroundColor: mauNen,
      appBar: _buildAppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _thongBaoLoi ?? 'Không có dữ liệu chi tiết bài làm.',
                textAlign: TextAlign.center,
                style: TextStyle(color: mauChu),
              ),
              if (widget.maBaiLam != null) ...[
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => _taiDuLieuTuServer(widget.maBaiLam!),
                  child: const Text('Thử lại'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabLoc(int index, String label) {
    final dangChon = _boLoc == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _boLoc = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: dangChon
                ? mauThe
                : (_isDark ? const Color(0xFF555555) : const Color(0xFF94A3B8)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: dangChon ? const Color(0xFF1D6CE0) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
