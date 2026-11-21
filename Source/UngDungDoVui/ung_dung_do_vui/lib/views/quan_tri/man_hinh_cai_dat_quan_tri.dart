import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';
import '../../services/theme_manager.dart';
import '../../viewmodels/quan_tri/cai_dat_viewmodel.dart';
class ManHinhCaiDatQuanTri extends StatefulWidget {
  const ManHinhCaiDatQuanTri({super.key});

  @override
  State<ManHinhCaiDatQuanTri> createState() => _ManHinhCaiDatQuanTriState();
}

class _ManHinhCaiDatQuanTriState extends State<ManHinhCaiDatQuanTri> {
final CaiDatViewModel viewModel = CaiDatViewModel();

bool _dangCapNhat = false;

bool get _isLightTheme =>
    themeModeNotifier.value == ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAdminAppBar(title: 'Cài Đặt'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('HIỂN THỊ & GIAO DIỆN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5), letterSpacing: 0.5)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFEBF2FF), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.wb_sunny_outlined, color: Color(0xFF0A49B5), size: 22)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Chế độ giao diện', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(_isLightTheme ? 'Đang kích hoạt: Sáng (Light Theme)' : 'Đang kích hoạt: Tối (Dark Theme)', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  Switch(
  value: _isLightTheme,
  onChanged: _dangCapNhat
      ? null
      : (value) async {
          final giaoDien = value ? 'Sáng' : 'Tối';

          setState(() {
            _dangCapNhat = true;
          });

          try {
            // Lưu vào SQL Server trước
            await viewModel.capNhatGiaoDien(giaoDien);

            if (!mounted) return;

            // Lưu thành công mới đổi giao diện toàn ứng dụng
            themeModeNotifier.value =
                value ? ThemeMode.light : ThemeMode.dark;

            setState(() {});
          } catch (e) {
            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Không thể lưu giao diện: $e'),
              ),
            );
          } finally {
            if (mounted) {
              setState(() {
                _dangCapNhat = false;
              });
            }
          }
        },
)
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('THÔNG BÁO KIỂM TRA & HOẠT ĐỘNG', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5), letterSpacing: 0.5)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFE9EEF6), borderRadius: BorderRadius.circular(18)),
              child: Row(
                children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFD6E4FF), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.verified_outlined, color: Color(0xFF0A49B5), size: 22)),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin AF3', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('Bản phát hành chính thức 2024', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFD6E4FF), borderRadius: BorderRadius.circular(12)), child: const Text('v2.4.0', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5)))),
                ],
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFADBD8), foregroundColor: const Color(0xFFB91C1C), elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text('Đăng xuất khỏi hệ thống Admin', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            const Center(child: Text('Phiên quản trị sẽ kết thúc an toàn trên thiết bị này', style: TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
          ],
        ),
      ),
    );
  }
}