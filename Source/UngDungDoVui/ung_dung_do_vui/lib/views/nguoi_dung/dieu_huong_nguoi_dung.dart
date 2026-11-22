import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/sang_toi.dart';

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

  Widget _layManHinh(int index) {
    switch (index) {
      case 0:
        return const ManHinhTrangChu();

      case 1:
        return const ManHinhDanhSachChuDe();

      case 2:
        return ManHinhBangXepHang(
          maNguoiDungHienTai:
              widget.maNguoiDungHienTai ??
              DieuHuongNguoiDung.maNguoiDungMacDinh,
        );

      case 3:
        return const ManHinhHoSo();

      default:
        return const ManHinhTrangChu();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        final bool isDark = themeMode == ThemeMode.dark;

        return Scaffold(
          backgroundColor: isDark
              ? const Color(0xFF303030)
              : const Color(0xFFEEEEEE),

          body: _layManHinh(selectedIndex),

          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: (index) {
              if (selectedIndex != index) {
                setState(() {
                  selectedIndex = index;
                });
              }
            },
            type: BottomNavigationBarType.fixed,

            backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,

            selectedItemColor: const Color(0xFF448AFF),

            unselectedItemColor: isDark ? Colors.white70 : Colors.grey,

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
      },
    );
  }
}
