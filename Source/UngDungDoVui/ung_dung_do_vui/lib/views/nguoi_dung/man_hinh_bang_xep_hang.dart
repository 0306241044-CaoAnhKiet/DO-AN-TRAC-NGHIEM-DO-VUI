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
  final Color mauNen = const Color(0xFFEEEEEE);

  @override
  void initState() {
    super.initState();
    _taiDuLieuBanDau();
  }

  Future<void> _taiDuLieuBanDau() async {
    setState(() => viewModel.dangTai = true);
    await viewModel.khoiTao();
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
          color: dangChon ? mauXanh : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: dangChon
              ? null
              : Border.all(color: mauXanh.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          viewModel.danhMuc[index],
          style: TextStyle(
            fontSize: 15,
            color: dangChon ? Colors.white : mauXanh,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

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
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          avatar(size: kichThuoc, anhDaiDien: nguoi.anhDaiDien),
          const SizedBox(height: 4),
          Text(
            nguoi.ten,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${nguoi.diem}',
                style: const TextStyle(fontSize: 16, color: Color(0xFF555B66)),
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

  Widget taoDongXepHang(XepHangModel nguoi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            '#${nguoi.hang}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 9),
          avatar(size: 28, anhDaiDien: nguoi.anhDaiDien),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              nguoi.ten,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${nguoi.diem}',
            style: const TextStyle(fontSize: 16, color: Color(0xFF555B66)),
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
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: const Center(
                child: Text(
                  'Bảng Xếp Hạng',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (viewModel.danhMuc.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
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
                            fontSize: 16, color: Colors.redAccent),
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
            else if (viewModel.top3.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'Chưa có dữ liệu trong SQL Server',
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ),
              )
            else ...[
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
                      if (viewModel.top3.length > 1)
                        taoNguoiTop(
                          nguoi: viewModel.top3[1],
                          kichThuoc: 48,
                          mauBuc: const Color(0xFFC6C5C5),
                          chieuCaoBuc: 65,
                        )
                      else
                        const Expanded(child: SizedBox()),
                      taoNguoiTop(
                        nguoi: viewModel.top3[0],
                        kichThuoc: 72,
                        mauBuc: mauXanh,
                        chieuCaoBuc: 95,
                      ),
                      if (viewModel.top3.length > 2)
                        taoNguoiTop(
                          nguoi: viewModel.top3[2],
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
              const SizedBox(height: 39),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    await viewModel.taiBangXepHang();
                    if (mounted) setState(() {});
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: viewModel.danhSachXepHang.length,
                    itemBuilder: (context, index) {
                      return taoDongXepHang(viewModel.danhSachXepHang[index]);
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}