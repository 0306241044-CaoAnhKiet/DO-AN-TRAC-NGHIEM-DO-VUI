import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/models/xep_hang.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/xep_hang.dart';

import 'sang_toi.dart';

class ManHinhBangXepHang extends StatefulWidget {
  final int? maNguoiDungHienTai;

  const ManHinhBangXepHang({super.key, this.maNguoiDungHienTai});

  @override
  State<ManHinhBangXepHang> createState() => _ManHinhBangXepHangState();
}

class _ManHinhBangXepHangState extends State<ManHinhBangXepHang> {
  final BangXepHangViewModel viewModel = BangXepHangViewModel();

  final Color mauXanh = const Color(0xFF287BE5);

  bool get _isDark => appThemeNotifier.value == ThemeMode.dark;

  Color get mauNen =>
      _isDark ? const Color(0xFF181818) : const Color(0xFFEEEEEE);

  Color get mauThe => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get mauChu => _isDark ? Colors.white : const Color(0xFF1E293B);

  Color get mauChuPhu => _isDark ? Colors.white70 : const Color(0xFF555B66);

  @override
  void initState() {
    super.initState();
    _taiDuLieuBanDau();
  }

  Future<void> _taiDuLieuBanDau() async {
    setState(() => viewModel.dangTai = true);

    await viewModel.khoiTao(maNguoiDung: widget.maNguoiDungHienTai);

    debugPrint('ID_DANG_NHAP: ${viewModel.maNguoiDungHienTai}');
    debugPrint(
      'ID_BXH: ${viewModel.danhSachXepHang.map((e) => '${e.ten}:${e.maNguoiDung}').toList()}',
    );

    if (mounted) {
      setState(() {});
    }
  }

  Widget avatar({double size = 42, String? anhDaiDien}) {
    final coAnh = anhDaiDien != null && anhDaiDien.trim().isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
        image: coAnh
            ? DecorationImage(
                image: NetworkImage(anhDaiDien),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: coAnh
          ? null
          : Icon(Icons.person, color: Colors.white, size: size * 0.85),
    );
  }

  Widget taoTab(int index) {
    final bool dangChon = viewModel.tabDangChon == index;

    return GestureDetector(
      onTap: () async {
        if (viewModel.tabDangChon == index || viewModel.dangTai) return;

        setState(() => viewModel.dangTai = true);

        await viewModel.chonTab(index);

        if (mounted) {
          setState(() {});
        }
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: dangChon ? mauXanh : mauThe,
          borderRadius: BorderRadius.circular(20),
          border: dangChon
              ? null
              : Border.all(color: mauXanh.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isDark ? 0.2 : 0.12),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          viewModel.danhMuc[index],
          style: TextStyle(
            fontSize: 15,
            color: dangChon ? Colors.white : mauChu,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget taoNguoiTop({
    required XepHangModel nguoi,
    required int viTriBuc,
    required double kichThuoc,
    required Color mauBuc,
    required double chieuCaoBuc,
  }) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '#${nguoi.hang}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: mauChu,
            ),
          ),
          const SizedBox(height: 5),
          avatar(size: kichThuoc, anhDaiDien: nguoi.anhDaiDien),
          const SizedBox(height: 4),
          Text(
            nguoi.ten,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: mauChu,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${nguoi.diem}',
                style: TextStyle(fontSize: 16, color: mauChuPhu),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.star, color: Colors.orange, size: 27),
            ],
          ),
          Container(
            height: chieuCaoBuc,
            width: double.infinity,
            decoration: BoxDecoration(
              color: mauBuc,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(13),
              ),
            ),
            child: Center(
              child: Text(
                viTriBuc == 1
                    ? '🥇'
                    : viTriBuc == 2
                    ? '🥈'
                    : '🥉',
                style: const TextStyle(fontSize: 30),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget taoDongXepHang(XepHangModel nguoi) {
    final bool laBanThanTuHang4 =
        viewModel.maNguoiDungHienTai != null &&
        nguoi.hang >= 4 &&
        nguoi.maNguoiDung == viewModel.maNguoiDungHienTai;

    final mauNenDong = laBanThanTuHang4
        ? (_isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE0E0E0))
        : mauThe;

    final mauVien = laBanThanTuHang4
        ? (_isDark ? Colors.grey.shade600 : Colors.grey.shade400)
        : Colors.transparent;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: mauNenDong,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: mauVien, width: laBanThanTuHang4 ? 1.2 : 0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.2 : 0.12),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 46),
            child: Text(
              '#${nguoi.hang}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: mauChu,
              ),
            ),
          ),
          const SizedBox(width: 6),
          avatar(size: 28, anhDaiDien: nguoi.anhDaiDien),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              nguoi.ten,
              style: TextStyle(
                fontSize: 16,
                fontWeight: laBanThanTuHang4
                    ? FontWeight.bold
                    : FontWeight.w500,
                color: mauChu,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${nguoi.diem}',
            style: TextStyle(
              fontSize: 16,
              color: mauChuPhu,
              fontWeight: laBanThanTuHang4
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.star, color: Colors.orange, size: 25),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        return Scaffold(
          backgroundColor: mauNen,
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: mauThe,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'Bảng Xếp Hạng',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: mauChu,
                      ),
                    ),
                  ),
                ),
                if (viewModel.danhMuc.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 20,
                    ),
                    child: Row(
                      children: List.generate(
                        viewModel.danhMuc.length,
                        (index) => taoTab(index),
                      ),
                    ),
                  ),
                if (viewModel.dangTai)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (viewModel.thongBaoLoi != null)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            viewModel.thongBaoLoi!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.redAccent,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _taiDuLieuBanDau,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (viewModel.danhSachXepHang.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        'Chưa có dữ liệu trong SQL Server',
                        style: TextStyle(fontSize: 16, color: mauChuPhu),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await viewModel.taiBangXepHang();
                        if (mounted) setState(() {});
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 9, 14, 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (viewModel.top3.length > 1)
                                    taoNguoiTop(
                                      nguoi: viewModel.top3[1],
                                      viTriBuc: 2,
                                      kichThuoc: 48,
                                      mauBuc: const Color(0xFFC6C5C5),
                                      chieuCaoBuc: 65,
                                    )
                                  else
                                    const Expanded(child: SizedBox()),
                                  taoNguoiTop(
                                    nguoi: viewModel.top3[0],
                                    viTriBuc: 1,
                                    kichThuoc: 72,
                                    mauBuc: mauXanh,
                                    chieuCaoBuc: 95,
                                  ),
                                  if (viewModel.top3.length > 2)
                                    taoNguoiTop(
                                      nguoi: viewModel.top3[2],
                                      viTriBuc: 3,
                                      kichThuoc: 38,
                                      mauBuc: const Color(0xFFDCC89B),
                                      chieuCaoBuc: 46,
                                    )
                                  else
                                    const Expanded(child: SizedBox()),
                                ],
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                              child: Text(
                                'Tất cả xếp hạng (${viewModel.danhSachXepHang.length})',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: mauChuPhu,
                                ),
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return taoDongXepHang(
                                    viewModel.danhSachXepHang[index + 3],
                                  );
                                },
                                childCount: viewModel.danhSachXepHang.length > 3
                                    ? viewModel.danhSachXepHang.length - 3
                                    : 0,
                              ),
                            ),
                          ),
                        ],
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
