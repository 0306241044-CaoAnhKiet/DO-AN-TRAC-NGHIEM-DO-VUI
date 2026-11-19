import 'package:flutter/material.dart';
import '../../viewmodels/nguoi_dung/diem_danh_viewmodel.dart';
import '../../viewmodels/nguoi_dung/kham_pha_viewmodel.dart';
import '../../viewmodels/nguoi_dung/lam_bai_viewmodel.dart';
import 'man_hinh_ket_qua.dart';

class ManHinhLamBai extends StatelessWidget {
  const ManHinhLamBai({super.key});

  Future<bool> _hienHopThoaiXacNhanThoat(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ketQua = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF303030) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFF59E0B),
              size: 28,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Bạn muốn thoát?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Nếu thoát ngay bây giờ, tiến trình và kết quả bài làm hiện tại sẽ không được lưu.',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : const Color(0xFF475569),
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFF1D6CE0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Tiếp tục',
                    style: TextStyle(
                      color: Color(0xFF1D6CE0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Thoát',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return ketQua ?? false;
  }

  Future<void> _xuLyThoatBaiThi(BuildContext context) async {
    final dongYThoat = await _hienHopThoaiXacNhanThoat(context);
    if (dongYThoat && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  void _xuLyNopBai(BuildContext context, LamBaiViewModel vm) {
    final ketQua = vm.nopBai();
    DiemDanhViewModel.instance.congDiemSauKhiThi(ketQua.tongDiem);
    KhamPhaViewModel.instance.ghiNhanThanhTich(
      tenChuDe: vm.tenBoDe,
      diemDatDuoc: ketQua.tongDiem,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ManHinhKetQua(ketQua: ketQua)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = LamBaiViewModel.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final mauNen = isDark ? const Color(0xFF181818) : const Color(0xFFF2F4F8);
    final mauThe = isDark ? const Color(0xFF292929) : Colors.white;
    final mauChu = isDark ? Colors.white : const Color(0xFF1E293B);
    final mauChuPhu = isDark ? Colors.white70 : const Color(0xFF475569);
    final mauVien = isDark ? const Color(0xFF484848) : const Color(0xFFCBD5E1);

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final cauHoi = vm.cauHienTai;
        final tongSoCau = vm.danhSachCauHoi.length;
        final tienDo = (vm.chiSoCauHienTai + 1) / tongSoCau;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            await _xuLyThoatBaiThi(context);
          },
          child: Scaffold(
            backgroundColor: mauNen,
            appBar: AppBar(
              backgroundColor: mauThe,
              elevation: 0.5,
              centerTitle: true,
              leading: IconButton(
                icon: Icon(Icons.close, color: mauChu),
                onPressed: () => _xuLyThoatBaiThi(context),
              ),
              title: Text(
                vm.tenBoDe,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: mauChu,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: tienDo,
                              minHeight: 10,
                              backgroundColor: isDark
                                  ? Colors.grey.shade700
                                  : Colors.grey.shade300,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF1D6CE0),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${vm.chiSoCauHienTai + 1}/$tongSoCau',
                          style: TextStyle(
                            color: mauChu,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            vm.thoiGianHienThi,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            final goiY = vm.suDungGoiY();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  goiY ?? 'Bạn đã dùng hết lượt gợi ý!',
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D6CE0),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${vm.soLanDungGoiY}/${vm.toiDaGoiY}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: mauThe,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: mauVien),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              'Câu ${vm.chiSoCauHienTai + 1}: ${cauHoi.noiDung}',
                              style: TextStyle(
                                color: mauChu,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                height: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF59451C)
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 14,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '+${cauHoi.diemThuong}',
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Colors.grey)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'Chọn đáp án',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: mauChu,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...cauHoi.danhSachDapAn.map((dapAn) {
                      final daTraLoi = vm.daTraLoiCauHienTai;
                      final laDaChon = vm.maDapAnDaChonHienTai == dapAn.maDapAn;
                      final laDapAnDung = cauHoi.maDapAnDung == dapAn.maDapAn;

                      Color mauDapAn = mauThe;
                      Color mauChuDapAn = mauChu;
                      String? nhanPhu;

                      if (daTraLoi) {
                        if (laDapAnDung) {
                          mauDapAn = isDark
                              ? const Color(0xFF14532D)
                              : const Color(0xFF86EFAC);
                          mauChuDapAn = isDark ? Colors.white : Colors.black87;
                          nhanPhu = 'Đáp án đúng';
                        } else if (laDaChon && !laDapAnDung) {
                          mauDapAn = isDark
                              ? const Color(0xFF7F1D1D)
                              : const Color(0xFFF87171);
                          mauChuDapAn = isDark ? Colors.white : Colors.black87;
                          nhanPhu = 'Đã chọn';
                        }
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => vm.chonDapAn(dapAn.maDapAn),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: mauDapAn,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: daTraLoi && (laDapAnDung || laDaChon)
                                    ? mauDapAn
                                    : mauVien,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: isDark
                                      ? const Color(0xFF484848)
                                      : Colors.white.withValues(alpha: 0.85),
                                  child: Text(
                                    dapAn.maDapAn,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: mauChuDapAn,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    dapAn.noiDung,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: mauChuDapAn,
                                    ),
                                  ),
                                ),
                                if (nhanPhu != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? const Color(0xFF303030)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      nhanPhu,
                                      style: TextStyle(
                                        color: mauChu,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Container(
                color: mauNen,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            final conCau = vm.sangCauTiepTheo();
                            if (!conCau) {
                              _xuLyNopBai(context, vm);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D6CE0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Text(
                            'Câu tiếp theo >>',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _xuLyNopBai(context, vm),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'NỘP BÀI',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
