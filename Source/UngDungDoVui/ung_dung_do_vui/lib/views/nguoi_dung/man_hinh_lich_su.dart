import 'package:flutter/material.dart';

import 'package:ung_dung_do_vui/models/lich_su.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/lich_su_tra_loi.dart';

class ManHinhLichSuTraLoi extends StatefulWidget {
  const ManHinhLichSuTraLoi({super.key});

  @override
  State<ManHinhLichSuTraLoi> createState() => _ManHinhLichSuTraLoiState();
}

class _ManHinhLichSuTraLoiState extends State<ManHinhLichSuTraLoi> {
  final LichSuTraLoiViewModel _viewModel = LichSuTraLoiViewModel();

  static const Color xanh = Color(0xFF2879E8);

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get nen => _isDark ? const Color(0xFF242424) : const Color(0xFFF0F0F0);

  Color get chu => _isDark ? Colors.white : const Color(0xFF10243A);

  Color get nenThe => _isDark ? const Color(0xFF303030) : Colors.white;

  Color get nenPhu =>
      _isDark ? const Color(0xFF3A4558) : const Color(0xFFEEF2FF);

  Color get chuPhu => _isDark ? Colors.white70 : const Color(0xFF454557);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nen,
      appBar: AppBar(
        backgroundColor: nenThe,
        elevation: 1,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: chu, size: 22),
        ),
        title: Text(
          'Lịch sử trả lời',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: chu,
          ),
        ),
        titleSpacing: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(35, 10, 35, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _thePhongDo(),
              const SizedBox(height: 16),

              _cacTab(),
              const SizedBox(height: 14),

              _tieuDeNgay('Hôm nay'),
              const SizedBox(height: 8),

              ..._viewModel
                  .locDanhSach(_viewModel.danhSachHomNay)
                  .map((tran) => _theTranDau(tran)),

              const SizedBox(height: 44),

              _tieuDeNgay('Hôm qua'),
              const SizedBox(height: 8),

              ..._viewModel
                  .locDanhSach(_viewModel.danhSachHomQua)
                  .map((tran) => _theTranDau(tran)),
            ],
          ),
        ),
      ),
    );
  }

  // THẺ PHONG ĐỘ
  Widget _thePhongDo() {
    final phongDo = _viewModel.phongDo;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: nenThe,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFA51B),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Color(0xFF604000),
                  size: 22,
                ),
              ),
              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phong Độ Của Bạn',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: chu,
                      ),
                    ),
                    Text(
                      'Cập nhật lúc 10:45 hôm nay',
                      style: TextStyle(fontSize: 14, color: chuPhu),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: nenPhu,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.orange,
                      size: 17,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Streak 7\nngày',
                      style: TextStyle(fontSize: 11, color: chu),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Row(
            children: [
              Expanded(
                child: _oPhongDo(
                  Icons.sports_esports,
                  Colors.deepPurple,
                  '${phongDo.soLuotThi}',
                  'Lượt thi',
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _oPhongDo(
                  Icons.verified,
                  const Color(0xFF176C27),
                  '${phongDo.tyLeThang}%',
                  'Tỷ lệ thắng',
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: _oPhongDo(
                  Icons.star,
                  Colors.orange,
                  phongDo.tongDiem,
                  'Tổng điểm',
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: nenPhu,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                Text(
                  'Hạng ${phongDo.hang}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.deepPurple,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: phongDo.diemHang / 100,
                      minHeight: 9,
                      backgroundColor: _isDark
                          ? const Color(0xFF596780)
                          : const Color(0xFFD9E5FF),
                      valueColor: const AlwaysStoppedAnimation<Color>(xanh),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${phongDo.diemHang}/100',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: chuPhu,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _oPhongDo(IconData icon, Color mau, String giaTri, String tieuDe) {
    return Container(
      height: 82,
      color: nenPhu,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 21, color: mau),
          const SizedBox(height: 3),
          Text(
            giaTri,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: mau,
            ),
          ),
          Text(tieuDe, style: TextStyle(fontSize: 12, color: chuPhu)),
        ],
      ),
    );
  }

  // TAB LỌC
  Widget _cacTab() {
    return Row(
      children: [
        _tab('Tất cả', 0, Icons.view_list),
        const SizedBox(width: 35),
        _tab('Luyện theo chủ đề', 1, Icons.park_outlined),
      ],
    );
  }

  Widget _tab(String noiDung, int index, IconData icon) {
    final dangChon = _viewModel.tabDangChon == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _viewModel.chonTab(index);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: dangChon
              ? xanh
              : (_isDark ? const Color(0xFF424242) : const Color(0xFFD0D6E0)),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: dangChon ? Colors.white : chu),
            const SizedBox(width: 5),
            Text(
              noiDung,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: dangChon ? Colors.white : chu,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TIÊU ĐỀ NGÀY
  Widget _tieuDeNgay(String ngay) {
    final soTran = ngay == 'Hôm nay'
        ? _viewModel.locDanhSach(_viewModel.danhSachHomNay).length
        : _viewModel.locDanhSach(_viewModel.danhSachHomQua).length;

    return Row(
      children: [
        const Icon(Icons.circle, size: 11, color: Color(0xFF3828D8)),
        const SizedBox(width: 6),
        Text(
          ngay,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: chu,
          ),
        ),
        const Spacer(),
        Text(
          '$soTran trận đấu',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: chuPhu,
          ),
        ),
      ],
    );
  }

  // THẺ TRẬN ĐẤU
  Widget _theTranDau(TranDauModel tran) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: nenThe,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _iconChuDe(tran.loaiChuDe),
              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tran.tenChuDe,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: chu,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: chuPhu),
                        const SizedBox(width: 3),
                        Text(
                          tran.thoiGian,
                          style: TextStyle(fontSize: 13, color: chuPhu),
                        ),
                        Text(' ·', style: TextStyle(color: chu)),
                      ],
                    ),
                  ],
                ),
              ),

              _nhanKetQua(tran.chienThang),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            color: nenPhu,
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 16,
                  color: tran.chienThang
                      ? const Color(0xFF006044)
                      : const Color(0xFF9A6200),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 14, color: chu),
                      children: [
                        TextSpan(
                          text: '${tran.soCauDung}/${tran.tongSoCau}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const TextSpan(text: ' câu đúng'),
                      ],
                    ),
                  ),
                ),
                Text(
                  '${tran.diemElo > 0 ? '-' : '+'}${tran.diem} ',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9A6200),
                  ),
                ),
                const Icon(Icons.star, size: 17, color: Colors.orange),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Icon(
                Icons.circle,
                size: 9,
                color: tran.chienThang ? const Color(0xFF006044) : Colors.red,
              ),
              const SizedBox(width: 4),
              Text(
                '${tran.diemElo > 0 ? '+' : ''}${tran.diemElo} Điểm Elo',
                style: TextStyle(
                  fontSize: 12,
                  color: tran.chienThang ? const Color(0xFF006044) : Colors.red,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _xemChiTiet(tran),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: nenPhu,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Chi tiết',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(Icons.chevron_right, size: 17, color: Colors.blue),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconChuDe(String loai) {
    IconData icon;
    Color mau;

    switch (loai) {
      case 'van_hoc':
        icon = Icons.rocket_launch_outlined;
        mau = const Color(0xFF2879E8);
        break;
      case 'khoa_hoc':
        icon = Icons.science_outlined;
        mau = const Color(0xFF91EFA5);
        break;
      default:
        icon = Icons.menu_book;
        mau = Colors.orange;
    }

    return Container(
      width: 48,
      height: 48,
      color: mau,
      child: Icon(
        icon,
        color: loai == 'khoa_hoc' ? chu : Colors.white,
        size: 25,
      ),
    );
  }

  Widget _nhanKetQua(bool chienThang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: chienThang ? const Color(0xFF9BF1B2) : const Color(0xFFEF6265),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (chienThang)  Icon(Icons.emoji_events, size: 13, color: chu),
          Text(
            chienThang ? 'Thắng đậm' : 'Thua',
            style:  TextStyle(
              fontSize: 12,
              color: chu,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _xemChiTiet(TranDauModel tran) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: nenThe,
          title: Text('Chi tiết trận đấu', style: TextStyle(color: chu)),
          content: Text(
            'Chủ đề: ${tran.tenChuDe}\n'
            'Thời gian: ${tran.thoiGian}\n'
            'Số câu đúng: ${tran.soCauDung}/${tran.tongSoCau}\n'
            'Điểm Elo: ${tran.diemElo > 0 ? '+' : ''}${tran.diemElo}',
            style: TextStyle(color: chu),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }
}
