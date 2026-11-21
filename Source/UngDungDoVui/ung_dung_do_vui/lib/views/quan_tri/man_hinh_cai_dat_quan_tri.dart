
import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';
import '../../config/theme_manager.dart';
import '../../viewmodels/quan_tri/cai_dat_viewmodel.dart';

class ManHinhCaiDatQuanTri extends StatefulWidget {
  const ManHinhCaiDatQuanTri({super.key});

  @override
  State<ManHinhCaiDatQuanTri> createState() =>
      _ManHinhCaiDatQuanTriState();
}

class _ManHinhCaiDatQuanTriState
    extends State<ManHinhCaiDatQuanTri> {
  final CaiDatViewModel viewModel = CaiDatViewModel();

  bool _dangCapNhat = false;

  Future<void> _doiGiaoDien(bool value) async {
    final giaoDien = value ? 'Sáng' : 'Tối';

    setState(() {
      _dangCapNhat = true;
    });

    try {
      // ViewModel sẽ lưu SQL Server và cập nhật themeModeNotifier.
      await viewModel.capNhatGiaoDien(giaoDien);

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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, themeMode, child) {
        final bool isLightTheme =
            themeMode == ThemeMode.light;

        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: buildAdminAppBar(title: 'Cài Đặt'),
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
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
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
                        onChanged: _dangCapNhat
                            ? null
                            : _doiGiaoDien,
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
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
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
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFADBD8),
                      foregroundColor: const Color(0xFFB91C1C),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 20,
                    ),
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
