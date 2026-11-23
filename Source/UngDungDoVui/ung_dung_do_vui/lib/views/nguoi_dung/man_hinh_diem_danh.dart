import 'package:flutter/material.dart';
import '../../viewmodels/nguoi_dung/diem_danh_viewmodel.dart';
import 'sang_toi.dart';

class ManHinhDiemDanh extends StatelessWidget {
  const ManHinhDiemDanh({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = DiemDanhViewModel.instance;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        final isDark = themeMode == ThemeMode.dark;

        final mauNen = isDark
            ? const Color(0xFF181818)
            : const Color(0xFFF2F4F8);
        final mauThe = isDark ? const Color(0xFF292929) : Colors.white;
        final mauChu = isDark ? Colors.white : const Color(0xFF1E293B);
        final mauChuPhu = isDark ? Colors.white70 : Colors.black87;

        return ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final daDiemDanh = vm.daDiemDanhHomNay;

            return Scaffold(
              backgroundColor: mauNen,
              appBar: AppBar(
                backgroundColor: mauThe,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, color: mauChu),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  'Trang chủ',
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
                      // THẺ CHUỖI ĐIỂM DANH
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF2563EB,
                              ).withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: Color(0xFFFF6B6B),
                                    size: 48,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'ĐANG DUY TRÌ PHONG ĐỘ',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Chuỗi ${vm.nguoiDung.chuoiNgay} Ngày!',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Nếu bỏ lỡ 1 ngày chuỗi sẽ đếm lại từ đầu. Ngày đặc biệt nhận X2 điểm!',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Đăng nhập liên tiếp 5 ngày nhận ngay X2 điểm (+2 điểm)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // LỘ TRÌNH ĐIỂM DANH
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: mauThe,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.18 : 0.05,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      color: Color(0xFF2563EB),
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Lộ trình tuần này',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: mauChu,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF30365A)
                                        : const Color(0xFFE0E7FF),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Tuần 1',
                                    style: TextStyle(
                                      color: Color(0xFF818CF8),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: vm.danhSach7Ngay.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    childAspectRatio: 0.78,
                                  ),
                              itemBuilder: (context, index) {
                                final item = vm.danhSach7Ngay[index];
                                final laHomNay = index == vm.chiSoHomNay;

                                return Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: item.laNgayDacBiet
                                        ? (isDark
                                              ? const Color(0xFF493B20)
                                              : const Color(0xFFFEF3C7))
                                        : (isDark
                                              ? const Color(0xFF26364A)
                                              : const Color(0xFFEFF6FF)),
                                    borderRadius: BorderRadius.circular(14),
                                    border: laHomNay
                                        ? Border.all(
                                            color: const Color(0xFF2563EB),
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item.laNgayDacBiet
                                            ? 'Đặc biệt\n(X2)'
                                            : item.nhanHienThi,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: item.laNgayDacBiet
                                              ? const Color(0xFFFBBF24)
                                              : mauChu,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Icon(
                                        item.daDiemDanh
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: item.daDiemDanh
                                            ? const Color(0xFF22C55E)
                                            : mauChuPhu,
                                        size: 22,
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '+${item.diemThucNhan}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: item.laNgayDacBiet
                                                  ? const Color(0xFFFBBF24)
                                                  : mauChu,
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.star_rounded,
                                            color: Colors.amber,
                                            size: 15,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 20),

                            // NÚT ĐIỂM DANH
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: daDiemDanh || vm.dangXuLy
                                    ? null
                                    : () async {
                                        final msg = await vm.diemDanhChiTiet();

                                        if (!context.mounted) return;

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1D6CE0),
                                  disabledBackgroundColor: Colors.grey.shade600,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    vm.dangXuLy
                                        ? 'Đang xử lý...'
                                        : daDiemDanh
                                        ? 'Đã điểm danh hôm nay (Quay lại ngày mai)'
                                        : 'Điểm danh nhận quà ngay (+${vm.thongTinHomNay.diemThucNhan} điểm)',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
