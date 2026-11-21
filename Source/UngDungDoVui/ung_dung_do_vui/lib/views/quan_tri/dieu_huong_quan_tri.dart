
import 'package:flutter/material.dart';

import 'man_hinh_tong_quan.dart';
import 'man_hinh_quan_ly_tai_khoan.dart';
import 'man_hinh_quan_ly_chu_de.dart';
import 'man_hinh_quan_ly_diem_cap_bac.dart';
import 'man_hinh_cai_dat_quan_tri.dart';
import 'man_hinh_quan_ly_cau_hoi_dap_an.dart';
class DieuHuongQuanTri extends StatefulWidget {
  const DieuHuongQuanTri({super.key});

  @override
  State<DieuHuongQuanTri> createState() => _DieuHuongQuanTriState();
}

class _DieuHuongQuanTriState extends State<DieuHuongQuanTri> {
  int _chiMucHienTai = 0;

  final GlobalKey<ManHinhTongQuanState> _tongQuanKey =
      GlobalKey<ManHinhTongQuanState>();

  late final List<Widget> _danhSachManHinh = [
    ManHinhTongQuan(
  key: _tongQuanKey,
    onMoTaiKhoan: () => _chuyenManHinh(1),
),
    const ManHinhQuanLyTaiKhoan(),
    ManHinhQuanLyChuDe(),
    const ManHinhQuanLyDiemCapBac(),
    const ManHinhCaiDatQuanTri(),
  ];

  void _chuyenManHinh(int index) {
    setState(() {
      _chiMucHienTai = index;
    });

    if (index == 0) {
      _tongQuanKey.currentState?.taiLaiDuLieu();
    }
  }

  bool get _dangToi =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _mauNen => Theme.of(context).colorScheme.surface;

  Color get _mauChu => Theme.of(context).colorScheme.onSurface;

  Color get _mauChuPhu =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  Color get _mauChon => _dangToi
      ? const Color(0xFF1E3A5F)
      : const Color(0xFFD6E4FF);

  Color get _mauXanh => _dangToi
      ? const Color(0xFF60A5FA)
      : const Color(0xFF0A49B5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _chiMucHienTai,
        children: _danhSachManHinh,
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _mauNen,
          border: Border(
            top: BorderSide(
              color: _dangToi
                  ? const Color(0xFF293548)
                  : const Color(0xFFF1F3F5),
              width: 0.7,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                _dangToi ? 0.15 : 0.04,
              ),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          height: 70,
          backgroundColor: _mauNen,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: _mauChon,
          selectedIndex: _chiMucHienTai,
          onDestinationSelected: _chuyenManHinh,

          labelBehavior:
              NavigationDestinationLabelBehavior.alwaysShow,

          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              final selected =
                  states.contains(WidgetState.selected);

              return TextStyle(
                fontSize: 11,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? _mauXanh : _mauChuPhu,
              );
            },
          ),

          destinations: [
            NavigationDestination(
              icon: Icon(
                Icons.grid_view_outlined,
                color: _mauChuPhu,
              ),
              selectedIcon: Icon(
                Icons.grid_view_rounded,
                color: _mauXanh,
              ),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.people_outline,
                color: _mauChuPhu,
              ),
              selectedIcon: Icon(
                Icons.people,
                color: _mauXanh,
              ),
              label: 'Tài khoản',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.quiz_outlined,
                color: _mauChuPhu,
              ),
              selectedIcon: Icon(
                Icons.quiz,
                color: _mauXanh,
              ),
              label: 'Chủ đề',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.leaderboard_outlined,
                color: _mauChuPhu,
              ),
              selectedIcon: Icon(
                Icons.leaderboard,
                color: _mauXanh,
              ),
              label: 'Xếp hạng',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.settings_outlined,
                color: _mauChuPhu,
              ),
              selectedIcon: Icon(
                Icons.settings,
                color: _mauXanh,
              ),
              label: 'Cài đặt',
            ),
          ],
        ),
      ),
    );
  }
}

// AppBar dùng chung cho các màn hình quản trị
PreferredSizeWidget buildAdminAppBar({
  required String title,
  bool showLogo = false,
}) {
  return _AdminAppBar(
    title: title,
    showLogo: showLogo,
  );
}

class _AdminAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final bool showLogo;

  const _AdminAppBar({
    required this.title,
    required this.showLogo,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mauChu = theme.colorScheme.onSurface;
    final mauChuPhu = theme.colorScheme.onSurfaceVariant;
    final mauXanh = theme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF0A49B5);

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: mauChu,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 16,

      title: Row(
        children: [
          if (showLogo) ...[
            Icon(
              Icons.bolt,
              color: mauXanh,
              size: 28,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: mauChu,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),

      actions: [
        IconButton(
          onPressed: () {},
          icon: Icon(
            Icons.search,
            color: mauChuPhu,
          ),
        ),

        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.notifications_none_rounded,
                color: mauChuPhu,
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

        Padding(
          padding: const EdgeInsets.only(
            right: 16,
            left: 4,
          ),
          child: CircleAvatar(
            radius: 17,
            backgroundColor: mauXanh,
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
