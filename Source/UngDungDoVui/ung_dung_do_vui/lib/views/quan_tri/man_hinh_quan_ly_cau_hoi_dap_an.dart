
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ung_dung_do_vui/models/cau_hoi.dart';
import 'package:ung_dung_do_vui/models/chu_de.dart';
import 'dieu_huong_quan_tri.dart';
import 'package:ung_dung_do_vui/viewmodels/quan_tri/cau_hoi_viewmodel.dart';
import 'package:ung_dung_do_vui/viewmodels/quan_tri/chu_de_viewmodel.dart';

class ManHinhQuanLyCauHoiDapAn extends StatefulWidget {
  final Future<void> Function()? onDuLieuThayDoi;

  const ManHinhQuanLyCauHoiDapAn({
    super.key,
    this.onDuLieuThayDoi,
  });

  @override
  State<ManHinhQuanLyCauHoiDapAn> createState() =>
      _ManHinhQuanLyCauHoiDapAnState();
}

class _ManHinhQuanLyCauHoiDapAnState
    extends State<ManHinhQuanLyCauHoiDapAn> {
  static const Color xanh = Color(0xFF0A49B5);
  static const Color xanhButton = Color(0xFF1D6CE0);

  Color get nen => Theme.of(context).scaffoldBackgroundColor;
  Color get chuDam => Theme.of(context).colorScheme.onSurface;
  Color get chuPhu => Theme.of(context).colorScheme.onSurfaceVariant;

  Color get xanhNhat =>
      _dangToi ? const Color(0xFF1E3A5F) : const Color(0xFFD6E4FF);

  bool get _dangToi =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _mauThe => Theme.of(context).colorScheme.surface;

  Color get _mauNenPhu =>
      _dangToi ? const Color(0xFF263449) : const Color(0xFFF1F5F9);

  Color get _mauVien =>
      _dangToi ? const Color(0xFF293548) : const Color(0xFFE2E8F0);

  late final CauHoiViewModel cauHoiVM;
  late final ChuDeViewModel chuDeVM;

  final TextEditingController searchCtrl = TextEditingController();
  final ScrollController scrollCtrl = ScrollController();
final TextEditingController questionCtrl =
    TextEditingController();

final List<TextEditingController> optionCtrls =
    List.generate(4, (_) => TextEditingController());
  List<ChuDe> danhSachChuDe = [];

  bool dangTaiChuDe = false;
  bool dangXuLy = false;

  int? maChuDeDangLoc;
  Timer? searchDebounce;

  @override
  void initState() {
    super.initState();

    cauHoiVM = CauHoiViewModel();
    chuDeVM = ChuDeViewModel();

    _taiChuDe();
    cauHoiVM.taiDanhSach();

    searchCtrl.addListener(_xuLyTimKiem);
    scrollCtrl.addListener(_xuLyCuonDanhSach);
  }
@override
void dispose() {
  searchDebounce?.cancel();

  searchCtrl.dispose();
  scrollCtrl.dispose();

  questionCtrl.dispose();

  for (final controller in optionCtrls) {
    controller.dispose();
  }

  cauHoiVM.dispose();
  chuDeVM.dispose();

  super.dispose();
}
  // =========================================================
  // TẢI DANH SÁCH CHỦ ĐỀ
  // =========================================================

  Future<void> _taiChuDe() async {
    if (!mounted) return;

    setState(() {
      dangTaiChuDe = true;
    });

    try {
      final result = await chuDeVM.layDanhSachChuDe();

      if (!mounted) return;

      setState(() {
        danhSachChuDe = result;
      });
    } catch (e) {
      if (!mounted) return;

      _hienThongBao(
        'Không thể tải danh sách chủ đề: $e',
        loi: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          dangTaiChuDe = false;
        });
      }
    }
  }

  void _xuLyTimKiem() {
    searchDebounce?.cancel();

    searchDebounce = Timer(
      const Duration(milliseconds: 450),
      () {
        if (!mounted) return;

        cauHoiVM.timKiem(searchCtrl.text);
      },
    );
  }

  // =========================================================
  // TỰ ĐỘNG TẢI THÊM KHI CUỘN GẦN CUỐI
  // =========================================================

  void _xuLyCuonDanhSach() {
    if (!scrollCtrl.hasClients) return;

    final position = scrollCtrl.position;

    if (position.pixels >= position.maxScrollExtent - 350) {
      if (cauHoiVM.coTheTaiThem &&
          !cauHoiVM.dangTai &&
          !cauHoiVM.dangTaiThem) {
        cauHoiVM.taiTrangTiepTheo();
      }
    }
  }

  // =========================================================
  // LỌC THEO CHỦ ĐỀ
  // =========================================================

  Future<void> _locChuDe(int? maChuDe) async {
    setState(() {
      maChuDeDangLoc = maChuDe;
    });

    await cauHoiVM.locTheoChuDe(maChuDe);
  }

  // =========================================================
  // THÔNG BÁO
  // =========================================================

  void _hienThongBao(String noiDung, {bool loi = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(noiDung),
        backgroundColor:
            loi ? const Color(0xFFDC2626) : const Color(0xFF15803D),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // =========================================================
  // POPUP THÊM CÂU HỎI
  // =========================================================

  Future<void> _hienThiPopupThemCauHoi() async {
    if (danhSachChuDe.isEmpty) {
      _hienThongBao(
        'Bạn cần tạo chủ đề trước khi thêm câu hỏi.',
        loi: true,
      );
      return;
    }
questionCtrl.clear();

for (final controller in optionCtrls) {
  controller.clear();
}
    int? selectedMaChuDe =
        maChuDeDangLoc ?? danhSachChuDe.first.maChuDe;

    int correctAns = 0;
    bool dangLuu = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: _mauThe,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 24,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPopupHeader(
                      icon: Icons.add_circle,
                      title: 'Thêm Câu Hỏi Mới',
                      subtitle: 'Tạo câu hỏi cho ngân hàng đề thi',
                    ),

                    const SizedBox(height: 20),

                    _buildLabel('Chủ đề'),

                    const SizedBox(height: 8),

                    _buildTopicDropdown(
                      value: selectedMaChuDe,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedMaChuDe = value;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    _buildLabel('Nội dung câu hỏi'),

                    const SizedBox(height: 8),

                    _buildQuestionInput(
                      controller: questionCtrl,
                      maxLength: 300,
                      onChanged: () => setDialogState(() {}),
                    ),

                    const SizedBox(height: 16),

                    _buildAnswerTitle(),

                    const SizedBox(height: 10),

                    ...List.generate(4, (index) {
                      return _buildAnswerInput(
                        index: index,
                        controller: optionCtrls[index],
                        isCorrect: correctAns == index,
                        onSelect: () {
                          setDialogState(() {
                            correctAns = index;
                          });
                        },
                      );
                    }),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: _buildCancelButton(
                            onPressed: dangLuu
                                ? null
                                : () => Navigator.pop(dialogContext),
                            text: 'Hủy',
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _buildPrimaryButton(
                            text: 'Thêm câu hỏi',
                            icon: Icons.playlist_add_check,
                            loading: dangLuu,
                            onPressed: dangLuu
                                ? null
                                : () async {
                                    if (selectedMaChuDe == null) {
                                      _hienThongBao(
                                        'Vui lòng chọn chủ đề.',
                                        loi: true,
                                      );
                                      return;
                                    }

                                    if (questionCtrl.text.trim().isEmpty) {
                                      _hienThongBao(
                                        'Vui lòng nhập nội dung câu hỏi.',
                                        loi: true,
                                      );
                                      return;
                                    }

                                    if (optionCtrls.any(
                                      (controller) =>
                                          controller.text.trim().isEmpty,
                                    )) {
                                      _hienThongBao(
                                        'Vui lòng nhập đủ 4 đáp án.',
                                        loi: true,
                                      );
                                      return;
                                    }

                                    setDialogState(() {
                                      dangLuu = true;
                                    });

                                    try {
                                      final dapAn = List.generate(4, (index) {
                                        return {
                                          'noiDungDapAn':
                                              optionCtrls[index].text.trim(),
                                          'laDapAnDung':
                                              index == correctAns,
                                        };
                                      });

                                      await cauHoiVM.themCauHoi(
                                        maChuDe: selectedMaChuDe!,
                                        noiDungCauHoi:
                                            questionCtrl.text.trim(),
                                        dapAn: dapAn,
                                      );

                                      if (!mounted) return;

                                      await widget.onDuLieuThayDoi?.call();

                                      if (!mounted) return;

                                      Navigator.pop(dialogContext);
                                      _hienThongBao(
                                        'Thêm câu hỏi thành công.',
                                      );
                                    } catch (e) {
                                      setDialogState(() {
                                        dangLuu = false;
                                      });

                                      _hienThongBao(
                                        'Không thể thêm câu hỏi: $e',
                                        loi: true,
                                      );
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    
  }

  // =========================================================
  // POPUP SỬA CÂU HỎI
  // =========================================================

  Future<void> _hienThiPopupSuaCauHoi(CauHoi cauHoi) async {
   questionCtrl.text = cauHoi.noiDungCauHoi;

for (int index = 0; index < optionCtrls.length; index++) {
  optionCtrls[index].text =
      index < cauHoi.dapAn.length
          ? cauHoi.dapAn[index].noiDungDapAn
          : '';
}
    int? selectedMaChuDe = cauHoi.maChuDe;

    int correctAns = cauHoi.dapAn.indexWhere(
      (item) => item.laDapAnDung,
    );

    if (correctAns < 0 || correctAns > 3) {
      correctAns = 0;
    }

    bool dangLuu = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: _mauThe,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 24,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPopupHeader(
                      icon: Icons.edit,
                      title: 'Chỉnh Sửa Câu Hỏi',
                      subtitle: 'Mã câu hỏi: ${cauHoi.maCauHoi}',
                    ),

                    const SizedBox(height: 20),

                    _buildLabel('Chủ đề'),

                    const SizedBox(height: 8),

                    _buildTopicDropdown(
                      value: selectedMaChuDe,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedMaChuDe = value;
                        });
                      },
                    ),

                    const SizedBox(height: 18),

                    _buildLabel('Nội dung câu hỏi'),

                    const SizedBox(height: 8),

                    _buildQuestionInput(
                      controller: questionCtrl,
                      maxLength: 300,
                      onChanged: () => setDialogState(() {}),
                    ),

                    const SizedBox(height: 16),

                    _buildAnswerTitle(),

                    const SizedBox(height: 10),

                    ...List.generate(4, (index) {
                      return _buildAnswerInput(
                        index: index,
                        controller: optionCtrls[index],
                        isCorrect: correctAns == index,
                        onSelect: () {
                          setDialogState(() {
                            correctAns = index;
                          });
                        },
                      );
                    }),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: _buildCancelButton(
                            text: 'Hủy bỏ',
                            onPressed: dangLuu
                                ? null
                                : () => Navigator.pop(dialogContext),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _buildPrimaryButton(
                            text: 'Lưu thay đổi',
                            icon: Icons.save_outlined,
                            loading: dangLuu,
                            onPressed: dangLuu
                                ? null
                                : () async {
                                    if (selectedMaChuDe == null) {
                                      _hienThongBao(
                                        'Vui lòng chọn chủ đề.',
                                        loi: true,
                                      );
                                      return;
                                    }

                                    if (questionCtrl.text.trim().isEmpty) {
                                      _hienThongBao(
                                        'Vui lòng nhập nội dung câu hỏi.',
                                        loi: true,
                                      );
                                      return;
                                    }

                                    if (optionCtrls.any(
                                      (controller) =>
                                          controller.text.trim().isEmpty,
                                    )) {
                                      _hienThongBao(
                                        'Vui lòng nhập đủ 4 đáp án.',
                                        loi: true,
                                      );
                                      return;
                                    }

                                    setDialogState(() {
                                      dangLuu = true;
                                    });

                                    try {
                                      final dapAn = List.generate(4, (index) {
                                        return {
                                          'noiDungDapAn':
                                              optionCtrls[index].text.trim(),
                                          'laDapAnDung':
                                              index == correctAns,
                                        };
                                      });

                                      await cauHoiVM.suaCauHoi(
                                        maCauHoi: cauHoi.maCauHoi,
                                        maChuDe: selectedMaChuDe!,
                                        noiDungCauHoi:
                                            questionCtrl.text.trim(),
                                        dapAn: dapAn,
                                      );

                                      if (!mounted) return;

                                      await widget.onDuLieuThayDoi?.call();

                                      if (!mounted) return;

                                      Navigator.pop(dialogContext);

                                      _hienThongBao(
                                        'Cập nhật câu hỏi thành công.',
                                      );
                                    } catch (e) {
                                      setDialogState(() {
                                        dangLuu = false;
                                      });

                                      _hienThongBao(
                                        'Không thể cập nhật câu hỏi: $e',
                                        loi: true,
                                      );
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

   
  }

  // =========================================================
  // POPUP XÓA CÂU HỎI
  // =========================================================

  Future<void> _hienThiPopupXoaCauHoi(CauHoi cauHoi) async {
    bool dangXoa = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: _mauThe,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEE2E2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_forever_outlined,
                        color: Color(0xFFDC2626),
                        size: 30,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Xóa câu hỏi này?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: chuDam,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Bạn có chắc muốn xóa câu hỏi #${cauHoi.maCauHoi} khỏi ngân hàng đề?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: chuPhu,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: _buildCancelButton(
                            text: 'Hủy',
                            onPressed: dangXoa
                                ? null
                                : () => Navigator.pop(dialogContext),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: dangXoa
                                ? null
                                : () async {
                                    setDialogState(() {
                                      dangXoa = true;
                                    });

                                    try {
                                      await cauHoiVM.xoaCauHoi(
                                        cauHoi.maCauHoi,
                                      );

                                      if (!mounted) return;

                                      await widget.onDuLieuThayDoi?.call();

                                      if (!mounted) return;

                                      Navigator.pop(dialogContext);

                                      _hienThongBao('Đã xóa câu hỏi.');
                                    } catch (e) {
                                      setDialogState(() {
                                        dangXoa = false;
                                      });

                                      _hienThongBao(
                                        'Không thể xóa câu hỏi: $e',
                                        loi: true,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            icon: dangXoa
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _mauThe,
                                    ),
                                  )
                                : const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                            label: Text(
                              dangXoa ? 'Đang xóa' : 'Xác nhận xóa',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================
  // GIAO DIỆN CHUNG CHO POPUP
  // =========================================================

  Widget _buildPopupHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: xanhNhat,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: xanh,
            size: 22,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: chuDam,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: chuPhu,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: chuDam,
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(
              color: Color(0xFFDC2626),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicDropdown({
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: _mauNenPhu,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _mauVien),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: danhSachChuDe.any((item) => item.maChuDe == value)
              ? value
              : null,
          isExpanded: true,
          hint: Text(
            'Chọn chủ đề',
            style: TextStyle(
              fontSize: 13,
              color: chuPhu,
            ),
          ),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: chuPhu,
          ),
          items: danhSachChuDe.map((chuDe) {
            return DropdownMenuItem<int>(
              value: chuDe.maChuDe,
              child: Text(
                chuDe.tenChuDe,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: chuDam,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildQuestionInput({
    required TextEditingController controller,
    required int maxLength,
    required VoidCallback onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: _mauNenPhu,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          TextField(
            controller: controller,
            maxLines: 3,
            maxLength: maxLength,
            onChanged: (_) => onChanged(),
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              counterText: '',
              hintText: 'Nhập nội dung câu hỏi...',
              hintStyle: TextStyle(
                color: chuPhu,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            '${controller.text.length}/$maxLength',
            style: TextStyle(
              fontSize: 11,
              color: chuPhu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Các phương án đáp án',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: chuDam,
          ),
        ),
        Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 14,
              color: xanh,
            ),
            const SizedBox(width: 4),
            Text(
              'Chọn 1 đáp án đúng',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: xanh,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnswerInput({
    required int index,
    required TextEditingController controller,
    required bool isCorrect,
    required VoidCallback onSelect,
  }) {
    const letters = ['A', 'B', 'C', 'D'];

    return GestureDetector(
      onTap: onSelect,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isCorrect
              ? (_dangToi
                  ? const Color(0xFF1E3A5F)
                  : const Color(0xFFEBF2FF))
              : _mauNenPhu,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCorrect
                ? (_dangToi
                    ? const Color(0xFF60A5FA)
                    : const Color(0xFF93C5FD))
                : _mauVien,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: isCorrect ? xanh : _mauVien,
              child: Text(
                letters[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isCorrect ? Colors.white : chuPhu,
                ),
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: TextField(
                controller: controller,
                onTap: onSelect,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Nhập phương án...',
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: chuPhu,
                  ),
                  isDense: true,
                ),
                style: TextStyle(
                  fontSize: 13,
                  color: chuDam,
                ),
                cursorColor: xanh,
              ),
            ),

            if (isCorrect)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _dangToi
                      ? const Color(0xFF065F46)
                      : const Color(0xFF6EE7B7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Đúng',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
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

  Widget _buildCancelButton({
    required String text,
    required VoidCallback? onPressed,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: _mauNenPhu,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: chuDam,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String text,
    required IconData icon,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: xanhButton,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 0,
      ),
      icon: loading
          ? SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _mauThe,
              ),
            )
          : Icon(icon, size: 18),
      label: Text(
        loading ? 'Đang lưu' : text,
        style: TextStyle(
          color: _mauThe,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  // =========================================================
  // GIAO DIỆN BANNER
  // =========================================================

  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _mauNenPhu,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(
                      width: 8,
                      height: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFF15803D),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Kho đề thi hoạt động',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Text(
                  '${cauHoiVM.tongSoCauHoi} câu hỏi khả dụng',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: chuDam,
                  ),
                ),

                Text(
                  'Sẵn sàng phân bổ cho các phòng thi',
                  style: TextStyle(
                    fontSize: 11,
                    color: chuPhu,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          ElevatedButton.icon(
            onPressed: dangXuLy ? null : _hienThiPopupThemCauHoi,
            style: ElevatedButton.styleFrom(
              backgroundColor: xanh,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            icon: const Icon(
              Icons.add_circle_outline,
              size: 18,
            ),
            label: const Text(
              'Tạo mới',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TÌM KIẾM VÀ LỌC CHỦ ĐỀ
  // =========================================================

  Widget _buildSearchAndFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TÌM KIẾM CÂU HỎI',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: chuPhu,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: searchCtrl,
          decoration: InputDecoration(
            hintText: 'Nhập nội dung câu hỏi cần tìm...',
            hintStyle: TextStyle(
              color: chuPhu,
              fontSize: 13,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: chuPhu,
            ),
            suffixIcon: searchCtrl.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      searchCtrl.clear();
                    },
                    icon: const Icon(
                      Icons.close,
                      size: 18,
                    ),
                  )
                : null,
            filled: true,
            fillColor: _mauThe,
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _mauVien),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: xanh),
            ),
          ),
        ),

        const SizedBox(height: 14),

        Text(
          'LỌC THEO CHỦ ĐỀ',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: chuPhu,
          ),
        ),

        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _mauThe,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _mauVien),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int?>(
              value: maChuDeDangLoc,
              isExpanded: true,
              hint: Text(
                'Tất cả chủ đề',
                style: TextStyle(
                  fontSize: 13,
                  color: chuPhu,
                ),
              ),
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: chuPhu,
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text(
                    'Tất cả chủ đề',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                ...danhSachChuDe.map((chuDe) {
                  return DropdownMenuItem<int?>(
                    value: chuDe.maChuDe,
                    child: Text(
                      chuDe.tenChuDe,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }),
              ],
              onChanged: _locChuDe,
            ),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // THẺ CÂU HỎI
  // =========================================================

  Widget _buildQuestionCard(CauHoi cauHoi) {
    const letters = ['A', 'B', 'C', 'D'];

    final int correctIndex = cauHoi.dapAn.indexWhere(
      (item) => item.laDapAnDung,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _mauVien),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: xanhNhat,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          cauHoi.tenChuDe,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: xanh,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      '#${cauHoi.maCauHoi}',
                      style: TextStyle(
                        fontSize: 11,
                        color: chuPhu,
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildCardAction(
                    icon: Icons.edit_outlined,
                    onTap: () => _hienThiPopupSuaCauHoi(cauHoi),
                  ),

                  const SizedBox(width: 8),

                  _buildCardAction(
                    icon: Icons.delete_outline,
                    onTap: () => _hienThiPopupXoaCauHoi(cauHoi),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 13),

          Text(
            cauHoi.noiDungCauHoi,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              height: 1.45,
              color: chuDam,
            ),
          ),

          const SizedBox(height: 12),

          if (cauHoi.dapAn.isEmpty)
            const Text(
              'Câu hỏi chưa có đáp án.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFFDC2626),
              ),
            )
          else
            ...List.generate(
              cauHoi.dapAn.length,
              (index) {
                final dapAn = cauHoi.dapAn[index];
                final isCorrect = index == correctIndex;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? const Color(0xFFD1FAE5)
                        : _mauNenPhu,
                    borderRadius: BorderRadius.circular(12),
                    border: isCorrect
                        ? Border.all(
                            color: const Color(0xFF15803D),
                            width: 1.2,
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: isCorrect
                            ? const Color(0xFF15803D)
                            : xanhNhat,
                        child: Text(
                          letters[index],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isCorrect ? Colors.white : xanh,
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          dapAn.noiDungDapAn,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isCorrect
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isCorrect
                                ? const Color(0xFF14532D)
                                : chuDam,
                          ),
                        ),
                      ),

                      if (isCorrect)
                        const Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFF15803D),
                          size: 20,
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCardAction({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: CircleAvatar(
        radius: 15,
        backgroundColor: _mauNenPhu,
        child: Icon(
          icon,
          size: 16,
          color: chuDam,
        ),
      ),
    );
  }

  // =========================================================
  // TRẠNG THÁI DANH SÁCH
  // =========================================================

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Center(
        child: CircularProgressIndicator(
          color: xanh,
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 40,
      ),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 45,
            color: chuPhu,
          ),

          const SizedBox(height: 12),

          Text(
            'Không tìm thấy câu hỏi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: chuDam,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Thử thay đổi từ khóa hoặc chủ đề lọc.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: chuPhu,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: Color(0xFFDC2626),
            size: 40,
          ),

          const SizedBox(height: 10),

          Text(
            'Không thể tải dữ liệu câu hỏi',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: chuDam,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            cauHoiVM.loi ?? 'Đã xảy ra lỗi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: chuPhu,
            ),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () {
              cauHoiVM.taiDanhSach(lamMoi: true);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: xanh,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nen,
      appBar: AppBar(
  leadingWidth: 170,
leading: TextButton.icon(
  onPressed: () {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const DieuHuongQuanTri(),
      ),
      (route) => false,
    );
  },
  icon: const Icon(Icons.arrow_back),
  label: const Text('Trang chủ'),
),
),
      body: AnimatedBuilder(
        animation: cauHoiVM,
        builder: (context, child) {
          final danhSach = cauHoiVM.danhSachCauHoi;

          final dangTaiLanDau =
              cauHoiVM.dangTai && danhSach.isEmpty;

          final coLoiLanDau =
              cauHoiVM.loi != null && danhSach.isEmpty;

          final danhSachRong =
              !cauHoiVM.dangTai && danhSach.isEmpty;

          final int soPhanTu = 4 +
              (dangTaiLanDau || coLoiLanDau || danhSachRong
                  ? 1
                  : danhSach.length) +
              (danhSach.isNotEmpty && cauHoiVM.coTheTaiThem ? 1 : 0);

          return Container(
            color: nen,
            child: ListView.builder(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: soPhanTu,
              itemBuilder: (context, index) {
                // Banner
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildBanner(),
                  );
                }

                // Tìm kiếm và lọc
                if (index == 1) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildSearchAndFilter(),
                  );
                }

                // Tiêu đề danh sách
                if (index == 2) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'DANH SÁCH CÂU HỎI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: chuPhu,
                            ),
                          ),
                        ),

                        Text(
                          '${cauHoiVM.tongSoCauHoi} câu hỏi',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: xanh,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Đang tải lần đầu
                if (dangTaiLanDau && index == 3) {
                  return _buildLoading();
                }

                // Lỗi tải lần đầu
                if (coLoiLanDau && index == 3) {
                  return _buildError();
                }

                // Không có dữ liệu
                if (danhSachRong && index == 3) {
                  return _buildEmpty();
                }

                // Các thẻ câu hỏi
                final int questionIndex = index - 3;

                if (questionIndex >= 0 &&
                    questionIndex < danhSach.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _buildQuestionCard(
                      danhSach[questionIndex],
                    ),
                  );
                }

                // Đang tải thêm
                if (danhSach.isNotEmpty &&
                    cauHoiVM.coTheTaiThem &&
                    index == soPhanTu - 1) {
                  return const Padding(
                    padding: EdgeInsets.all(18),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: xanh,
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }
}
