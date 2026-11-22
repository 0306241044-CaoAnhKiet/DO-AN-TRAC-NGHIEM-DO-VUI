import 'package:flutter/material.dart';
import '../../models/diem_so.dart';
import '../../models/lich_su.dart';
import 'man_hinh_lam_bai.dart';
import 'man_hinh_xem_lai_ket_qua.dart';

class ManHinhKetQua extends StatelessWidget {
  final KetQuaLamBai ketQua;

  const ManHinhKetQua({
    super.key,
    required this.ketQua,
  });

  String _dinhDangThoiGian(int giayTong) {
    final int phut = giayTong ~/ 60;
    final int giay = giayTong % 60;
    return [
      [phut.toString(), 'p'].join(),
      [giay.toString(), 's'].join(),
    ].join(' ');
  }

  String _dinhDangCoDau(int giaTri) {
    if (giaTri > 0) return ['+', giaTri.toString()].join();
    return giaTri.toString();
  }

  @override
  Widget build(BuildContext context) {
    final String chuoiDiemHienThi = _dinhDangCoDau(ketQua.tongDiemDatDuoc);

    final Color mauDiemHienThi = ketQua.tongDiemDatDuoc < 0
        ? const Color(0xFFDC2626)
        : const Color(0xFF2563EB);

    final String chuoiThayDoiCapBac = ketQua.diemCapBacThayDoi == 0
        ? ''
        : [' (', _dinhDangCoDau(ketQua.diemCapBacThayDoi), ')'].join();

    final Color mauThayDoiCapBac = ketQua.diemCapBacThayDoi > 0
        ? const Color(0xFF16A34A)
        : (ketQua.diemCapBacThayDoi < 0
            ? const Color(0xFFDC2626)
            : const Color(0xFF64748B));

    final String chuoiThayDoiChuDe = ketQua.tongDiemDatDuoc == 0
        ? ''
        : [' (', _dinhDangCoDau(ketQua.tongDiemDatDuoc), ')'].join();

    final Color mauThayDoiChuDe = ketQua.tongDiemDatDuoc > 0
        ? const Color(0xFF16A34A)
        : (ketQua.tongDiemDatDuoc < 0
            ? const Color(0xFFDC2626)
            : const Color(0xFF64748B));

    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        ),
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text(
            'Quay lại trang chủ',
            style: TextStyle(
              color: Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                color: Color(0xFF78350F),
                size: 38,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ketQua.danhGiaXepLoai,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: ketQua.biXuThua
                    ? const Color(0xFFDC2626)
                    : Colors.black,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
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
                  SizedBox(
                    width: 132,
                    height: 132,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 122,
                          height: 122,
                          child: CircularProgressIndicator(
                            value: ketQua.doChuanXacPhanTram / 100,
                            strokeWidth: 11,
                            backgroundColor: const Color(0xFFDBEAFE),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'TỔNG ĐIỂM',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              chuoiDiemHienThi,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: mauDiemHienThi,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFFFED7AA),
                                child: Icon(
                                  Icons.local_fire_department_rounded,
                                  color: Color(0xFFEA580C),
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      [
                                        ketQua.chuoiComboCaoNhat.toString(),
                                        'Combo',
                                      ].join(' '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const Text(
                                      'Chuỗi bất bại',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 28,
                          color: const Color(0xFFCBD5E1),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Row(
                            children: [
                              const CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFF14532D),
                                child: Icon(
                                  Icons.adjust_rounded,
                                  color: Color(0xFF86EFAC),
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Số câu chưa làm',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Text(
                                      [
                                        [
                                          ketQua.soCauChuaLam.toString(),
                                          ketQua.tongSoCau.toString(),
                                        ].join('/'),
                                        'câu',
                                      ].join(' '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: ketQua.biXuThua
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: ketQua.biXuThua
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Chi tiết vòng thi',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
                Text(
                  ['Bộ đề', ketQua.tieuDeChuDe].join(' '),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.35,
              children: [
                _buildStatCard(
                  icon: Icons.check_rounded,
                  iconBg: const Color(0xFF14532D),
                  iconColor: Colors.white,
                  value: [
                    ketQua.soCauDung.toString(),
                    ketQua.tongSoCau.toString(),
                  ].join('/'),
                  label: 'Câu trả lời đúng',
                ),
                _buildStatCard(
                  icon: Icons.close_rounded,
                  iconBg: const Color(0xFFFECACA),
                  iconColor: const Color(0xFFDC2626),
                  value: ketQua.soCauSai.toString(),
                  label: 'Câu chưa đúng',
                ),
                _buildStatCard(
                  icon: Icons.timer_rounded,
                  iconBg: const Color(0xFFDBEAFE),
                  iconColor: const Color(0xFF2563EB),
                  value: _dinhDangThoiGian(ketQua.thoiGianLamGiay),
                  label: 'Thời gian hoàn thành',
                ),
                _buildStatCard(
                  icon: Icons.speed_rounded,
                  iconBg: const Color(0xFFFED7AA),
                  iconColor: const Color(0xFFEA580C),
                  value: [
                    ketQua.tocDoTrungBinhGiay.toStringAsFixed(1),
                    's',
                  ].join(),
                  label: 'Tốc độ TB/câu',
                ),
                _buildScoreHighlightCard(
                  icon: Icons.leaderboard_rounded,
                  title: 'Điểm cấp bậc',
                  valueText: ketQua.diemCapBacChuDe.toString(),
                  deltaText: chuoiThayDoiCapBac,
                  deltaColor: mauThayDoiCapBac,
                ),
                _buildScoreHighlightCard(
                  icon: Icons.star_rounded,
                  title: 'Điểm chủ đề',
                  valueText: ketQua.diemChuDeMoi.toString(),
                  deltaText: chuoiThayDoiChuDe,
                  deltaColor: mauThayDoiChuDe,
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManHinhLamBai(
                        maChuDe: ketQua.maChuDe,
                        tieuDeHienThi: ketQua.tieuDeChuDe,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                label: const Text(
                  'Chơi tiếp trận mới',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D63D8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManHinhXemLaiKetQua(
                        ketQua: KetQuaVongThi(
                          tenBoDe: ketQua.tieuDeChuDe,
                          tongDiem: ketQua.tongDiemDatDuoc,
                          soCauDung: ketQua.soCauDung,
                          tongSoCau: ketQua.tongSoCau,
                          chuoiComboCaoNhat: ketQua.chuoiComboCaoNhat,
                          thoiGianHoanThanh:
                              Duration(seconds: ketQua.thoiGianLamGiay),
                          chiTiet: ketQua.chiTiet,
                        ),
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.fact_check_outlined,
                  color: Color(0xFF1D63D8),
                  size: 20,
                ),
                label: const Text(
                  'Xem lại đáp án chi tiết',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D63D8),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 1,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final String noiDungChiaSe = [
                          'Đã sao chép kết quả:',
                          chuoiDiemHienThi,
                          'điểm (',
                          [
                            ketQua.soCauDung.toString(),
                            ketQua.tongSoCau.toString(),
                          ].join('/'),
                          'câu đúng)!',
                        ].join(' ');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(noiDungChiaSe)),
                        );
                      },
                      icon: const Icon(
                        Icons.share_outlined,
                        color: Colors.black,
                        size: 18,
                      ),
                      label: const Text(
                        'Chia sẻ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF93A8C7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                      icon: const Icon(
                        Icons.home_outlined,
                        color: Colors.black,
                        size: 18,
                      ),
                      label: const Text(
                        'Trang chủ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF93A8C7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: iconBg,
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreHighlightCard({
    required IconData icon,
    required String title,
    required String valueText,
    Color valueColor = const Color(0xFF475569),
    String deltaText = '',
    Color deltaColor = const Color(0xFF64748B),
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            height: 30,
            child: Icon(
              icon,
              color: const Color(0xFFF59E0B),
              size: 28,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 1),
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    text: valueText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: valueColor,
                    ),
                    children: deltaText.isEmpty
                        ? null
                        : [
                            TextSpan(
                              text: deltaText,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: deltaColor,
                              ),
                            ),
                          ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}