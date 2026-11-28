import 'package:flutter/material.dart';

import '../../models/diem_so.dart';
import '../../viewmodels/nguoi_dung/lam_bai_viewmodel.dart';

class ChiTietBaiLam extends StatefulWidget {
  final KetQuaVongThi? ketQua;
  final int? maBaiLam;

  const ChiTietBaiLam({super.key, this.ketQua, this.maBaiLam})
    : assert(ketQua != null || maBaiLam != null);

  @override
  State<ChiTietBaiLam> createState() => _ChiTietBaiLamState();
}

class _ChiTietBaiLamState extends State<ChiTietBaiLam> {
  KetQuaVongThi? _ketQua;
  bool _dangTai = false;
  String? _loi;

  String? _noiDungGhiChu;
  bool _dangTaiGhiChu = false;

  // 0: Tất cả, 1: Đúng, 2: Sai
  int _boLoc = 0;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _nen => _isDark ? const Color(0xFF181A20) : const Color(0xFFF4F6FA);

  Color get _nenThe => _isDark ? const Color(0xFF252A34) : Colors.white;

  Color get _mauChu => _isDark ? Colors.white : const Color(0xFF172033);

  Color get _mauPhu => _isDark ? Colors.white70 : const Color(0xFF667085);

  @override
  void initState() {
    super.initState();

    if (widget.ketQua != null) {
      _ketQua = widget.ketQua;
    } else {
      _taiChiTiet();
    }

    if (widget.maBaiLam != null) {
      _taiGhiChu();
    }
  }

  // LẤY CHI TIẾT BÀI LÀM THEO MÃ
  Future<void> _taiChiTiet() async {
    if (widget.maBaiLam == null) {
      setState(() {
        _loi = 'Không tìm thấy mã bài làm.';
      });
      return;
    }

    setState(() {
      _dangTai = true;
      _loi = null;
    });

    try {
      final duLieu = await LamBaiViewModel.layChiTietXemLaiTheoMaBaiLam(
        widget.maBaiLam!,
      );

      if (!mounted) return;

      setState(() {
        _ketQua = duLieu;
        _dangTai = false;
        _loi = null;
      });
    } catch (e) {
      debugPrint('Lỗi tải chi tiết bài làm: $e');

      if (!mounted) return;

      setState(() {
        _loi = 'Không thể tải chi tiết bài làm.';
        _dangTai = false;
      });
    }
  }

  // LẤY GHI CHÚ THEO MÃ BÀI LÀM
  Future<void> _taiGhiChu() async {
    if (widget.maBaiLam == null) return;

    setState(() {
      _dangTaiGhiChu = true;
    });

    try {
      final ghiChu = await LamBaiViewModel.layGhiChuTheoMaBaiLam(
        widget.maBaiLam!,
      );

      if (!mounted) return;

      setState(() {
        _noiDungGhiChu = ghiChu;
        _dangTaiGhiChu = false;
      });
    } catch (e) {
      debugPrint('Lỗi tải ghi chú: $e');

      if (!mounted) return;

      setState(() {
        _noiDungGhiChu = null;
        _dangTaiGhiChu = false;
      });
    }
  }

  // LỌC CÂU HỎI
  List<dynamic> get _danhSachLoc {
    final kq = _ketQua;

    if (kq == null) return [];

    if (_boLoc == 1) {
      return kq.chiTiet.where((item) => item.laDapAnDung).toList();
    }

    if (_boLoc == 2) {
      return kq.chiTiet.where((item) => !item.laDapAnDung).toList();
    }

    return kq.chiTiet;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _nen,
      appBar: AppBar(
        backgroundColor: _nenThe,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, color: _mauChu),
        ),
        title: Text(
          'Chi tiết bài làm',
          style: TextStyle(
            color: _mauChu,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_dangTai) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loi != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(
                _loi!,
                textAlign: TextAlign.center,
                style: TextStyle(color: _mauChu),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _taiChiTiet,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (_ketQua == null) {
      return Center(
        child: Text(
          'Không có dữ liệu bài làm.',
          style: TextStyle(color: _mauChu),
        ),
      );
    }

    final kq = _ketQua!;
    final phut = kq.thoiGianHoanThanh.inMinutes;
    final giay = kq.thoiGianHoanThanh.inSeconds % 60;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildTongQuan(kq, phut, giay),
              const SizedBox(height: 20),

              Text(
                'Chi tiết câu trả lời',
                style: TextStyle(
                  color: _mauChu,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              _buildTabLoc(),

              const SizedBox(height: 14),

              if (_danhSachLoc.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(25),
                  child: Center(
                    child: Text(
                      'Không có câu hỏi trong mục này.',
                      style: TextStyle(color: _mauPhu),
                    ),
                  ),
                )
              else
                ..._danhSachLoc.asMap().entries.map((entry) {
                  return _buildCauHoi(entry.value, entry.key);
                }),
            ],
          ),
        ),
      ],
    );
  }

  // TỔNG QUAN KẾT QUẢ
  Widget _buildTongQuan(KetQuaVongThi kq, int phut, int giay) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _nenThe,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.emoji_events, size: 48, color: Colors.orange),

          const SizedBox(height: 8),

          Text(
            kq.danhGiaXepLoai,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Thời gian làm bài: ${phut} phút ${giay} giây',
            style: TextStyle(color: _mauPhu, fontSize: 14),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildThongKe(
                  '${kq.soCauDung}',
                  'Câu đúng',
                  Colors.green,
                  Icons.check_circle,
                ),
              ),
              Expanded(
                child: _buildThongKe(
                  '${kq.soCauSai}',
                  'Câu sai',
                  Colors.red,
                  Icons.cancel,
                ),
              ),
              Expanded(
                child: _buildThongKe(
                  '${kq.tongSoCau}',
                  'Tổng câu',
                  Colors.blue,
                  Icons.help,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Độ chính xác',
                style: TextStyle(color: _mauChu, fontWeight: FontWeight.w600),
              ),
              Text(
                '${kq.tyLeChinhXac.toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (kq.tyLeChinhXac / 100).clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: _isDark
                  ? Colors.white12
                  : const Color(0xFFE5E7EB),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            ),
          ),

          const SizedBox(height: 22),

          // ĐÁNH GIÁ BÀI THI
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _nenThe,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF1DFA7), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.star_border_rounded, size: 19, color: _mauChu),
                    const SizedBox(width: 6),
                    Text(
                      'ĐÁNH GIÁ BÀI THI',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: _mauChu,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 60),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _isDark ? const Color(0xFF181A20) : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: const Color(0xFFE0E7F0)),
                  ),
                  child: _dangTaiGhiChu
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Text(
                          _noiDungGhiChu?.isNotEmpty == true
                              ? _noiDungGhiChu!
                              : 'Chưa có đánh giá cho bài làm này.',
                          style: TextStyle(
                            fontSize: 12,
                            color: _noiDungGhiChu == null
                                ? const Color(0xFF9AA6BB)
                                : _mauChu,
                            height: 1.5,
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

  Widget _buildThongKe(
    String soLuong,
    String tieuDe,
    Color mau,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: mau, size: 23),
        const SizedBox(height: 5),
        Text(
          soLuong,
          style: TextStyle(
            color: mau,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(tieuDe, style: TextStyle(color: _mauPhu, fontSize: 12)),
      ],
    );
  }

  // TAB LỌC TẤT CẢ - ĐÚNG - SAI
  Widget _buildTabLoc() {
    return Row(
      children: [
        Expanded(child: _tabLoc('Tất cả', 0)),
        const SizedBox(width: 8),
        Expanded(child: _tabLoc('Đúng', 1)),
        const SizedBox(width: 8),
        Expanded(child: _tabLoc('Sai', 2)),
      ],
    );
  }

  Widget _tabLoc(String ten, int giaTri) {
    final dangChon = _boLoc == giaTri;

    return GestureDetector(
      onTap: () {
        setState(() {
          _boLoc = giaTri;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: dangChon ? const Color(0xFF2879E8) : _nenThe,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: dangChon
                ? const Color(0xFF2879E8)
                : (_isDark ? Colors.white12 : const Color(0xFFE0E4EA)),
          ),
        ),
        child: Center(
          child: Text(
            ten,
            style: TextStyle(
              color: dangChon ? Colors.white : _mauChu,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // HIỂN THỊ CHI TIẾT TỪNG CÂU HỎI
  Widget _buildCauHoi(dynamic item, int index) {
    final cauHoi = item.cauHoi;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _nenThe,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isDark ? Colors.white12 : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Câu ${index + 1}',
                  style: TextStyle(
                    color: _mauChu,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: item.laDapAnDung
                      ? Colors.green.withOpacity(0.12)
                      : Colors.red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.laDapAnDung ? 'Chính xác' : 'Chưa chính xác',
                  style: TextStyle(
                    color: item.laDapAnDung ? Colors.green : Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (cauHoi.tenChuDe != null && cauHoi.tenChuDe.toString().isNotEmpty)
            Text(
              cauHoi.tenChuDe,
              style: const TextStyle(
                color: Color(0xFF2879E8),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),

          const SizedBox(height: 6),

          Text(
            cauHoi.noiDung,
            style: TextStyle(
              color: _mauChu,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          ...cauHoi.danhSachDapAn.map<Widget>((dapAn) {
            final laDapAnDung = dapAn.maDapAn == cauHoi.maDapAnDung;

            final laDapAnDaChon = dapAn.maDapAn == item.maDapAnDaChon;

            Color mauNen = _nenThe;
            Color mauVien = _isDark ? Colors.white24 : const Color(0xFFE0E4EA);
            Color mauChuDapAn = _mauChu;
            IconData? icon;

            if (laDapAnDung) {
              mauNen = Colors.green.withOpacity(0.10);
              mauVien = Colors.green;
              mauChuDapAn = Colors.green;
              icon = Icons.check_circle;
            } else if (laDapAnDaChon) {
              mauNen = Colors.red.withOpacity(0.10);
              mauVien = Colors.red;
              mauChuDapAn = Colors.red;
              icon = Icons.cancel;
            }

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mauNen,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: mauVien),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      dapAn.noiDung,
                      style: TextStyle(color: mauChuDapAn, fontSize: 14),
                    ),
                  ),
                  if (icon != null) Icon(icon, color: mauChuDapAn, size: 19),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: Colors.blue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.laDapAnDung
                      ? 'Bạn đã chọn đáp án đúng.'
                      : 'Đáp án đúng được đánh dấu màu xanh.',
                  style: TextStyle(color: _mauPhu, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
