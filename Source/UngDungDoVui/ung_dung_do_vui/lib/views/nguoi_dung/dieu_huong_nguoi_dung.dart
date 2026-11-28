import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/sang_toi.dart';

import 'man_hinh_trang_chu.dart';
import 'man_hinh_danh_sach_chu_de.dart';
import 'man_hinh_bang_xep_hang.dart';
import 'man_hinh_ho_so.dart';

class _TheoDoiDieuHuong extends NavigatorObserver {
  final void Function(Route<dynamic>? route) onChanged;

  _TheoDoiDieuHuong(this.onChanged);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChanged(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChanged(null);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChanged(null);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    onChanged(newRoute);
  }
}

class DieuHuongNguoiDung extends StatefulWidget {
  static int? maNguoiDungMacDinh;
  final int? maNguoiDungHienTai;

  const DieuHuongNguoiDung({super.key, this.maNguoiDungHienTai});

  @override
  State<DieuHuongNguoiDung> createState() => _DieuHuongNguoiDungState();
}

class _DieuHuongNguoiDungState extends State<DieuHuongNguoiDung> {
  final ValueNotifier<int> _selectedIndexNotifier = ValueNotifier<int>(0);
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final ValueNotifier<bool> _coTheQuayLai = ValueNotifier<bool>(false);
  late final _TheoDoiDieuHuong _observer;

  int? get _maNguoiDung =>
      widget.maNguoiDungHienTai ?? DieuHuongNguoiDung.maNguoiDungMacDinh;

  @override
  void initState() {
    super.initState();
    _observer = _TheoDoiDieuHuong((route) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (route is MaterialPageRoute) {
          try {
            if (route.builder(context) is ManHinhDangNhap) {
              QuanLyGiaoDien.datLaiKhiDangXuat();
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ManHinhDangNhap()),
                (r) => false,
              );
              return;
            }
          } catch (_) {}
        }
        _coTheQuayLai.value = _navigatorKey.currentState?.canPop() ?? false;
      });
    });
    QuanLyGiaoDien.taiGiaoDien(_maNguoiDung);
  }

  @override
  void dispose() {
    QuanLyGiaoDien.datLaiKhiDangXuat();
    _selectedIndexNotifier.dispose();
    _coTheQuayLai.dispose();
    super.dispose();
  }

  Widget _layManHinh(int index) {
    switch (index) {
      case 0:
        return const ManHinhTrangChu();
      case 1:
        return const ManHinhDanhSachChuDe();
      case 2:
        return ManHinhBangXepHang(maNguoiDungHienTai: _maNguoiDung);
      case 3:
        return const ManHinhHoSo();
      default:
        return const ManHinhTrangChu();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _coTheQuayLai,
      builder: (context, canPopNested, child) {
        return PopScope(
          canPop: !canPopNested,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _navigatorKey.currentState?.maybePop();
            }
          },
          child: child!,
        );
      },
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: appThemeNotifier,
        builder: (context, themeMode, child) {
          final bool isDark = themeMode == ThemeMode.dark;

          return ColorFiltered(
            colorFilter: isDark
                ? boLocGiaoDienToi
                : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
            child: child,
          );
        },
        child: Navigator(
          key: _navigatorKey,
          observers: [_observer],
          onGenerateRoute: (settings) {
            return MaterialPageRoute(
              builder: (_) => ValueListenableBuilder<int>(
                valueListenable: _selectedIndexNotifier,
                builder: (context, selectedIndex, _) {
                  return Scaffold(
                    backgroundColor: const Color(0xFFEEEEEE),
                    body: _layManHinh(selectedIndex),
                    bottomNavigationBar: BottomNavigationBar(
                      currentIndex: selectedIndex,
                      onTap: (index) {
                        if (_selectedIndexNotifier.value != index) {
                          _selectedIndexNotifier.value = index;
                        }
                      },
                      type: BottomNavigationBarType.fixed,
                      backgroundColor: Colors.white,
                      selectedItemColor: const Color(0xFF448AFF),
                      unselectedItemColor: Colors.grey,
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
              ),
            );
          },
        ),
      ),
    );
  }
}