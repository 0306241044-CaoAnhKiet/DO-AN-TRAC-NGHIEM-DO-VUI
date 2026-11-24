import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ung_dung_do_vui/models/dap_an.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/lam_bai_viewmodel.dart';

import '../../viewmodels/nguoi_dung/diem_danh_viewmodel.dart';
import '../../viewmodels/nguoi_dung/kham_pha_viewmodel.dart';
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

class _ManHinhLamBaiState extends State<ManHinhLamBai>
    with WidgetsBindingObserver {
  static const int _gioiHanRoiUngDung = 3;

  late final LamBaiViewModel _viewModel;

  bool _dangGiamSatGianLan = false;
  bool _daRoiUngDung = false;
  bool _dangHienHopThoaiCanhBao = false;
  int _soLanViPham = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _viewModel = LamBaiViewModel(
      maChuDe: widget.maChuDe,
      tieuDeHienThi: widget.tieuDeHienThi,
    );

    _viewModel.onHetGio = () {
      if (!mounted) return;
      _thucHienNopBai();
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hienHopThoaiQuyDinhBanDau();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _khoiPhucCheDoManHinh();
    _viewModel.dispose();
    super.dispose();
  }

  // ==================== CHỐNG GIAN LẬN ====================

  // BẬT TOÀN MÀN HÌNH
  Future<void> _batCheDoToanManHinh() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  // KHÔI PHỤC GIAO DIỆN MÀN HÌNH
  Future<void> _khoiPhucCheDoManHinh() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  // THEO DÕI TRẠNG THÁI ỨNG DỤNG
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_dangGiamSatGianLan || _viewModel.dangNopBai || !mounted) {
      return;
    }

    if (state == AppLifecycleState.paused) {
      if (!_daRoiUngDung) {
        _daRoiUngDung = true;
        _soLanViPham++;
      }
    } else if (state == AppLifecycleState.resumed) {
      _batCheDoToanManHinh();

      if (_daRoiUngDung) {
        _daRoiUngDung = false;

        if (_soLanViPham >= _gioiHanRoiUngDung) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFFDC2626),
              content: Text(
                'Bạn đã rời khỏi màn hình làm bài quá 3 lần. '
                'Hệ thống tự động nộp bài!',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              duration: Duration(seconds: 3),
            ),
          );

          _thucHienNopBai();
        } else {
          _hienCanhBaoRoiUngDung();
        }
      }
    }
  }

  // HIỂN THỊ QUY ĐỊNH TRƯỚC KHI LÀM BÀI
  Future<void> _hienHopThoaiQuyDinhBanDau() async {
    final bool? dongYBatDau = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(Icons.shield_rounded, color: Color(0xFF1D63D8), size: 25),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Chế độ chống gian lận',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Để đảm bảo tính công bằng cho bài làm, '
                'hệ thống áp dụng các quy định sau:',
                style: TextStyle(fontSize: 13.5, height: 1.4),
              ),
              SizedBox(height: 12),
              Text('• Chiếm toàn màn hình trong quá trình làm bài.'),
              SizedBox(height: 8),
              Text('• Không cho phép bôi đen và sao chép nội dung.'),
              SizedBox(height: 8),
              Text(
                '• Thoát ứng dụng hoặc chuyển sang ứng dụng khác '
                'sẽ bị tính là vi phạm.',
              ),
              SizedBox(height: 8),
              Text('• Vi phạm đủ 3 lần, hệ thống tự động nộp bài.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Quay lại',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D63D8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'Bắt đầu làm bài',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;

    if (dongYBatDau == true) {
      setState(() {
        _dangGiamSatGianLan = true;
      });

      await _batCheDoToanManHinh();
    } else {
      _viewModel.onHetGio = null;
      Navigator.of(context).pop();
    }
  }

  // HIỂN THỊ CẢNH BÁO KHI RỜI ỨNG DỤNG
  Future<void> _hienCanhBaoRoiUngDung() async {
    if (_dangHienHopThoaiCanhBao || !mounted) return;

    _dangHienHopThoaiCanhBao = true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFDC2626),
                size: 26,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Cảnh báo gian lận!',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Hệ thống phát hiện bạn vừa rời khỏi màn hình làm bài '
            '(Lần $_soLanViPham/$_gioiHanRoiUngDung).\n\n'
            'Vui lòng ở lại trong ứng dụng cho đến khi hoàn thành bài thi. '
            'Nếu vi phạm đủ 3 lần, hệ thống sẽ tự động nộp bài!',
            style: const TextStyle(height: 1.4),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'Tôi đã hiểu',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );

    _dangHienHopThoaiCanhBao = false;
  }

  // CHẶN SAO CHÉP NỘI DUNG
  void _chanSaoChepNoiDung() {
    Clipboard.setData(const ClipboardData(text: ''));

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFFDC2626),
        content: Text(
          'Không được phép sao chép nội dung trong quá trình làm bài!',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ==================== THOÁT BÀI ====================

  Future<void> _xacNhanThoatBai() async {
    final bool? dongYThoat = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Bạn muốn thoát?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Nếu thoát bây giờ, bài làm hiện tại sẽ bị hủy '
          'và không được lưu kết quả.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Tiếp tục',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF6B6B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Thoát',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (dongYThoat == true && mounted) {
      _dangGiamSatGianLan = false;
      _viewModel.onHetGio = null;

      await _khoiPhucCheDoManHinh();

      if (!mounted) return;

      Navigator.of(context).pop();
    }
  }

  // ==================== TRỢ GIÚP 50/50 ====================

  void _xuLy5050() {
    final bool thanhCong = _viewModel.suDung5050();

    if (!thanhCong) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.daDung5050
                ? 'Bạn đã sử dụng quyền trợ giúp 50/50 rồi!'
                : 'Không thể dùng 50/50 sau khi đã chọn đáp án!',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // ==================== CHUYỂN CÂU ====================

  Future<void> _xuLyCauTiepTheo() async {
    if (_viewModel.dangNopBai) return;

    if (!_viewModel.daTraLoiCauHienTai) {
      final bool? boQua = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Cảnh báo bỏ câu hỏi',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFFDC2626),
            ),
          ),
          content: const Text(
            'Bạn chưa chọn đáp án! Nếu vẫn bỏ qua, hệ thống sẽ xử thua '
            'ngay lập tức và kết thúc bài làm. Bạn có chắc chắn không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Ở lại chọn',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'Vẫn bỏ qua',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );

      if (boQua == true && mounted) {
        await _thucHienNopBai();
      }

      return;
    }

    final bool conCauTiep = _viewModel.chuyenCauTiepTheo();

    if (!conCauTiep) {
      await _xuLyNopBai();
    }
  }

  // ==================== XỬ LÝ NỘP BÀI ====================

  Future<void> _xuLyNopBai() async {
    if (_viewModel.dangNopBai) return;

    final int soCauChuaLam = _viewModel.soCauChuaLamHienTai;

    if (soCauChuaLam > 0) {
      final String noiDungCanhBao = [
        'Bạn còn',
        soCauChuaLam.toString(),
        'câu hỏi chưa làm. Nếu nộp bài ngay sẽ bị xử thua '
            '(bị trừ điểm theo số câu chưa làm). '
            'Bạn có chắc chắn muốn nộp bài không?',
      ].join(' ');

      final bool? dongYNop = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Còn câu hỏi chưa làm',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFFDC2626),
            ),
          ),
          content: Text(noiDungCanhBao),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Quay lại làm tiếp',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'Xác nhận nộp',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );

      if (dongYNop == true && mounted) {
        await _thucHienNopBai();
      }

      return;
    }

    if (_viewModel.thoiGianConLai > 0) {
      final String noiDungNopSom = [
        'Bạn còn',
        _viewModel.chuoiThoiGianConLai,
        'phút, xác nhận nộp bài sớm?',
      ].join(' ');

      final bool? dongYNopSom = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Xác nhận nộp bài sớm',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(noiDungNopSom),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(
                'Hủy',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D63D8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(
                'Xác nhận nộp',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );

      if (dongYNopSom == true && mounted) {
        await _thucHienNopBai();
      }

      return;
    }

    await _thucHienNopBai();
  }

  // ==================== THỰC HIỆN NỘP BÀI ====================

  Future<void> _thucHienNopBai() async {
    if (_viewModel.dangNopBai) return;

    _dangGiamSatGianLan = false;

    final ketQua = await _viewModel.nopBai();

    if (!mounted) return;

    DiemDanhViewModel.instance.congDiemSauKhiThi(ketQua.tongDiemDatDuoc);

    KhamPhaViewModel.instance.ghiNhanThanhTich(
      tenChuDe: widget.tieuDeHienThi,
      diemDatDuoc: ketQua.tongDiemDatDuoc,
    );

    await _khoiPhucCheDoManHinh();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ManHinhKetQua(ketQua: ketQua)),
    );
  }

  // ==================== GIAO DIỆN ====================

  @override
  Widget build(BuildContext context) {
    return SelectionContainer.disabled(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _xacNhanThoatBai();
        },
        child: Scaffold(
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
              onPressed: _xacNhanThoatBai,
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
              if (_viewModel.dangTai) {
                return const Center(child: CircularProgressIndicator());
              }

              if (_viewModel.thongBaoLoi != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _viewModel.thongBaoLoi!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _viewModel.taiDanhSachCauHoi,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final cauHoi = _viewModel.cauHienTai;

              if (cauHoi == null) {
                return const Center(
                  child: Text(
                    'Chủ đề này chưa có câu hỏi trong cơ sở dữ liệu.',
                  ),
                );
              }

              final int? indexDaChon = _viewModel.dapAnDaChonHienTai;

              final bool daTraLoi = _viewModel.daTraLoiCauHienTai;

              final bool du20Cau =
                  _viewModel.tongSoCau == 20 &&
                  _viewModel.soCauChuaLamHienTai == 0;

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                      child: Column(
                        children: [
                          // THANH TIẾN ĐỘ
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: _viewModel.tienDoPhanTram,
                                    minHeight: 11,
                                    backgroundColor: const Color(0xFFD1D5DB),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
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

                          // THỜI GIAN VÀ TRỢ GIÚP 50/50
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
                                onTap: _xuLy5050,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _viewModel.daDung5050
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF2575E6),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.filter_2_rounded,
                                        color: Color(0xFFFACC15),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        _viewModel.daDung5050
                                            ? '50/50 (0/1)'
                                            : '50/50 (1/1)',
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

                          // NỘI DUNG CÂU HỎI
                          GestureDetector(
                            onLongPress: _chanSaoChepNoiDung,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE5E5E5),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFF334155),
                                  width: 1.1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Câu ${_viewModel.cauHienTaiIndex + 1}: ${cauHoi.noiDung}',
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        height: 1.4,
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
                            ),
                          ),

                          const SizedBox(height: 14),

                          // TIÊU ĐỀ CHỌN ĐÁP ÁN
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

                          // DANH SÁCH ĐÁP ÁN
                          ...List.generate(cauHoi.danhSachDapAn.length, (
                            index,
                          ) {
                            if (_viewModel.laDapAnBiAn5050(index)) {
                              return const SizedBox.shrink();
                            }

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
                                onLongPress: _chanSaoChepNoiDung,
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
                                        color: Colors.black.withValues(
                                          alpha: 0.06,
                                        ),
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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

                  // NÚT CHUYỂN CÂU VÀ NỘP BÀI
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
                              onPressed: _viewModel.dangNopBai
                                  ? null
                                  : _xuLyCauTiepTheo,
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
                              onPressed: (_viewModel.dangNopBai || !du20Cau)
                                  ? null
                                  : _xuLyNopBai,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF6B6B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                elevation: 2,
                              ),
                              child: Text(
                                _viewModel.dangNopBai
                                    ? 'ĐANG LƯU...'
                                    : 'NỘP BÀI',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13.5,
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
        ),
      ),
    );
  }
}
