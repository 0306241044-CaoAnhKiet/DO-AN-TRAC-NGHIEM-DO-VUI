import 'package:flutter/material.dart';
import '../../models/chu_de.dart';
import '../../viewmodels/nguoi_dung/chu_de_viewmodel.dart';
import '../../viewmodels/nguoi_dung/diem_danh_viewmodel.dart';
import 'man_hinh_diem_danh.dart';
import 'man_hinh_lam_bai.dart';

class ManHinhDanhSachChuDe extends StatefulWidget {
  final String? chuDeKhoiTao;
  final int lanChon;
  final VoidCallback? onBackToHome;

  const ManHinhDanhSachChuDe({
    super.key,
    this.chuDeKhoiTao,
    this.lanChon = 0,
    this.onBackToHome,
  });

  @override
  State<ManHinhDanhSachChuDe> createState() => _ManHinhDanhSachChuDeState();
}

class _ManHinhDanhSachChuDeState extends State<ManHinhDanhSachChuDe> {
  final TextEditingController _timKiemController = TextEditingController();
  final ChuDeViewModel _viewModel = ChuDeViewModel.instance;
  final DiemDanhViewModel _diemDanhVM = DiemDanhViewModel.instance;

  @override
  void initState() {
    super.initState();
    _viewModel.chonChuDe(widget.chuDeKhoiTao);
  }

  @override
  void didUpdateWidget(covariant ManHinhDanhSachChuDe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lanChon != oldWidget.lanChon) {
      _viewModel.chonChuDe(widget.chuDeKhoiTao);
    }
  }

  @override
  void dispose() {
    _timKiemController.dispose();
    super.dispose();
  }

  void _moManHinhLamBai(ChuDe chuDe) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ManHinhLamBai(
          maChuDe: chuDe.maChuDe,
          tieuDeHienThi: chuDe.tenHienThi,
        ),
      ),
    );
  }

  void _moManHinhDiemDanh() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ManHinhDiemDanh()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final ChuDe? chuDeGoiY = _viewModel.chuDeGoiY;
            final List<ChuDe> danhSachHienThi = _viewModel.danhSachDaLoc;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                  const SizedBox(height: 12),
                  _buildFilterChips(),
                  if (chuDeGoiY != null) ...[
                    const SizedBox(height: 16),
                    _buildFeaturedCard(
                      chuDeGoiY,
                      _viewModel.soLanLamTheoChuDe[chuDeGoiY.maChuDe] ?? 0,
                      _viewModel.diemCaoNhatTheoChuDe[chuDeGoiY.maChuDe] ?? 0,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(
                        Icons.grid_view_rounded,
                        color: Color(0xFF1D4ED8),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Tất cả chủ đề',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      if (_viewModel.chuDeDangChon != null)
                        GestureDetector(
                          onTap: () => _viewModel.chonChuDe(null),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBEAFE),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Đang chọn: ${_viewModel.chuDeDangChon}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.close_rounded,
                                  size: 14,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (danhSachHienThi.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: Text(
                          'Không tìm thấy chủ đề phù hợp.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    )
                  else
                    ...danhSachHienThi.map((chuDe) {
                      final bool isSelected =
                          _viewModel.chuDeDangChon == chuDe.maChuDe;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTopicItemCard(chuDe, isSelected),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            color: Color(0xFF0F172A),
            size: 26,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Xin chào,',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Nguyễn Văn A',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: _moManHinhDiemDanh,
          child: ListenableBuilder(
            listenable: _diemDanhVM,
            builder: (context, _) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFF59E0B),
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_diemDanhVM.tongDiem}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _timKiemController,
        onChanged: _viewModel.capNhatTuKhoa,
        style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
        decoration: const InputDecoration(
          hintText: 'Tìm chủ đề, từ khóa...',
          hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF1E293B)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 11, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final boLoc = _viewModel.boLoc;
    return Row(
      children: List.generate(boLoc.length, (index) {
        final tenLoc = boLoc[index];
        final isSelected = _viewModel.boLocDangChon == tenLoc;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < boLoc.length - 1 ? 8 : 0),
            child: GestureDetector(
              onTap: () => _viewModel.chonBoLoc(tenLoc),
              child: Container(
                height: 34,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF2575E6) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tenLoc,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color:
                          isSelected ? Colors.white : const Color(0xFF2575E6),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFeaturedCard(
    ChuDe chuDe,
    int soLanLam,
    int diemCaoNhat,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Gợi ý riêng cho bạn',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2563EB),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: chuDe.mauDoKhoNen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  chuDe.doKho,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: chuDe.mauDoKhoChu,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: chuDe.mauIconNen,
                  shape: BoxShape.circle,
                ),
                child: Icon(chuDe.icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chuDe.tenHienThi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Đã làm $soLanLam lần • Điểm cao nhất: $diemCaoNhat điểm',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${chuDe.soCauMacDinh} câu hỏi',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.circle,
                          size: 8,
                          color: Color(0xFF1E293B),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${chuDe.thoiGianPhut} phút',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: () => _moManHinhLamBai(chuDe),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2575E6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(23),
                ),
                elevation: 2,
              ),
              child: const Text(
                'LÀM BÀI NGAY !',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicItemCard(ChuDe chuDe, bool isSelected) {
    return GestureDetector(
      onTap: () => _viewModel.chonChuDe(chuDe.maChuDe),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDBEAFE) : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? const Color(0xFF2575E6) : Colors.transparent,
            width: 1.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: chuDe.mauIconNen,
                shape: BoxShape.circle,
              ),
              child: Icon(chuDe.icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chuDe.tenHienThi,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: chuDe.mauDoKhoNen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          chuDe.doKho,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: chuDe.mauDoKhoChu,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chuDe.moTa,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${chuDe.soCauMacDinh} câu hỏi',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.circle,
                        size: 7,
                        color: Color(0xFF1E293B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${chuDe.thoiGianPhut} phút',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 38,
                    child: ElevatedButton(
                      onPressed: () => _moManHinhLamBai(chuDe),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2575E6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(19),
                        ),
                        elevation: 1,
                      ),
                      child: const Text(
                        'Vào Thi Ngay>',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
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
    );
  }
}