import 'package:flutter/material.dart';
import '../../viewmodels/nguoi_dung/chu_de_viewmodel.dart';
import 'man_hinh_diem_danh.dart';
import 'man_hinh_lam_bai.dart';

class ManHinhTrangChu extends StatefulWidget {
  final void Function({String? tenChuDe})? onChuyenTabKhamPha;

  const ManHinhTrangChu({
    super.key,
    this.onChuyenTabKhamPha,
  });

  @override
  State<ManHinhTrangChu> createState() => _ManHinhTrangChuState();
}

class _ManHinhTrangChuState extends State<ManHinhTrangChu> {
  final ChuDeViewModel _chuDeVM = ChuDeViewModel.instance;

  void _moManHinhDiemDanh() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ManHinhDiemDanh()),
    );
  }

  void _vaoThiDauTruong() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ManHinhLamBai(
          maChuDe: 'Đấu Trường Trí Tuệ',
          tieuDeHienThi: 'Đấu Trường Trí Tuệ',
        ),
      ),
    );
  }

  Widget _layHinhMinhHoaChuDe(String maChuDe) {
    switch (maChuDe) {
      case 'Âm nhạc':
        return CustomPaint(
          size: const Size(90, 56),
          painter: _MusicNoteZzzPainter(),
        );
      case 'Thiên nhiên':
        return CustomPaint(
          size: const Size(80, 56),
          painter: _NatureTreePainter(),
        );
      case 'Ẩm thực':
        return CustomPaint(
          size: const Size(86, 58),
          painter: _FoodBowlPainter(),
        );
      case 'Động vật':
      default:
        return const Text(
          'ZOO',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Color(0xFFEF4444),
            letterSpacing: 1.5,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 36,
              width: double.infinity,
              color: Colors.white,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildUserProfileCard(),
                    const SizedBox(height: 14),
                    TheDiemDanh7Ngay(
                      onMoManHinhDiemDanh: _moManHinhDiemDanh,
                    ),
                    const SizedBox(height: 16),
                    _buildArenaBanner(),
                    const SizedBox(height: 18),
                    _buildTopicSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfileCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nguyễn Văn A',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Bậc Hạng Vàng',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _moManHinhDiemDanh,
                  child: ValueListenableBuilder<int>(
                    valueListenable: QuanLyDiemDanh.chuoiNgayNotifier,
                    builder: (context, chuoiNgay, _) {
                      return _buildStatPill(
                        icon: Icons.favorite_rounded,
                        iconColor: const Color(0xFFF43F5E),
                        title: 'Chuỗi',
                        value: '$chuoiNgay ngày',
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatPill(
                  icon: Icons.leaderboard_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  title: 'Xếp Hạng',
                  value: '12,450',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: _moManHinhDiemDanh,
                  child: ValueListenableBuilder<int>(
                    valueListenable: QuanLyDiemDanh.tongDiemNotifier,
                    builder: (context, tongDiem, _) {
                      return _buildStatPill(
                        icon: Icons.star_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        title: 'Tổng Điểm',
                        value: '$tongDiem',
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF7DD3FC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 5),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArenaBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2575E6), Color(0xFF1D63D8)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 3.5,
                            backgroundColor: Color(0xFF4ADE80),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'THỬ THÁCH HÔM NAY',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Đấu Trường Trí Tuệ',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Chinh phục câu hỏi xoắn não, nhân đôi điểm thưởng và dành về bậc xếp hạng cao nhất của riêng bạn !!',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFE0F2FE),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 84,
                height: 104,
                child: CustomPaint(
                  painter: _HeadChipPainter(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _vaoThiDauTruong,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(23),
                ),
                elevation: 2,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Color(0xFFF59E0B),
                      size: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'VÀO THI NGAY',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicSection() {
    return ListenableBuilder(
      listenable: _chuDeVM,
      builder: (context, _) {
        final danhSachChuDe = _chuDeVM.danhSachChuDe;
        final int soLuongChuDe = _chuDeVM.tongSoChuDe;

        return Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.grid_view_rounded,
                  color: Color(0xFF2563EB),
                  size: 22,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Chủ đề',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => widget.onChuyenTabKhamPha?.call(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBFDBFE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '$soLuongChuDe loại',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.12,
              children: danhSachChuDe.map((chuDe) {
                return _buildTopicCard(
                  maChuDe: chuDe.maChuDe,
                  tieuDe: chuDe.maChuDe,
                  illustration: _layHinhMinhHoaChuDe(chuDe.maChuDe),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopicCard({
    required String maChuDe,
    required String tieuDe,
    required Widget illustration,
  }) {
    return GestureDetector(
      onTap: () {
        if (widget.onChuyenTabKhamPha != null) {
          widget.onChuyenTabKhamPha!(tenChuDe: maChuDe);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ManHinhLamBai(
                maChuDe: maChuDe,
                tieuDeHienThi: tieuDe,
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              Expanded(
                flex: 6,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFF2563EB),
                  alignment: Alignment.center,
                  child: illustration,
                ),
              ),
              Expanded(
                flex: 4,
                child: Container(
                  width: double.infinity,
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: Text(
                    tieuDe,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeadChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF93C5FD).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final headPath = Path()
      ..moveTo(size.width * 0.25, size.height * 0.92)
      ..lineTo(size.width * 0.25, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.08,
        size.height * 0.62,
        size.width * 0.12,
        size.height * 0.36,
      )
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.08,
        size.width * 0.52,
        size.height * 0.10,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.12,
        size.width * 0.82,
        size.height * 0.38,
      )
      ..lineTo(size.width * 0.92, size.height * 0.52)
      ..lineTo(size.width * 0.82, size.height * 0.56)
      ..lineTo(size.width * 0.80, size.height * 0.74)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.82,
        size.width * 0.62,
        size.height * 0.82,
      )
      ..lineTo(size.width * 0.62, size.height * 0.92);

    canvas.drawPath(headPath, stroke);

    final chipRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.48, size.height * 0.42),
        width: 24,
        height: 24,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(chipRect, stroke);

    for (final dx in [-6.0, 0.0, 6.0]) {
      canvas.drawLine(
        Offset(size.width * 0.48 + dx, size.height * 0.42 - 12),
        Offset(size.width * 0.48 + dx, size.height * 0.42 - 17),
        stroke,
      );
      canvas.drawLine(
        Offset(size.width * 0.48 + dx, size.height * 0.42 + 12),
        Offset(size.width * 0.48 + dx, size.height * 0.42 + 17),
        stroke,
      );
      canvas.drawLine(
        Offset(size.width * 0.48 - 12, size.height * 0.42 + dx),
        Offset(size.width * 0.48 - 17, size.height * 0.42 + dx),
        stroke,
      );
      canvas.drawLine(
        Offset(size.width * 0.48 + 12, size.height * 0.42 + dx),
        Offset(size.width * 0.48 + 17, size.height * 0.42 + dx),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MusicNoteZzzPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF7F1D1D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(
      Offset(size.width * 0.62, size.height * 0.72),
      7,
      stroke,
    );
    canvas.drawLine(
      Offset(size.width * 0.69, size.height * 0.72),
      Offset(size.width * 0.69, size.height * 0.25),
      stroke,
    );
    final flag = Path()
      ..moveTo(size.width * 0.69, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.30,
        size.width * 0.82,
        size.height * 0.45,
      );
    canvas.drawPath(flag, stroke);

    void drawZ(Offset topLeft, double w, double h) {
      final z = Path()
        ..moveTo(topLeft.dx, topLeft.dy)
        ..lineTo(topLeft.dx + w, topLeft.dy)
        ..lineTo(topLeft.dx, topLeft.dy + h)
        ..lineTo(topLeft.dx + w, topLeft.dy + h);
      canvas.drawPath(z, stroke);
    }

    drawZ(Offset(size.width * 0.18, size.height * 0.14), 12, 13);
    drawZ(Offset(size.width * 0.36, size.height * 0.28), 11, 12);
    drawZ(Offset(size.width * 0.20, size.height * 0.46), 10, 11);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NatureTreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final trunkFill = Paint()..color = const Color(0xFF15803D);
    final canopyFill = Paint()..color = const Color(0xFF10B981);
    final outline = Paint()
      ..color = const Color(0xFF064E3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final trunkRect = Rect.fromLTWH(
      size.width * 0.44,
      size.height * 0.62,
      size.width * 0.12,
      size.height * 0.32,
    );
    canvas.drawRect(trunkRect, trunkFill);
    canvas.drawRect(trunkRect, outline);

    final canopyPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(size.width * 0.50, size.height * 0.34),
        radius: 17,
      ))
      ..addOval(Rect.fromCircle(
        center: Offset(size.width * 0.34, size.height * 0.48),
        radius: 14,
      ))
      ..addOval(Rect.fromCircle(
        center: Offset(size.width * 0.66, size.height * 0.48),
        radius: 14,
      ));
    canvas.drawPath(canopyPath, canopyFill);
    canvas.drawPath(canopyPath, outline);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FoodBowlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bowlFill = Paint()..color = const Color(0xFFFBBF24);
    final outline = Paint()
      ..color = const Color(0xFF92400E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.22, size.height * 0.26),
      Offset(size.width * 0.34, size.height * 0.46),
      outline,
    );

    final bowlRect = Rect.fromLTWH(
      size.width * 0.22,
      size.height * 0.44,
      size.width * 0.56,
      size.height * 0.44,
    );
    canvas.drawArc(bowlRect, 0, 3.14159, true, bowlFill);
    canvas.drawArc(bowlRect, 0, 3.14159, true, outline);

    for (final dx in [0.43, 0.50, 0.57]) {
      final steam = Path()
        ..moveTo(size.width * dx, size.height * 0.38)
        ..quadraticBezierTo(
          size.width * (dx - 0.03),
          size.height * 0.28,
          size.width * (dx + 0.02),
          size.height * 0.18,
        );
      canvas.drawPath(steam, outline);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}