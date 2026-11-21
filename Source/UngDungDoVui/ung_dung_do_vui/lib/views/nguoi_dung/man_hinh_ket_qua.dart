import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/man_hinh_danh_sach_chu_de.dart';
import '../../models/diem_so.dart';
import '../../viewmodels/nguoi_dung/lam_bai_viewmodel.dart';
import 'man_hinh_xem_lai_ket_qua.dart';

class ManHinhKetQua extends StatelessWidget {
  final KetQuaVongThi ketQua;

  const ManHinhKetQua({super.key, required this.ketQua});

  @override
  Widget build(BuildContext context) {
    final phut = ketQua.thoiGianHoanThanh.inMinutes;
    final giay = ketQua.thoiGianHoanThanh.inSeconds % 60;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final mauNen = isDark ? const Color(0xFF181818) : const Color(0xFFF2F4F8);
    final mauThe = isDark ? const Color(0xFF292929) : Colors.white;
    final mauChu = isDark ? Colors.white : const Color(0xFF1E293B);
    final mauChuPhu = isDark ? Colors.white70 : Colors.grey;
    final mauNenPhu = isDark
        ? const Color(0xFF26364A)
        : const Color(0xFFDBEAFE);

    return Scaffold(
      backgroundColor: mauNen,
      appBar: AppBar(
        backgroundColor: mauThe,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: mauChu),
          onPressed: () =>
              Navigator.popUntil(context, (route) => route.isFirst),
        ),
        title: Text(
          'Quay lại trang chủ',
          style: TextStyle(
            color: mauChu,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Color(0xFFF59E0B),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFF78350F),
                  size: 44,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF493B20)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '🏆 CẤP ĐỘ 12 • HOÀN THÀNH',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFFB45309),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                ketQua.danhGiaXepLoai,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: mauChu,
                ),
              ),

              const SizedBox(height: 14),

              // TỔNG ĐIỂM
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: mauThe,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 130,
                            height: 130,
                            child: CircularProgressIndicator(
                              value: ketQua.tyLeChinhXac / 100,
                              strokeWidth: 10,
                              backgroundColor: mauNenPhu,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF2563EB),
                              ),
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'TỔNG ĐIỂM',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: mauChuPhu,
                                ),
                              ),
                              Text(
                                '${ketQua.tongDiem}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildChiSoNho(
                            context,
                            Icons.local_fire_department,
                            Colors.orange,
                            '${ketQua.chuoiComboCaoNhat} Combo',
                            'Chuỗi bất bại',
                            mauChu,
                            mauChuPhu,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: isDark ? Colors.white24 : Colors.grey.shade300,
                        ),
                        Expanded(
                          child: _buildChiSoNho(
                            context,
                            Icons.track_changes,
                            Colors.green,
                            '${ketQua.tyLeChinhXac}%',
                            'Độ chuẩn xác',
                            mauChu,
                            mauChuPhu,
                          ),
                        ),
                      ],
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
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: mauChu,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      ketQua.tenBoDe,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: mauChuPhu),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.3,
                children: [
                  _buildOChiTiet(
                    Icons.check_circle,
                    Colors.green,
                    '${ketQua.soCauDung}/${ketQua.tongSoCau}',
                    'Câu trả lời đúng',
                    mauThe,
                    mauChu,
                    mauChuPhu,
                  ),
                  _buildOChiTiet(
                    Icons.cancel,
                    Colors.redAccent,
                    '${ketQua.soCauSai}',
                    'Câu chưa đúng',
                    mauThe,
                    mauChu,
                    mauChuPhu,
                  ),
                  _buildOChiTiet(
                    Icons.timer,
                    Colors.indigo,
                    '${phut}p ${giay}s',
                    'Thời gian hoàn thành',
                    mauThe,
                    mauChu,
                    mauChuPhu,
                  ),
                  _buildOChiTiet(
                    Icons.speed,
                    Colors.orange,
                    '${ketQua.tocDoTrungBinhGiay.toStringAsFixed(1)}s',
                    'Tốc độ TB/câu',
                    mauThe,
                    mauChu,
                    mauChuPhu,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // CHƠI TIẾP
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {

                    LamBaiViewModel.instance.batDauBaiThi();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManHinhDanhSachChuDe(),
                      ),
                    );

                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D6CE0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    'Chơi tiếp trận mới',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // XEM LẠI ĐÁP ÁN
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ManHinhXemLaiKetQua(ketQua: ketQua),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: mauThe,
                    side: BorderSide(
                      color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(
                    Icons.fact_check_outlined,
                    color: Color(0xFF1D6CE0),
                  ),
                  label: const Text(
                    'Xem lại đáp án chi tiết',
                    style: TextStyle(
                      color: Color(0xFF1D6CE0),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // CHIA SẺ VÀ TRANG CHỦ
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã sao chép kết quả để chia sẻ!'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF64748B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(
                        Icons.share,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Chia sẻ',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF64748B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(
                        Icons.home,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Trang chủ',
                        style: TextStyle(color: Colors.white),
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
  }

  Widget _buildChiSoNho(
    BuildContext context,
    IconData icon,
    Color color,
    String title,
    String subtitle,
    Color mauChu,
    Color mauChuPhu,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: mauChu,
              ),
            ),
            Text(subtitle, style: TextStyle(fontSize: 11, color: mauChuPhu)),
          ],
        ),
      ],
    );
  }

  Widget _buildOChiTiet(
    IconData icon,
    Color color,
    String value,
    String label,
    Color mauThe,
    Color mauChu,
    Color mauChuPhu,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: mauThe,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: mauChu,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: mauChuPhu),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
