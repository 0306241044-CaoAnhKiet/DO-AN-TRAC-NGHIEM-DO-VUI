import 'package:flutter/material.dart';
import '../../models/diem_so.dart';
import '../../models/lich_su.dart';
import 'man_hinh_lam_bai.dart';
import 'man_hinh_xem_lai_ket_qua.dart';
import 'sang_toi.dart';

class ManHinhKetQua extends StatelessWidget {
  final KetQuaLamBai ketQua;

  const ManHinhKetQua({super.key, required this.ketQua});

  String _dinhDangThoiGian(int giayTong) {
    final int phut = giayTong ~/ 60;
    final int giay = giayTong % 60;
    return '${phut}p ${giay}s';
  }

  String _dinhDangCoDau(int giaTri) {
    if (giaTri > 0) return '+$giaTri';
    return giaTri.toString();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        final bool isDark = themeMode == ThemeMode.dark;

        final Color mauNen = isDark
            ? const Color(0xFF181818)
            : const Color(0xFFF2F4F8);
        final Color mauThe = isDark ? const Color(0xFF292929) : Colors.white;
        final Color mauChu = isDark ? Colors.white : const Color(0xFF1E293B);
        final Color mauChuPhu = isDark
            ? Colors.white70
            : const Color(0xFF64748B);
        final Color mauNenPhu = isDark
            ? const Color(0xFF26364A)
            : const Color(0xFFDBEAFE);

        final String chuoiDiemHienThi = _dinhDangCoDau(ketQua.tongDiemDatDuoc);

        final Color mauDiemHienThi = ketQua.tongDiemDatDuoc < 0
            ? const Color(0xFFDC2626)
            : const Color(0xFF2563EB);

        final String chuoiThayDoiCapBac = ketQua.diemCapBacThayDoi == 0
            ? ''
            : ' (${_dinhDangCoDau(ketQua.diemCapBacThayDoi)})';

        final Color mauThayDoiCapBac = ketQua.diemCapBacThayDoi > 0
            ? const Color(0xFF16A34A)
            : ketQua.diemCapBacThayDoi < 0
            ? const Color(0xFFDC2626)
            : const Color(0xFF64748B);

        final String chuoiThayDoiChuDe = ketQua.tongDiemDatDuoc == 0
            ? ''
            : ' (${_dinhDangCoDau(ketQua.tongDiemDatDuoc)})';

        final Color mauThayDoiChuDe = ketQua.tongDiemDatDuoc > 0
            ? const Color(0xFF16A34A)
            : ketQua.tongDiemDatDuoc < 0
            ? const Color(0xFFDC2626)
            : const Color(0xFF64748B);

        return Scaffold(
          backgroundColor: mauNen,
          appBar: AppBar(
            backgroundColor: mauThe,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: mauChu,
                size: 20,
              ),
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
            ),
            titleSpacing: 0,
            title: GestureDetector(
              onTap: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              child: Text(
                'Quay lại trang chủ',
                style: TextStyle(
                  color: mauChu,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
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
                          color: const Color(
                            0xFFF59E0B,
                          ).withValues(alpha: 0.25),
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
                      color: ketQua.biXuThua ? const Color(0xFFDC2626) : mauChu,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // TỔNG ĐIỂM VÀ THỐNG KÊ
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: mauThe,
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
                                  value: (ketQua.doChuanXacPhanTram / 100)
                                      .clamp(0.0, 1.0),
                                  strokeWidth: 11,
                                  backgroundColor: mauNenPhu,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF2563EB),
                                      ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'TỔNG ĐIỂM',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: mauChuPhu,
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
                            color: mauNen,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildChiSoNho(
                                  icon: Icons.local_fire_department_rounded,
                                  iconBg: const Color(0xFFFED7AA),
                                  iconColor: const Color(0xFFEA580C),
                                  title: '${ketQua.chuoiComboCaoNhat} Combo',
                                  subtitle: 'Chuỗi bất bại',
                                  mauChu: mauChu,
                                  mauChuPhu: mauChuPhu,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 32,
                                color: isDark
                                    ? Colors.white24
                                    : const Color(0xFFCBD5E1),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildChiSoNho(
                                  icon: Icons.adjust_rounded,
                                  iconBg: const Color(0xFF14532D),
                                  iconColor: const Color(0xFF86EFAC),
                                  title: 'Số câu chưa làm',
                                  subtitle:
                                      '${ketQua.soCauChuaLam}/${ketQua.tongSoCau} câu',
                                  mauChu: mauChu,
                                  mauChuPhu: mauChuPhu,
                                  subtitleColor: ketQua.biXuThua
                                      ? const Color(0xFFDC2626)
                                      : mauChuPhu,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // CHI TIẾT VÒNG THI
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Chi tiết vòng thi',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: mauChu,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          'Bộ đề ${ketQua.tieuDeChuDe}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: mauChuPhu,
                          ),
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
                        value: '${ketQua.soCauDung}/${ketQua.tongSoCau}',
                        label: 'Câu trả lời đúng',
                        mauThe: mauThe,
                        mauChu: mauChu,
                        mauChuPhu: mauChuPhu,
                      ),
                      _buildStatCard(
                        icon: Icons.close_rounded,
                        iconBg: const Color(0xFFFECACA),
                        iconColor: const Color(0xFFDC2626),
                        value: ketQua.soCauSai.toString(),
                        label: 'Câu chưa đúng',
                        mauThe: mauThe,
                        mauChu: mauChu,
                        mauChuPhu: mauChuPhu,
                      ),
                      _buildStatCard(
                        icon: Icons.timer_rounded,
                        iconBg: const Color(0xFFDBEAFE),
                        iconColor: const Color(0xFF2563EB),
                        value: _dinhDangThoiGian(ketQua.thoiGianLamGiay),
                        label: 'Thời gian hoàn thành',
                        mauThe: mauThe,
                        mauChu: mauChu,
                        mauChuPhu: mauChuPhu,
                      ),
                      _buildStatCard(
                        icon: Icons.speed_rounded,
                        iconBg: const Color(0xFFFED7AA),
                        iconColor: const Color(0xFFEA580C),
                        value:
                            '${ketQua.tocDoTrungBinhGiay.toStringAsFixed(1)}s',
                        label: 'Tốc độ TB/câu',
                        mauThe: mauThe,
                        mauChu: mauChu,
                        mauChuPhu: mauChuPhu,
                      ),
                      _buildScoreHighlightCard(
                        icon: Icons.leaderboard_rounded,
                        title: 'Điểm cấp bậc',
                        valueText: ketQua.diemCapBacChuDe.toString(),
                        deltaText: chuoiThayDoiCapBac,
                        deltaColor: mauThayDoiCapBac,
                        mauThe: mauThe,
                        mauChu: mauChu,
                        valueColor: mauChu,
                      ),
                      _buildScoreHighlightCard(
                        icon: Icons.star_rounded,
                        title: 'Điểm chủ đề',
                        valueText: ketQua.diemChuDeMoi.toString(),
                        deltaText: chuoiThayDoiChuDe,
                        deltaColor: mauThayDoiChuDe,
                        mauThe: mauThe,
                        mauChu: mauChu,
                        valueColor: mauChu,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // CHƠI TIẾP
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
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // XEM LẠI ĐÁP ÁN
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
                                thoiGianHoanThanh: Duration(
                                  seconds: ketQua.thoiGianLamGiay,
                                ),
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
                        backgroundColor: mauThe,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // CHIA SẺ VÀ TRANG CHỦ
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final String noiDungChiaSe =
                                  'Đã sao chép kết quả: '
                                  '$chuoiDiemHienThi điểm '
                                  '(${ketQua.soCauDung}/${ketQua.tongSoCau} câu đúng)!';

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(noiDungChiaSe)),
                              );
                            },
                            icon: Icon(
                              Icons.share_outlined,
                              color: mauChu,
                              size: 18,
                            ),
                            label: Text(
                              'Chia sẻ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: mauChu,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mauNenPhu,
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
                            onPressed: () => Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            ),
                            icon: Icon(
                              Icons.home_outlined,
                              color: mauChu,
                              size: 18,
                            ),
                            label: Text(
                              'Trang chủ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: mauChu,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mauNenPhu,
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
          ),
        );
      },
    );
  }

  Widget _buildChiSoNho({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Color mauChu,
    required Color mauChuPhu,
    Color? subtitleColor,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: iconBg,
          child: Icon(icon, color: iconColor, size: 17),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: mauChu,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: subtitleColor ?? mauChuPhu,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
    required Color mauThe,
    required Color mauChu,
    required Color mauChuPhu,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mauThe,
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: mauChu,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: mauChuPhu,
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
    required Color mauThe,
    required Color mauChu,
    Color valueColor = const Color(0xFF475569),
    String deltaText = '',
    Color deltaColor = const Color(0xFF64748B),
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mauThe,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            height: 30,
            child: Icon(icon, color: const Color(0xFFF59E0B), size: 28),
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
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: mauChu,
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
