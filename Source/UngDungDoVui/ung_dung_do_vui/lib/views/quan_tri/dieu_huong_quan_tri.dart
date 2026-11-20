
import 'package:flutter/material.dart';

import 'man_hinh_tong_quan.dart';
import 'man_hinh_quan_ly_tai_khoan.dart';
import 'man_hinh_quan_ly_chu_de.dart';
import 'man_hinh_quan_ly_diem_cap_bac.dart';
import 'man_hinh_cai_dat_quan_tri.dart';

class DieuHuongQuanTri extends StatefulWidget {
  const DieuHuongQuanTri({super.key});

  @override
  State<DieuHuongQuanTri> createState() => _DieuHuongQuanTriState();
}

class _DieuHuongQuanTriState extends State<DieuHuongQuanTri> {
  int _chiMucHienTai = 0;

  // Key để gọi hàm tải dữ liệu của trang chủ
  final GlobalKey<ManHinhTongQuanState> _tongQuanKey =
      GlobalKey<ManHinhTongQuanState>();

  late final List<Widget> _danhSachManHinh = [
    ManHinhTongQuan(key: _tongQuanKey),
    const ManHinhQuanLyTaiKhoan(),
    const ManHinhQuanLyChuDe(),
    const ManHinhQuanLyDiemCapBac(),
    const ManHinhCaiDatQuanTri(),
  ];

  // Xử lý chuyển tab
  void _chuyenManHinh(int index) {
    setState(() {
      _chiMucHienTai = index;
    });

    // Khi quay lại trang chủ, tự động tải dữ liệu mới
    if (index == 0) {
      _tongQuanKey.currentState?.taiLaiDuLieu();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _chiMucHienTai,
        children: _danhSachManHinh,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          height: 70,
          backgroundColor: Colors.white,
          elevation: 0,
          indicatorColor: const Color(0xFFD6E4FF),
          selectedIndex: _chiMucHienTai,
          onDestinationSelected: _chuyenManHinh,
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.grid_view_outlined,
                color: Color(0xFF475569),
              ),
              selectedIcon: Icon(
                Icons.grid_view_rounded,
                color: Color(0xFF0A49B5),
              ),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.people_outline,
                color: Color(0xFF475569),
              ),
              selectedIcon: Icon(
                Icons.people,
                color: Color(0xFF0A49B5),
              ),
              label: 'Tài khoản',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.quiz_outlined,
                color: Color(0xFF475569),
              ),
              selectedIcon: Icon(
                Icons.quiz,
                color: Color(0xFF0A49B5),
              ),
              label: 'Chủ đề',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.leaderboard_outlined,
                color: Color(0xFF475569),
              ),
              selectedIcon: Icon(
                Icons.leaderboard,
                color: Color(0xFF0A49B5),
              ),
              label: 'Xếp hạng',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.settings_outlined,
                color: Color(0xFF475569),
              ),
              selectedIcon: Icon(
                Icons.settings,
                color: Color(0xFF0A49B5),
              ),
              label: 'Cài đặt',
            ),
          ],
        ),
      ),
    );
  }
}

// Hàm AppBar dùng chung cho các file con
PreferredSizeWidget buildAdminAppBar({
  required String title,
  bool showLogo = false,
}) {
  return AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
    titleSpacing: 16,
    title: Row(
      children: [
        if (showLogo) ...[
          const Icon(
            Icons.bolt,
            color: Color(0xFF0A49B5),
            size: 28,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
    actions: [
      IconButton(
        onPressed: () {},
        icon: const Icon(
          Icons.search,
          color: Color(0xFF334155),
        ),
      ),
      Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF334155),
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFDC2626),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      const Padding(
        padding: EdgeInsets.only(right: 16, left: 4),
        child: CircleAvatar(
          radius: 17,
          backgroundColor: Color(0xFF0A49B5),
          child: Icon(
            Icons.person_outline,
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
    ],
  );
}
