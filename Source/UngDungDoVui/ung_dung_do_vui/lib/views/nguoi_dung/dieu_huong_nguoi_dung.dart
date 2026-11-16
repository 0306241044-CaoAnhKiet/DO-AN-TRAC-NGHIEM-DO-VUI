import 'package:flutter/material.dart';

import 'man_hinh_trang_chu.dart';
import 'man_hinh_danh_sach_chu_de.dart';
import 'man_hinh_bang_xep_hang.dart';
import 'man_hinh_ho_so.dart';

class DieuHuongNguoiDung extends StatefulWidget {
  const DieuHuongNguoiDung({super.key});

  @override
  State<DieuHuongNguoiDung> createState() => _DieuHuongNguoiDungState();
}

class _DieuHuongNguoiDungState extends State<DieuHuongNguoiDung> {
  // Lưu tab đang được chọn
  int selectedIndex = 0;

  // Danh sách 4 màn hình
  final List<Widget> screens = const [
    ManHinhTrangChu(),
    ManHinhDanhSachChuDe(),
    ManHinhBangXepHang(),
    ManHinhHoSo(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),

      // Hiển thị màn hình được chọn
      body: IndexedStack(index: selectedIndex, children: screens),

      // Thanh điều hướng phía dưới
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF1677FF),
        unselectedItemColor: const Color(0xFF454554),
        selectedFontSize: 10,
        unselectedFontSize: 10,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Khám phá',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_outlined),
            activeIcon: Icon(Icons.leaderboard),
            label: 'Xếp hạng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Cá nhân',
          ),
        ],
      ),
    );
  }
}
