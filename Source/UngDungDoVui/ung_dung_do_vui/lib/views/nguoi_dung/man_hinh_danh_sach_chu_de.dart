import 'package:flutter/material.dart';
import '../../viewmodels/nguoi_dung/kham_pha_viewmodel.dart';
<<<<<<< HEAD
import '../../viewmodels/nguoi_dung/lam_bai_viewmodel.dart';
=======
>>>>>>> future/danhsachchude
import 'man_hinh_lam_bai.dart';

class ManHinhDanhSachChuDe extends StatefulWidget {
  final String tenNguoiDung;
  final int tongDiem;
  final void Function(MucChuDeKhamPha chuDe)? onChonChuDe;

  const ManHinhDanhSachChuDe({
    super.key,
    this.tenNguoiDung = 'Đặng Hoàng Anh',
    this.tongDiem = 1250,
    this.onChonChuDe,
  });

  @override
  State<ManHinhDanhSachChuDe> createState() => _ManHinhDanhSachChuDeState();
}

class _ManHinhDanhSachChuDeState extends State<ManHinhDanhSachChuDe> {
  final KhamPhaViewModel _khamPhaVM = KhamPhaViewModel.instance;
  final TextEditingController _timKiemController = TextEditingController();

  // MÀU SẮC SÁNG / TỐI
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _nen => _isDark ? const Color(0xFF181818) : const Color(0xFFF1F5F9);

  Color get _nenThe => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get _nenCard =>
      _isDark ? const Color(0xFF303030) : const Color(0xFFCBD5E1);

  Color get _chu => _isDark ? Colors.white : const Color(0xFF0F172A);

  Color get _chuPhu => _isDark ? Colors.white70 : const Color(0xFF64748B);

  Color get _chuMoTa => _isDark ? Colors.white70 : const Color(0xFF334155);

  Color get _vien =>
      _isDark ? const Color(0xFF424242) : const Color(0xFFE2E8F0);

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

  void _vaoThiChuDe(MucChuDeKhamPha chuDe) {
    if (widget.onChonChuDe != null) {
      widget.onChonChuDe!(chuDe);
      return;
    }
<<<<<<< HEAD

    LamBaiViewModel.instance.batDauBaiThi(
      chuDeId: chuDe.id,
      tenChuDe: chuDe.tenChuDe,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ManHinhLamBai()),
    );
  }

  Color _mauNenDoKho(String doKho) {
    switch (doKho) {
      case 'Dễ':
        return const Color(0xFF86EFAC);
      case 'Trung Bình':
        return const Color(0xFFFEF08A);
      case 'Khó':
      default:
        return const Color(0xFFF87171);
    }
  }

  Color _mauChuDoKho(String doKho) {
    switch (doKho) {
      case 'Dễ':
        return const Color(0xFF14532D);
      case 'Trung Bình':
        return const Color(0xFF713F12);
      case 'Khó':
      default:
        return const Color(0xFF7F1D1D);
    }
=======
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ManHinhLamBai(
          maChuDe: chuDe.id,
          tieuDeHienThi: chuDe.tenChuDe,
        ),
      ),
    );
>>>>>>> future/danhsachchude
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _khamPhaVM,
      builder: (context, _) {
        final danhSachChuDe = _khamPhaVM.danhSachHienThi;
        final goiY = _khamPhaVM.goiYRieng;

        return Scaffold(
          backgroundColor: _nen,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeaderUser(widget.tenNguoiDung, widget.tongDiem),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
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

                        const SizedBox(height: 14),

                        if (goiY != null) ...[
                          _buildTheGoiYRieng(goiY),
                          const SizedBox(height: 18),
                        ],

                        Row(
                          children: const [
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
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
<<<<<<< HEAD

                        if (danhSachChuDe.isEmpty)
=======
                        if (_khamPhaVM.dangTai)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (_khamPhaVM.loiKetNoi != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _khamPhaVM.loiKetNoi!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: _khamPhaVM.taiDanhSachChuDe,
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 18),
                                  label: const Text('Thử lại'),
                                ),
                              ],
                            ),
                          )
                        else if (danhSachChuDe.isEmpty)
>>>>>>> future/danhsachchude
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: _nenThe,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              'Không tìm thấy chủ đề phù hợp với từ khóa của bạn.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: _chuPhu),
                            ),
                          )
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderUser(String hoTen, int tongDiem) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _nenThe,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFF0F172A),
            child: Icon(Icons.person, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào,',
                  style: TextStyle(fontSize: 11, color: _chuPhu),
                ),
                Text(
                  hoTen,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _chu,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _isDark
                  ? const Color(0xFF383838)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  '$tongDiem',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: _chu,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThanhTimKiem() {
    return Container(
      decoration: BoxDecoration(
        color: _nenThe,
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
          setState(() {});
          _khamPhaVM.capNhatTimKiem(value);
        },
        style: TextStyle(color: _chu),
        decoration: InputDecoration(
          hintText: 'Tìm chủ đề, từ khóa...',
          hintStyle: TextStyle(color: _chuPhu, fontSize: 13),
          prefixIcon: Icon(Icons.search_rounded, color: _chuPhu),
          suffixIcon: _timKiemController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 18, color: _chuPhu),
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
              onSelected: (_) {
                _khamPhaVM.chonBoLoc(boLoc);
              },
              selectedColor: const Color(0xFF1D6CE0),
              backgroundColor: _nenThe,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: dangChon ? Colors.white : _chu,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: dangChon ? const Color(0xFF1D6CE0) : _vien,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTheGoiYRieng(MucChuDeKhamPha goiY) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _nenCard,
        borderRadius: BorderRadius.circular(22),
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
                  color: Color(0xFF1D4ED8),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              _buildNhanDoKho(goiY.doKho),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              _buildAvatarChuDe(goiY, kichThuoc: 68),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goiY.tenChuDe,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: _chu,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      _khamPhaVM.moTaThanhTichGoiY(goiY.id),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: _chuMoTa),
                    ),

                    const SizedBox(height: 6),

                    _buildThongTinCauHoiThoiGian(
                      goiY.soCauHoi,
                      goiY.thoiGianPhut,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton(
              onPressed: () => _vaoThiChuDe(goiY),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D6CE0),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: const Text(
                'LÀM BÀI NGAY !',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTheChuDe(MucChuDeKhamPha chuDe) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _nenCard,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          _buildAvatarChuDe(chuDe, kichThuoc: 64),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        chuDe.tenChuDe,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: _chu,
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),
                    _buildNhanDoKho(chuDe.doKho),
                  ],
                ),

                const SizedBox(height: 3),

                Text(
                  chuDe.moTa,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: _chuMoTa),
                ),

                const SizedBox(height: 5),

                _buildThongTinCauHoiThoiGian(
                  chuDe.soCauHoi,
                  chuDe.thoiGianPhut,
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () => _vaoThiChuDe(chuDe),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D6CE0),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Vào Thi Ngay>',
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

  Widget _buildAvatarChuDe(MucChuDeKhamPha chuDe, {required double kichThuoc}) {
    return Container(
      width: kichThuoc,
      height: kichThuoc,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: chuDe.mauGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(chuDe.icon, color: Colors.white, size: kichThuoc * 0.48),
    );
  }

  Widget _buildNhanDoKho(String doKho) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: _mauNenDoKho(doKho),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        doKho,
        style: TextStyle(
          color: _mauChuDoKho(doKho),
          fontWeight: FontWeight.w800,
          fontSize: 10.5,
        ),
      ),
    );
  }

  Widget _buildThongTinCauHoiThoiGian(int soCauHoi, int thoiGianPhut) {
    return Row(
      children: [
        const Icon(Icons.quiz_rounded, color: Color(0xFFEF4444), size: 14),
        const SizedBox(width: 4),

        Text(
          '$soCauHoi câu hỏi',
          style: const TextStyle(
            color: Color(0xFFDC2626),
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),

        const SizedBox(width: 8),

        const Icon(Icons.circle, size: 5, color: Color(0xFF94A3B8)),

        const SizedBox(width: 8),

        Flexible(
          child: Text(
            '$thoiGianPhut phút',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _chuMoTa,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
