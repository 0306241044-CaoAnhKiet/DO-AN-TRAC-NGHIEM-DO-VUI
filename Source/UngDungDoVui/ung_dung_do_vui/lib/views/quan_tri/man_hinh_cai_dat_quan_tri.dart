import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/dang_nhap.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/dieu_huong_nguoi_dung.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/sang_toi.dart';
import 'dieu_huong_quan_tri.dart';
import '../../config/theme_manager.dart';
import '../../viewmodels/quan_tri/cai_dat_viewmodel.dart';

class ManHinhCaiDatQuanTri extends StatefulWidget {
  const ManHinhCaiDatQuanTri({super.key});

  @override
  State<ManHinhCaiDatQuanTri> createState() => _ManHinhCaiDatQuanTriState();
}

class _ManHinhCaiDatQuanTriState extends State<ManHinhCaiDatQuanTri> {
  final CaiDatViewModel viewModel = CaiDatViewModel();

  bool _dangCapNhat = false;

  int? get _maQuanTri =>
      DieuHuongQuanTri.maQuanTriMacDinh ??
      DieuHuongNguoiDung.maNguoiDungMacDinh;

  @override
  void initState() {
    super.initState();
    QuanLyGiaoDien.taiGiaoDien(_maQuanTri);
  }

  Future<void> _doiGiaoDien(bool value) async {
    final bool isDark = !value;
    final giaoDien = isDark ? 'Tối' : 'Sáng';

    setState(() {
      _dangCapNhat = true;
    });

    try {
      await QuanLyGiaoDien.luuGiaoDien(_maQuanTri, isDark, baoLoi: true);
      appThemeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
      themeModeNotifier.value = appThemeNotifier.value;

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã chuyển sang giao diện $giaoDien'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể lưu giao diện: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _dangCapNhat = false;
        });
      }
    }
  }

  Future<void> _dangXuatAdmin() async {
    final bool? xacNhan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xác nhận đăng xuất'),
        content: const Text(
          'Bạn có chắc chắn muốn đăng xuất khỏi hệ thống Admin không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (xacNhan != true || !mounted) return;

    await DangNhapViewModel.dangXuat(_maQuanTri);

    if (!mounted) return;

    QuanLyGiaoDien.datLaiKhiDangXuat();
    DieuHuongQuanTri.maQuanTriMacDinh = null;
    DieuHuongNguoiDung.maNguoiDungMacDinh = null;

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ManHinhDangNhap()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        final bool isLightTheme = themeMode == ThemeMode.light;

        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: buildAdminAppBar(title: 'Cài Đặt', maAdmin: _maQuanTri??0),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HIỂN THỊ VÀ GIAO DIỆN
                const Text(
                  'HIỂN THỊ & GIAO DIỆN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A49B5),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isLightTheme
                              ? Icons.wb_sunny_outlined
                              : Icons.dark_mode_outlined,
                          color: colors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chế độ giao diện',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isLightTheme
                                  ? 'Đang kích hoạt: Sáng (Light Theme)'
                                  : 'Đang kích hoạt: Tối (Dark Theme)',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Switch(
                        value: isLightTheme,
                        onChanged: _dangCapNhat ? null : _doiGiaoDien,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // THÔNG TIN ỨNG DỤNG
                const Text(
                  'THÔNG BÁO KIỂM TRA & HOẠT ĐỘNG',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A49B5),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.verified_outlined,
                          color: colors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin AF3',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Bản phát hành chính thức 2024',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'v2.4.0',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ĐĂNG XUẤT
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _dangXuatAdmin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFADBD8),
                      foregroundColor: const Color(0xFFB91C1C),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 20),
                    label: const Text(
                      'Đăng xuất khỏi hệ thống Admin',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: Text(
                    'Phiên quản trị sẽ kết thúc an toàn trên thiết bị này',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}