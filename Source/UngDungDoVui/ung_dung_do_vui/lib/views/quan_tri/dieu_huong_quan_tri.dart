import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/dieu_huong_nguoi_dung.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/sang_toi.dart';

import 'man_hinh_tong_quan.dart';
import 'man_hinh_quan_ly_tai_khoan.dart';
import 'man_hinh_quan_ly_chu_de.dart';
import 'man_hinh_quan_ly_diem_cap_bac.dart';
import 'man_hinh_cai_dat_quan_tri.dart';
import 'man_hinh_quan_ly_tin_nhan.dart';

class _TheoDoiDieuHuongQuanTri extends NavigatorObserver {
  final void Function(Route<dynamic>? route) onChanged;

  _TheoDoiDieuHuongQuanTri(this.onChanged);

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

class DieuHuongQuanTri extends StatefulWidget {
  static int? maQuanTriMacDinh;
  final int? maNguoiDungHienTai;

  const DieuHuongQuanTri({super.key, this.maNguoiDungHienTai});

  @override
  State<DieuHuongQuanTri> createState() => _DieuHuongQuanTriState();
}

class _DieuHuongQuanTriState extends State<DieuHuongQuanTri> {
  final ValueNotifier<int> _chiMucNotifier = ValueNotifier<int>(0);
  final GlobalKey<ManHinhTongQuanState> _tongQuanKey =
      GlobalKey<ManHinhTongQuanState>();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final ValueNotifier<bool> _coTheQuayLai = ValueNotifier<bool>(false);
  late final _TheoDoiDieuHuongQuanTri _observer;

  late final List<Widget> _danhSachManHinh;

  int? get _maQuanTri =>
      widget.maNguoiDungHienTai ??
      DieuHuongQuanTri.maQuanTriMacDinh ??
      DieuHuongNguoiDung.maNguoiDungMacDinh;

  @override
  void initState() {
    super.initState();

    _danhSachManHinh = [
      ManHinhTongQuan(key: _tongQuanKey),
      const ManHinhQuanLyTaiKhoan(),
      const ManHinhQuanLyChuDe(),
      const ManHinhQuanLyDiemCapBac(),
      const ManHinhCaiDatQuanTri(),
    ];

    DieuHuongQuanTri.maQuanTriMacDinh =
        widget.maNguoiDungHienTai ?? DieuHuongNguoiDung.maNguoiDungMacDinh;
    _observer = _TheoDoiDieuHuongQuanTri((route) {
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
    QuanLyGiaoDien.taiGiaoDien(_maQuanTri);
  }

  @override
  void dispose() {
    QuanLyGiaoDien.datLaiKhiDangXuat();
    _chiMucNotifier.dispose();
    _coTheQuayLai.dispose();
    super.dispose();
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
                valueListenable: _chiMucNotifier,
                builder: (context, chiMucHienTai, _) {
                  return Scaffold(
                    backgroundColor: const Color(0xFFF8FAFC),
                    body: IndexedStack(
                      index: chiMucHienTai,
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
                      child: NavigationBarTheme(
                        data: NavigationBarThemeData(
                          labelTextStyle: WidgetStateProperty.resolveWith((
                            states,
                          ) {
                            if (states.contains(WidgetState.selected)) {
                              return const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0A49B5),
                              );
                            }
                            return const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                              color: Color(0xFF475569),
                            );
                          }),
                        ),
                        child: NavigationBar(
                          height: 70,
                          backgroundColor: Colors.white,
                          elevation: 0,
                          indicatorColor: const Color(0xFFD6E4FF),
                          selectedIndex: chiMucHienTai,
                          onDestinationSelected: (index) {
                            _chiMucNotifier.value = index;

                            // IndexedStack giữ nguyên State của màn hình;
                            // chủ động tải lại thống kê khi quay về Trang chủ.
                            if (index == 0) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  _tongQuanKey.currentState?.taiLaiDuLieu();
                                }
                              });
                            }
                          },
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

PreferredSizeWidget buildAdminAppBar({
  required String title,
  required int maAdmin,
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
          const Icon(Icons.bolt, color: Color(0xFF0A49B5), size: 28),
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
        icon: const Icon(Icons.search, color: Color(0xFF334155)),
      ),
      Stack(
        alignment: Alignment.center,
        children: [
          Builder(
            builder: (context) => IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ManHinhQuanLyTinNhan(maAdmin: maAdmin),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: Color(0xFF334155),
              ),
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
          child: Icon(Icons.person_outline, color: Colors.white, size: 20),
        ),
      ),
    ],
  );
}
