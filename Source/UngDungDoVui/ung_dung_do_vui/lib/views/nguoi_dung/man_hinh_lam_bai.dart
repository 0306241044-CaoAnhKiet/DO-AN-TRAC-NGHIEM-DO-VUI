import 'package:flutter/material.dart';
import '../../models/dap_an.dart';
import '../../viewmodels/nguoi_dung/lam_bai_viewmodel.dart';
import 'man_hinh_ket_qua.dart';

class ManHinhLamBai extends StatefulWidget {
  final String maChuDe;
  final String tieuDeHienThi;

  const ManHinhLamBai({
    super.key,
    required this.maChuDe,
    required this.tieuDeHienThi,
  });

  @override
  State<ManHinhLamBai> createState() => _ManHinhLamBaiState();
}

class _ManHinhLamBaiState extends State<ManHinhLamBai> {
  late final LamBaiViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LamBaiViewModel(
      maChuDe: widget.maChuDe,
      tieuDeHienThi: widget.tieuDeHienThi,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _xuLyGoiY() {
    final bool thanhCong = _viewModel.suDungGoiY();
    if (!thanhCong) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn đã dùng gợi ý ở câu này hoặc hết lượt gợi ý!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _xuLyCauTiepTheo() {
    final bool conCauTiep = _viewModel.chuyenCauTiepTheo();
    if (!conCauTiep) {
      _xuLyNopBai();
    }
  }

  void _xuLyNopBai() {
    final ketQua = _viewModel.nopBai();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ManHinhKetQua(ketQua: ketQua),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E5E5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.tieuDeHienThi.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final cauHoi = _viewModel.cauHienTai;
          final int? indexDaChon = _viewModel.dapAnDaChonHienTai;
          final bool daTraLoi = _viewModel.daTraLoiCauHienTai;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  child: Column(
                    children: [
                      // Thanh tiến độ + số câu 11/30
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: _viewModel.tienDoPhanTram,
                                minHeight: 11,
                                backgroundColor: const Color(0xFFD1D5DB),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF1D63D8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_viewModel.cauHienTaiIndex + 1}/${_viewModel.tongSoCau}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Pill thời gian đỏ + nút gợi ý bóng đèn xanh dương
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF6B6B),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _viewModel.chuoiThoiGianConLai,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _xuLyGoiY,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2575E6),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lightbulb_rounded,
                                    color: Color(0xFFFACC15),
                                    size: 16,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${_viewModel.soLanDungGoiY}/${_viewModel.toiDaGoiY}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Khung nội dung câu hỏi + điểm + hình minh họa
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E5E5),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFF334155),
                            width: 1.1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Câu ${_viewModel.cauHienTaiIndex + 1}: ${cauHoi.noiDung}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.35,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black,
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
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF475569),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: Color(0xFFF59E0B),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        '+${cauHoi.diemThuong}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: Container(
                                width: 200,
                                height: 112,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF451A03),
                                      Color(0xFF92400E),
                                      Color(0xFFD97706),
                                    ],
                                  ),
                                ),
                                child: const Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      Icons.wb_incandescent_rounded,
                                      color: Color(0xFFFEF08A),
                                      size: 54,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_viewModel.daHienGoiYOCauHienTai) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF9C3),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFF59E0B),
                                  ),
                                ),
                                child: Text(
                                  'Gợi ý: ${cauHoi.goiY}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF854D0E),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Đường kẻ "--- Chọn đáp án ---"
                      const Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: Color(0xFF64748B),
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'Chọn đáp án',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: Color(0xFF64748B),
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Danh sách 4 đáp án A, B, C, D
                      ...List.generate(cauHoi.danhSachDapAn.length, (index) {
                        final DapAn dapAn = cauHoi.danhSachDapAn[index];
                        final bool laDaChon = indexDaChon == index;
                        final bool laDapAnDung = dapAn.laDapAnDung;

                        Color bgColor = const Color(0xFFCBD5E1);
                        String? nhanTrangThai;

                        if (daTraLoi) {
                          if (laDapAnDung) {
                            bgColor = const Color(0xFF86EFAC);
                            nhanTrangThai = 'Đáp án đúng';
                          } else if (laDaChon && !laDapAnDung) {
                            bgColor = const Color(0xFFEF6B6B);
                            nhanTrangThai = 'Đã chọn';
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _viewModel.chonDapAn(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE2E8F0),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      dapAn.kyHieu,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      dapAn.noiDung,
                                      style: const TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  if (nhanTrangThai != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFF334155),
                                        ),
                                      ),
                                      child: Text(
                                        nhanTrangThai,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black,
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

              // Thanh đáy: Câu tiếp theo >> & NỘP BÀI
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _xuLyCauTiepTheo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D63D8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            'Câu tiếp theo >>',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _xuLyNopBai,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF6B6B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            elevation: 2,
                          ),
                          child: const Text(
                            'NỘP BÀI',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}