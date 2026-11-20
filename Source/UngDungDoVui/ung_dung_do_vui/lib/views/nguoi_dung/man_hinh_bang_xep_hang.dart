import 'package:flutter/material.dart';

import 'package:ung_dung_do_vui/models/xep_hang.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/xep_hang.dart';

class ManHinhBangXepHang extends StatefulWidget {
  const ManHinhBangXepHang({super.key});

  @override
  State<ManHinhBangXepHang> createState() => _ManHinhBangXepHangState();
}

class _ManHinhBangXepHangState extends State<ManHinhBangXepHang> {
  final BangXepHangViewModel viewModel = BangXepHangViewModel();

  final Color mauXanh = const Color(0xFF287BE5);

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get mauNen =>
      _isDark ? const Color(0xFF181818) : const Color(0xFFEEEEEE);

  Color get mauThe => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get mauChu => _isDark ? Colors.white : const Color(0xFF1E293B);

  Color get mauChuPhu => _isDark ? Colors.white70 : const Color(0xFF555B66);

  // AVATAR
  Widget avatar({double size = 42}) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.person, color: Colors.white, size: size * 0.85),
    );
  }

  // DANH MỤC
  Widget taoTab(int index) {
    bool dangChon = viewModel.tabDangChon == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          viewModel.chonTab(index);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: dangChon ? mauXanh : mauThe,
          borderRadius: BorderRadius.circular(20),
          border: dangChon
              ? null
              : Border.all(color: mauXanh.withOpacity(0.25)),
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

  // NGƯỜI CHƠI TOP 3
  Widget taoNguoiTop({
    required XepHangModel nguoi,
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

          avatar(size: kichThuoc),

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
                nguoi.hang == 1
                    ? '🥇'
                    : nguoi.hang == 2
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

  // DANH SÁCH XẾP HẠNG
  Widget taoDongXepHang(XepHangModel nguoi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: mauThe,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.2 : 0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            '#${nguoi.hang}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: mauChu,
            ),
          ),

          const SizedBox(width: 9),

          avatar(size: 28),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              nguoi.ten,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: mauChu,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),

          Text(
            '${nguoi.diem}',
            style: TextStyle(fontSize: 16, color: mauChuPhu),
          ),

          const SizedBox(width: 8),

          const Icon(Icons.star, color: Colors.orange, size: 25),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mauNen,
      body: SafeArea(
        child: Column(
          children: [
            // TIÊU ĐỀ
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

            // DANH MỤC
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  viewModel.danhMuc.length,
                  (index) => taoTab(index),
                ),
              ),
            ),

            // TOP 3
            SizedBox(
              height: 285,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    taoNguoiTop(
                      nguoi: viewModel.top3[1],
                      kichThuoc: 48,
                      mauBuc: const Color(0xFFC6C5C5),
                      chieuCaoBuc: 65,
                    ),

                    taoNguoiTop(
                      nguoi: viewModel.top3[0],
                      kichThuoc: 72,
                      mauBuc: mauXanh,
                      chieuCaoBuc: 95,
                    ),

                    taoNguoiTop(
                      nguoi: viewModel.top3[2],
                      kichThuoc: 38,
                      mauBuc: const Color(0xFFDCC89B),
                      chieuCaoBuc: 46,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 39),

            // DANH SÁCH NGƯỜI CHƠI
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: viewModel.danhSachXepHang.length,
                itemBuilder: (context, index) {
                  return taoDongXepHang(viewModel.danhSachXepHang[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
