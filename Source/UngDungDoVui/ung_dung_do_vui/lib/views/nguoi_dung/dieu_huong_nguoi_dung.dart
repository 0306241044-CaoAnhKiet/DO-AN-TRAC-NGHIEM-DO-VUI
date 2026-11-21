import 'package:flutter/material.dart';

import 'man_hinh_trang_chu.dart';
import 'man_hinh_danh_sach_chu_de.dart';
import 'man_hinh_bang_xep_hang.dart';
import 'man_hinh_ho_so.dart';

class DieuHuongNguoiDung extends StatefulWidget {
  static int? maNguoiDungMacDinh;
  final int? maNguoiDungHienTai;

  const DieuHuongNguoiDung({super.key, this.maNguoiDungHienTai});

  @override
  State<DieuHuongNguoiDung> createState() => _DieuHuongNguoiDungState();
}

class _DieuHuongNguoiDungState extends State<DieuHuongNguoiDung> {
  int selectedIndex = 0;

  late final List<Widget> screens = [
    const ManHinhTrangChu(),
    const ManHinhDanhSachChuDe(),
    ManHinhBangXepHang(
      maNguoiDungHienTai:
          widget.maNguoiDungHienTai ?? DieuHuongNguoiDung.maNguoiDungMacDinh,
    ),
    const ManHinhHoSo(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: IndexedStack(index: selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: theme.bottomNavigationBarTheme.backgroundColor,
        selectedItemColor: theme.bottomNavigationBarTheme.selectedItemColor,
        unselectedItemColor: theme.bottomNavigationBarTheme.unselectedItemColor,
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
