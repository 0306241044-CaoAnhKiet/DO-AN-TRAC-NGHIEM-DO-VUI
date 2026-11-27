
import 'package:flutter/material.dart';

import '../../viewmodels/nguoi_dung/kham_pha_viewmodel.dart';
import 'man_hinh_lam_bai.dart';

class ManHinhDanhSachChuDe extends StatefulWidget {
  final String tenNguoiDung;
  final int tongDiem;
  final void Function(MucChuDeKhamPha chuDe)? onChonChuDe;

  const ManHinhDanhSachChuDe({
    super.key,
    this.tenNguoiDung = '',
    this.tongDiem = 0,
    this.onChonChuDe,
  });

  @override
  State<ManHinhDanhSachChuDe> createState() => _ManHinhDanhSachChuDeState();
}

class _ManHinhDanhSachChuDeState extends State<ManHinhDanhSachChuDe> {
  final KhamPhaViewModel _khamPhaVM = KhamPhaViewModel.instance;

  final TextEditingController _timKiemController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _khamPhaVM.taiDanhSachChuDe();
      }
    });
  }

  @override
  void dispose() {
    _timKiemController.dispose();
    super.dispose();
  }

  void _xuLyVeTrangChinh() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    final bottomBar = context
        .findAncestorWidgetOfExactType<BottomNavigationBar>();

    bottomBar?.onTap?.call(0);
  }

  void _xuLyChonChuDe(MucChuDeKhamPha chuDe) {
    if (widget.onChonChuDe != null) {
      widget.onChonChuDe!(chuDe);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ManHinhLamBai(maChuDe: chuDe.id, tieuDeHienThi: chuDe.tenChuDe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _khamPhaVM,
      builder: (context, _) {
        final danhSachChuDe = _khamPhaVM.danhSachHienThi;

        return Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: SafeArea(
            child: Column(
              children: [
                _buildHeaderTieuDe(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await _khamPhaVM.taiDanhSachChuDe();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: _xuLyVeTrangChinh,
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 13,
                                    color: Color(0xFF1677FF),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Về trang chính',
                                    style: TextStyle(
                                      color: Color(0xFF1677FF),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildThanhTimKiem(),
                          const SizedBox(height: 12),
                          _buildDanhSachBoLoc(),
                          const SizedBox(height: 16),
                          const Row(
                            children: [
                              Icon(
                                Icons.grid_view_rounded,
                                color: Color(0xFF1677FF),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Tất cả chủ đề',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          if (_khamPhaVM.dangTai)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (_khamPhaVM.loiKetNoi != null)
                            _buildLoiKetNoi()
                          else if (danhSachChuDe.isEmpty)
                            _buildDanhSachTrong()
                          else
                            ...danhSachChuDe.map(
                              (chuDe) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildTheChuDe(chuDe),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoiKetNoi() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.red, size: 36),
          const SizedBox(height: 10),
          Text(
            _khamPhaVM.loiKetNoi ?? 'Không thể tải dữ liệu.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFDC2626)),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _khamPhaVM.dangTai
                ? null
                : () => _khamPhaVM.taiDanhSachChuDe(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildDanhSachTrong() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        'Không tìm thấy chủ đề phù hợp.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF64748B)),
      ),
    );
  }

  Widget _buildHeaderTieuDe() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Text(
        'DANH SÁCH CHỦ ĐỀ',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  Widget _buildThanhTimKiem() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _timKiemController,
        onChanged: (value) {
          _khamPhaVM.capNhatTimKiem(value);
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: 'Tìm chủ đề, mã chủ đề...',
          hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF475569),
          ),
          suffixIcon: _timKiemController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    _timKiemController.clear();
                    _khamPhaVM.capNhatTimKiem('');
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _buildDanhSachBoLoc() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _khamPhaVM.danhSachBoLoc.map((boLoc) {
          final dangChon = _khamPhaVM.boLocDangChon == boLoc;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(boLoc),
              selected: dangChon,
              onSelected: (_) => _khamPhaVM.chonBoLoc(boLoc),
              selectedColor: const Color(0xFF1D6CE0),
              backgroundColor: Colors.white,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: dangChon ? Colors.white : const Color(0xFF334155),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: dangChon
                      ? const Color(0xFF1D6CE0)
                      : const Color(0xFFE2E8F0),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTheChuDe(MucChuDeKhamPha chuDe) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFCBD5E1).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF1D6CE0),
            ),
            child: Icon(chuDe.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chuDe.tenChuDe,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Mã chủ đề: ${chuDe.id}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.quiz_rounded,
                      color: Color(0xFFEF4444),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${chuDe.soCauHoi} câu hỏi',
                      style: const TextStyle(
                        color: Color(0xFFDC2626),
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () => _xuLyChonChuDe(chuDe),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D6CE0),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Chọn chủ đề >',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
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
  }
}