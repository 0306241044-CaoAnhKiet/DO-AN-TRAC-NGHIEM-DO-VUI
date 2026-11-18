import 'package:flutter/material.dart';
<<<<<<< Updated upstream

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
  static const Color nen = Color(0xFFF0F0F0);
  static const Color chu = Color(0xFF10243A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nen,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: chu, size: 22),
        ),
        title: const Text(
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
        color: Colors.white,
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

              const Expanded(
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
                      style: TextStyle(fontSize: 14, color: Color(0xFF555568)),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EEFF),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: Colors.orange,
                      size: 17,
                    ),
                    SizedBox(width: 3),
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
              color: const Color(0xFFEEF2FF),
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
                      backgroundColor: const Color(0xFFD9E5FF),
                      valueColor: const AlwaysStoppedAnimation<Color>(xanh),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${phongDo.diemHang}/100',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF44445A),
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
      color: const Color(0xFFEEF2FF),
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
          Text(
            tieuDe,
            style: const TextStyle(fontSize: 12, color: Color(0xFF454557)),
          ),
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
          color: dangChon ? xanh : const Color(0xFFD0D6E0),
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
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: chu,
          ),
        ),
        const Spacer(),
        Text(
          '$soTran trận đấu',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF454557),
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
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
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
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: chu,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 14,
                          color: Color(0xFF454557),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          tran.thoiGian,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF454557),
                          ),
                        ),
                        const Text(' ·', style: TextStyle(color: chu)),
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
            color: const Color(0xFFEEF2FF),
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
                      style: const TextStyle(fontSize: 14, color: chu),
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: tran.chienThang
                        ? const Color(0xFF9A6200)
                        : const Color(0xFF9A6200),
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
                    color: const Color(0xFFE5EEFF),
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
=======
import '../../models/lich_su.dart';

class ManHinhXemLaiKetQua extends StatefulWidget {
  final KetQuaLamBai ketQua;

  const ManHinhXemLaiKetQua({
    super.key,
    required this.ketQua,
  });

  @override
  State<ManHinhXemLaiKetQua> createState() => _ManHinhXemLaiKetQuaState();
}

class _ManHinhXemLaiKetQuaState extends State<ManHinhXemLaiKetQua> {
  // 0: Tất cả, 1: Đúng, 2: Sai
  int _tabDangChon = 0;

  String _dinhDangThoiGian(int giayTong) {
    final int phut = giayTong ~/ 60;
    final int giay = giayTong % 60;
    return '${phut}p ${giay}s';
  }

  List<ChiTietTraLoi> get _danhSachDaLoc {
    final tatCa = widget.ketQua.danhSachChiTiet;
    if (_tabDangChon == 1) {
      return tatCa.where((item) => item.laDung).toList();
    }
    if (_tabDangChon == 2) {
      return tatCa.where((item) => !item.laDung).toList();
    }
    return tatCa;
  }

  @override
  Widget build(BuildContext context) {
    final kq = widget.ketQua;
    final danhSachLoc = _danhSachDaLoc;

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
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text(
          'Đáp án chi tiết',
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                children: [
                  // Thẻ Kết quả chung cuộc
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 13,
                              backgroundColor: Color(0xFFFEF3C7),
                              child: Icon(
                                Icons.emoji_events_rounded,
                                color: Color(0xFFD97706),
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Kết quả chung cuộc',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF7D0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                kq.danhGiaXepLoai
                                    .replaceAll('!', '')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Color(0xFF14532D),
                                      child: Icon(
                                        Icons.check_circle_outline_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Đúng',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        Text(
                                          '${kq.soCauDung}/${kq.tongSoCau} câu',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Color(0xFF2563EB),
                                      child: Icon(
                                        Icons.timer_outlined,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Thời gian',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                        Text(
                                          _dinhDangThoiGian(kq.thoiGianLamGiay),
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tỉ lệ chính xác: ${kq.doChuanXacPhanTram}%',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                            Text(
                              '+${kq.tongDiemDatDuoc}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: kq.doChuanXacPhanTram / 100,
                            minHeight: 7,
                            backgroundColor: const Color(0xFFDBEAFE),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Thanh lọc Tất cả / Đúng / Sai
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF93A8C7),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        _buildFilterTab(
                          index: 0,
                          label: 'Tất cả (${kq.tongSoCau})',
                          dotColor: null,
                        ),
                        _buildFilterTab(
                          index: 1,
                          label: 'Đúng (${kq.soCauDung})',
                          dotColor: const Color(0xFF15803D),
                        ),
                        _buildFilterTab(
                          index: 2,
                          label: 'Sai (${kq.soCauSai})',
                          dotColor: const Color(0xFFDC2626),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Danh sách từng câu hỏi & đáp án đã chọn
                  ...danhSachLoc.map((chiTiet) {
                    final cauHoi = chiTiet.cauHoi;
                    final bool laDung = chiTiet.laDung;

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: laDung
                                    ? const Color(0xFF14532D)
                                    : const Color(0xFFDC2626),
                                child: Text(
                                  '${cauHoi.maCauHoi}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  cauHoi.maChuDe,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: laDung
                                      ? const Color(0xFFBBF7D0)
                                      : const Color(0xFFFECACA),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      laDung
                                          ? Icons.check_circle_rounded
                                          : Icons.cancel_rounded,
                                      size: 13,
                                      color: laDung
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFFDC2626),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      laDung ? 'Chính xác' : 'Chưa đúng',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: laDung
                                            ? const Color(0xFF15803D)
                                            : const Color(0xFFDC2626),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            cauHoi.noiDung,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.35,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...List.generate(cauHoi.danhSachDapAn.length, (i) {
                            final dapAn = cauHoi.danhSachDapAn[i];
                            final bool laDaChon = chiTiet.indexDaChon == i;
                            final bool laDapAnDung = dapAn.laDapAnDung;

                            Color nen = const Color(0xFFF1F5F9);
                            Color mauChu = const Color(0xFF64748B);

                            if (laDapAnDung) {
                              nen = const Color(0xFFD1FAE5);
                              mauChu = const Color(0xFF065F46);
                            } else if (laDaChon && !laDapAnDung) {
                              nen = const Color(0xFFFEE2E2);
                              mauChu = const Color(0xFF991B1B);
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: nen,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  if (laDapAnDung)
                                    const CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Color(0xFF14532D),
                                      child: Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    )
                                  else if (laDaChon)
                                    const CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Color(0xFFFCA5A5),
                                      child: Icon(
                                        Icons.close_rounded,
                                        color: Color(0xFFDC2626),
                                        size: 14,
                                      ),
                                    )
                                  else
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: const Color(0xFFE2E8F0),
                                      child: Text(
                                        dapAn.kyHieu,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (laDapAnDung)
                                          const Text(
                                            'Đáp án chuẩn:',
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF15803D),
                                            ),
                                          ),
                                        Text(
                                          dapAn.noiDung,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: laDapAnDung || laDaChon
                                                ? FontWeight.w900
                                                : FontWeight.w600,
                                            color: mauChu,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Thanh đáy: Quay lại kết quả & Nút Home
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.undo_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: const Text(
                        'Quay lại kết quả',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1D63D8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(23),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 46,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: const Color(0xFFDBEAFE),
                      shape: const CircleBorder(),
                      elevation: 0,
                    ),
                    child: const Icon(
                      Icons.home_outlined,
                      color: Color(0xFF1D63D8),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab({
    required int index,
    required String label,
    required Color? dotColor,
  }) {
    final bool isSelected = _tabDangChon == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tabDangChon = index;
          });
        },
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (dotColor != null) ...[
                CircleAvatar(radius: 3.5, backgroundColor: dotColor),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isSelected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF1E293B),
>>>>>>> Stashed changes
                  ),
                ),
              ),
            ],
          ),
<<<<<<< Updated upstream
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
          if (chienThang) const Icon(Icons.emoji_events, size: 13, color: chu),
          Text(
            chienThang ? 'Thắng đậm' : 'Thua',
            style: const TextStyle(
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
          title: const Text('Chi tiết trận đấu'),
          content: Text(
            'Chủ đề: ${tran.tenChuDe}\n'
            'Thời gian: ${tran.thoiGian}\n'
            'Số câu đúng: ${tran.soCauDung}/${tran.tongSoCau}\n'
            'Điểm Elo: ${tran.diemElo > 0 ? '+' : ''}${tran.diemElo}',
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
=======
        ),
      ),
    );
  }
}
>>>>>>> Stashed changes
