import 'package:flutter/material.dart';

class QuanLyDiemDanh {
  // Khởi tạo từ 0 điểm và chuỗi 0 ngày (bắt đầu từ Ngày 1, không nhảy vào giữa)
  static final ValueNotifier<int> tongDiemNotifier = ValueNotifier<int>(0);
  static final ValueNotifier<int> chuoiNgayNotifier = ValueNotifier<int>(0);
  static final ValueNotifier<int> capNhatNotifier = ValueNotifier<int>(0);

  // Điểm điểm danh mỗi ngày là 1 điểm; riêng Ngày 5 liên tiếp được X2 = 2 điểm
  static final List<int> diemThuong7Ngay = [1, 1, 1, 1, 2, 1, 1];
  static final List<bool> trangThai7Ngay = [
    false,
    false,
    false,
    false,
    false,
    false,
    false,
  ];

  static int ngayHomNayIndex = 0;
  static DateTime? _ngayDiemDanhGanNhat;

  static int get tongDiem => tongDiemNotifier.value;
  static int get chuoiNgay => chuoiNgayNotifier.value;

  static int get tuanHienTai => (chuoiNgayNotifier.value ~/ 7) + 1;

  static bool get daDiemDanhHomNay {
    if (_ngayDiemDanhGanNhat == null) return false;
    final now = DateTime.now();
    return _ngayDiemDanhGanNhat!.year == now.year &&
        _ngayDiemDanhGanNhat!.month == now.month &&
        _ngayDiemDanhGanNhat!.day == now.day;
  }

  static int get diemHomNay => diemThuong7Ngay[ngayHomNayIndex];

  static void _kiemTraQuaNgayMoi() {
    if (_ngayDiemDanhGanNhat == null) return;
    final now = DateTime.now();
    final homNay = DateTime(now.year, now.month, now.day);
    final lanCuoi = DateTime(
      _ngayDiemDanhGanNhat!.year,
      _ngayDiemDanhGanNhat!.month,
      _ngayDiemDanhGanNhat!.day,
    );
    final int chenhLechNgay = homNay.difference(lanCuoi).inDays;

    // Bỏ lỡ quá 1 ngày -> mất chuỗi, quay lại Ngày 1
    if (chenhLechNgay > 1) {
      chuoiNgayNotifier.value = 0;
      ngayHomNayIndex = 0;
      for (int i = 0; i < trangThai7Ngay.length; i++) {
        trangThai7Ngay[i] = false;
      }
      _ngayDiemDanhGanNhat = null;
      capNhatNotifier.value++;
    } else if (chenhLechNgay == 1 &&
        trangThai7Ngay.every((daNhan) => daNhan)) {
      // Hoàn thành đủ 7 ngày và sang ngày mới -> reset chu kỳ 7 ngày mới nhưng giữ chuỗi cộng dồn
      ngayHomNayIndex = 0;
      for (int i = 0; i < trangThai7Ngay.length; i++) {
        trangThai7Ngay[i] = false;
      }
      capNhatNotifier.value++;
    }
  }

  static void congDiem(int diem) {
    if (diem > 0) {
      tongDiemNotifier.value += diem;
      capNhatNotifier.value++;
    }
  }

  static int diemDanhHomNay() {
    _kiemTraQuaNgayMoi();
    if (daDiemDanhHomNay) return 0;

    final int diemNhanDuoc = diemThuong7Ngay[ngayHomNayIndex];
    trangThai7Ngay[ngayHomNayIndex] = true;
    _ngayDiemDanhGanNhat = DateTime.now();

    chuoiNgayNotifier.value += 1;
    tongDiemNotifier.value += diemNhanDuoc;

    if (ngayHomNayIndex < 6) {
      ngayHomNayIndex += 1;
    }

    capNhatNotifier.value++;
    return diemNhanDuoc;
  }
}

/// Thẻ Điểm Danh 7 Ngày trên Trang chủ (giữ nguyên giao diện mẫu)
class TheDiemDanh7Ngay extends StatelessWidget {
  final VoidCallback? onMoManHinhDiemDanh;

  const TheDiemDanh7Ngay({
    super.key,
    this.onMoManHinhDiemDanh,
  });

  void _xuLyDiemDanh(BuildContext context) {
    if (QuanLyDiemDanh.daDiemDanhHomNay) {
      if (onMoManHinhDiemDanh != null) {
        onMoManHinhDiemDanh!();
      }
      return;
    }

    final int diemCong = QuanLyDiemDanh.diemDanhHomNay();
    if (diemCong > 0) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Điểm danh thành công! Chuỗi ${QuanLyDiemDanh.chuoiNgay} ngày (+$diemCong điểm).',
          ),
          backgroundColor: const Color(0xFF16A34A),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: QuanLyDiemDanh.capNhatNotifier,
      builder: (context, _, _) {
        final bool daDiemDanh = QuanLyDiemDanh.daDiemDanhHomNay;
        final int chuoiNgay = QuanLyDiemDanh.chuoiNgay;
        final int diemHomNay = QuanLyDiemDanh.diemHomNay;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: onMoManHinhDiemDanh,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.event_note_rounded,
                        color: Color(0xFFB45309),
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Điểm Danh 7 Ngày',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFBBF7D0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Chuỗi $chuoiNgay ngày',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(7, (index) {
                  final bool daNhan = QuanLyDiemDanh.trangThai7Ngay[index];
                  final bool laHomNay =
                      (index == QuanLyDiemDanh.ngayHomNayIndex && !daDiemDanh);
                  final bool laHopQua = (index == 6);
                  final int diem = QuanLyDiemDanh.diemThuong7Ngay[index];

                  Color bgColor = const Color(0xFFF1F5F9);
                  Border? border;
                  Color topTextColor = const Color(0xFF64748B);
                  Color bottomTextColor = const Color(0xFF64748B);
                  String topLabel = 'N.${index + 1}';
                  String bottomLabel = laHopQua ? 'Hộp\nquà' : '+$diem';

                  if (daNhan) {
                    bgColor = const Color(0xFFD1FAE5);
                    topTextColor = const Color(0xFF065F46);
                    bottomTextColor = const Color(0xFF065F46);
                  } else if (laHomNay) {
                    bgColor = const Color(0xFFEDE9FE);
                    border = Border.all(
                      color: const Color(0xFF4F46E5),
                      width: 1.8,
                    );
                    topLabel = 'Hôm\nnay';
                    topTextColor = const Color(0xFF4338CA);
                    bottomTextColor = const Color(0xFF4338CA);
                  } else if (laHopQua) {
                    bgColor = const Color(0xFFFFEDD5);
                    topTextColor = const Color(0xFFD97706);
                    bottomTextColor = const Color(0xFFB45309);
                  }

                  Widget centerIcon;
                  if (daNhan) {
                    centerIcon = Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Color(0xFF14532D),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    );
                  } else if (laHomNay) {
                    centerIcon = Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4338CA),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    );
                  } else if (laHopQua) {
                    centerIcon = Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    );
                  } else {
                    centerIcon = const SizedBox(
                      width: 22,
                      height: 22,
                      child: Icon(
                        Icons.lock_outline_rounded,
                        color: Color(0xFF94A3B8),
                        size: 16,
                      ),
                    );
                  }

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index < 6 ? 4 : 0),
                      child: Container(
                        height: 82,
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(10),
                          border: border,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              topLabel,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9.5,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                color: topTextColor,
                              ),
                            ),
                            centerIcon,
                            Text(
                              bottomLabel,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9.5,
                                height: 1.1,
                                fontWeight: FontWeight.w800,
                                color: bottomTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => _xuLyDiemDanh(context),
                  icon: Icon(
                    daDiemDanh
                        ? Icons.check_circle_rounded
                        : Icons.event_available_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      daDiemDanh
                          ? 'Đã Điểm Danh Hôm Nay'
                          : 'Điểm Danh Nhận +$diemHomNay Điểm',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: daDiemDanh
                        ? const Color(0xFF64748B)
                        : const Color(0xFF1D4ED8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Màn hình Điểm danh chi tiết (thiết kế đúng theo ảnh mẫu)
class ManHinhDiemDanh extends StatelessWidget {
  const ManHinhDiemDanh({super.key});

  void _xuLyDiemDanh(BuildContext context) {
    if (QuanLyDiemDanh.daDiemDanhHomNay) return;

    final int diemCong = QuanLyDiemDanh.diemDanhHomNay();
    if (diemCong > 0) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Điểm danh thành công! Chuỗi ${QuanLyDiemDanh.chuoiNgay} ngày (+$diemCong điểm).',
          ),
          backgroundColor: const Color(0xFF16A34A),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF0F172A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            'Trang chủ',
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: QuanLyDiemDanh.capNhatNotifier,
        builder: (context, _, _) {
          final int chuoiNgay = QuanLyDiemDanh.chuoiNgay;
          final int tuan = QuanLyDiemDanh.tuanHienTai;
          final bool daDiemDanh = QuanLyDiemDanh.daDiemDanhHomNay;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              children: [
                // 1. Thẻ xanh dương: ĐANG DUY TRÌ PHONG ĐỘ - Chuỗi X Ngày!
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2575E6),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1D4ED8).withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 72,
                            height: 76,
                            child: Stack(
                              alignment: Alignment.center,
                              children: const [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  color: Color(0xFFF59E0B),
                                  size: 74,
                                ),
                                Positioned(
                                  bottom: 10,
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    color: Color(0xFFEF4444),
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ĐANG DUY TRÌ PHONG ĐỘ',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFDBEAFE),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Chuỗi $chuoiNgay Ngày!',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    height: 1.15,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Đừng bỏ lỡ hôm nay để nhận gấp đôi điểm thưởng!!',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.3,
                                    color: Color(0xFFE0F2FE),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Center(
                        child: Text(
                          'Đăng nhập liên tiếp 5 ngày nhận ngay X2 điểm',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 2. Thẻ trắng: Lộ trình tuần này + 7 ô ngày + Nút điểm danh
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            color: Color(0xFF2563EB),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Lộ trình tuần này',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0E7FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Tuần $tuan',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Hàng 1: Ngày 1 -> Ngày 4
                      Row(
                        children: List.generate(4, (i) {
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i < 3 ? 8 : 0),
                              child: _buildDayCard(
                                index: i,
                                daDiemDanhHomNay: daDiemDanh,
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 10),

                      // Hàng 2: Ô rộng Ngày 5 (Đặc biệt X2 = +2đ) + Ngày 6 + Ngày 7
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildSpecialDay5Card(
                              daDiemDanhHomNay: daDiemDanh,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: _buildDayCard(
                              index: 5,
                              daDiemDanhHomNay: daDiemDanh,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 1,
                            child: _buildDayCard(
                              index: 6,
                              daDiemDanhHomNay: daDiemDanh,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Nút Điểm danh nhận quà ngay
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed:
                              daDiemDanh ? null : () => _xuLyDiemDanh(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2575E6),
                            disabledBackgroundColor: const Color(0xFFCBD5E1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(23),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            daDiemDanh
                                ? 'Đã điểm danh hôm nay'
                                : 'Điểm danh nhận quà ngay',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: daDiemDanh
                                  ? const Color(0xFF475569)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDayCard({
    required int index,
    required bool daDiemDanhHomNay,
  }) {
    final bool daNhan = QuanLyDiemDanh.trangThai7Ngay[index];
    final bool laHomNay =
        (index == QuanLyDiemDanh.ngayHomNayIndex && !daDiemDanhHomNay);
    final int diem = QuanLyDiemDanh.diemThuong7Ngay[index];

    Color bgColor = const Color(0xFFEFF6FF);
    Border? border;

    if (daNhan) {
      bgColor = const Color(0xFFECFDF5);
    } else if (laHomNay) {
      bgColor = const Color(0xFFEDE9FE);
      border = Border.all(color: const Color(0xFF4F46E5), width: 1.6);
    }

    Widget statusCircle;
    if (daNhan) {
      statusCircle = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Color(0xFF14532D),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 18,
        ),
      );
    } else if (laHomNay) {
      statusCircle = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Color(0xFF4F46E5),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.star_rounded,
          color: Colors.white,
          size: 18,
        ),
      );
    } else {
      statusCircle = Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Color(0xFFE2E8F0),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.lock_outline_rounded,
          color: Color(0xFF64748B),
          size: 15,
        ),
      );
    }

    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: border,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            laHomNay ? 'Hôm nay' : 'Ngày ${index + 1}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: laHomNay
                  ? const Color(0xFF4338CA)
                  : const Color(0xFF1E293B),
            ),
          ),
          statusCircle,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '+$diem',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFF59E0B),
                size: 13,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialDay5Card({required bool daDiemDanhHomNay}) {
    const int index = 4;
    final bool daNhan = QuanLyDiemDanh.trangThai7Ngay[index];
    final bool laHomNay =
        (index == QuanLyDiemDanh.ngayHomNayIndex && !daDiemDanhHomNay);
    final int diem = QuanLyDiemDanh.diemThuong7Ngay[index];

    Color bgColor = const Color(0xFFEFF6FF);
    Border? border;

    if (daNhan) {
      bgColor = const Color(0xFFECFDF5);
    } else if (laHomNay) {
      bgColor = const Color(0xFFEDE9FE);
      border = Border.all(color: const Color(0xFF4F46E5), width: 1.6);
    }

    Widget statusCircle;
    if (daNhan) {
      statusCircle = Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFF14532D),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 20,
        ),
      );
    } else if (laHomNay) {
      statusCircle = Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFF4F46E5),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.star_rounded,
          color: Colors.white,
          size: 20,
        ),
      );
    } else {
      statusCircle = Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFFFEF3C7),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.card_giftcard_rounded,
          color: Color(0xFFD97706),
          size: 18,
        ),
      );
    }

    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: border,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  laHomNay ? 'Đặc biệt\nhôm nay' : 'Đặc biệt\nNgày 5 (X2)',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: laHomNay
                        ? const Color(0xFF4338CA)
                        : const Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '+$diem',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFF59E0B),
                      size: 13,
                    ),
                  ],
                ),
              ],
            ),
          ),
          statusCircle,
        ],
      ),
    );
  }
}