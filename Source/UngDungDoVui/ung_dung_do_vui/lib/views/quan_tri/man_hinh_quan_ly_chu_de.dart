
import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/viewmodels/quan_tri/chu_de_viewmodel.dart';
import 'dieu_huong_quan_tri.dart';
import 'man_hinh_quan_ly_cau_hoi_dap_an.dart';
import 'package:ung_dung_do_vui/models/chu_de.dart';


class ManHinhQuanLyChuDe extends StatefulWidget {
  ManHinhQuanLyChuDe({super.key});

  @override
  State<ManHinhQuanLyChuDe> createState() =>
      _ManHinhQuanLyChuDeState();
}

class _ManHinhQuanLyChuDeState extends State<ManHinhQuanLyChuDe> {

  // =========================
  // KHAI BÁO BIẾN
  // =========================

  bool _isTopicTab = true;

  static const Color xanh = Color(0xFF0A49B5);
  static const Color xanhDam = Color(0xFF0A49B5);

  Color get _mauNen => Theme.of(context).scaffoldBackgroundColor;
  Color get _mauThe => Theme.of(context).colorScheme.surface;
  Color get _mauChu => Theme.of(context).colorScheme.onSurface;
  Color get _mauChuPhu => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _mauNenPhu => Theme.of(context).colorScheme.surfaceContainerHighest;
  Color get _mauVien => _dangToi
      ? Color(0xFF293548)
      : Color(0xFFF1F3F5);
  bool get _dangToi =>
      Theme.of(context).brightness == Brightness.dark;

  final ChuDeViewModel chuDeVM = ChuDeViewModel();

  List<Map<String, dynamic>> danhSachChuDe = [];

  bool dangTaiDuLieu = false;
  bool dangXuLy = false;
  String? loiTaiDuLieu;
final List<Map<String, dynamic>> iconsList = [
  {
    'icon': Icons.park_outlined,
    'label': 'Cây cối',
    'key': 'park_outlined',
  },
  {
    'icon': Icons.pets,
    'label': 'Động vật',
    'key': 'pets',
  },
  {
    'icon': Icons.restaurant,
    'label': 'Ẩm thực',
    'key': 'restaurant',
  },
  {
    'icon': Icons.music_note,
    'label': 'Âm nhạc',
    'key': 'music_note',
  },
  {
    'icon': Icons.sports_soccer,
    'label': 'Thể thao',
    'key': 'sports_soccer',
  },
  {
    'icon': Icons.science_outlined,
    'label': 'Khoa học',
    'key': 'science_outlined',
  },
  {
    'icon': Icons.public,
    'label': 'Địa lý',
    'key': 'public',
  },
];
  // =========================
  // TẢI CHỦ ĐỀ TỪ SQL SERVER
  // =========================

  @override
  void initState() {
    super.initState();
    _taiDanhSachChuDe();
  }

  Future<void> _taiDanhSachChuDe() async {
    if (!mounted) return;

    setState(() {
      dangTaiDuLieu = true;
      loiTaiDuLieu = null;
    });

    try {
      final List<ChuDe> ketQua =
          await chuDeVM.layDanhSachChuDe();

      final List<Map<String, dynamic>> danhSachMoi = [];

      final List<Color> mauIcon = [
        Color(0xFF15803D),
        Color(0xFF0A49B5),
        Color(0xFFB91C1C),
        Color(0xFF7C3AED),
        Color(0xFFEA580C),
      ];

      final List<Color> mauNen = [
        Color(0xFFD1FAE5),
        Color(0xFFD6E4FF),
        Color(0xFFFEE2E2),
        Color(0xFFEDE9FE),
        Color(0xFFFFEDD5),
      ];

      for (int i = 0; i < ketQua.length; i++) {
        final chuDe = ketQua[i];
        final iconIndex = iconsList.indexWhere(
  (item) => item['key'] == chuDe.iconKey,
);

final int viTriIcon = iconIndex < 0 ? 0 : iconIndex;

       danhSachMoi.add({
  'id': chuDe.maChuDe,
  'code': '#CD${chuDe.maChuDe.toString().padLeft(2, '0')}',
  'title': chuDe.tenChuDe,
  'subtitle': chuDe.moTa.isEmpty
      ? 'Chưa có mô tả'
      : chuDe.moTa,
  'count': '${chuDe.soLuongCauHoi} câu hỏi',
  'icon': iconsList[viTriIcon]['icon'],
  'iconKey': chuDe.iconKey,
  'iconColor': mauIcon[i % mauIcon.length],
  'iconBg': mauNen[i % mauNen.length],
});
      }

      if (!mounted) return;

      setState(() {
        danhSachChuDe = danhSachMoi;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loiTaiDuLieu = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          dangTaiDuLieu = false;
        });
      }
    }
  }




  Future<void> _hienThiPopupThemChuDe() async {
    final tenCtrl = TextEditingController();
    final moTaCtrl = TextEditingController();

    int selectedIconIdx = 0;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              backgroundColor: _mauThe,
              insetPadding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPopupHeader(
                      Icons.create_new_folder_outlined,
                      'Thêm Chủ Đề Mới',
                      'Tạo danh mục mới cho bài thi',
                    ),

                    SizedBox(height: 20),

                    _buildLabel('Tên chủ đề *'),

                    SizedBox(height: 8),

                    TextField(
                      controller: tenCtrl,
                      decoration: _inputDecoration(
                        'VD: Lịch sử, Khoa học vũ trụ...',
                        Icons.label_outline,
                      ),
                    ),

                    SizedBox(height: 18),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Biểu tượng đại diện',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          iconsList[selectedIconIdx]['label'],
                          style: TextStyle(
                            color: xanh,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10),

                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                          NeverScrollableScrollPhysics(),
                      itemCount: iconsList.length,
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (context, index) {
                        final selected =
                            selectedIconIdx == index;

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setStateDialog(() {
                              selectedIconIdx = index;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: selected
                                  ? Color(0xFFD1FAE5)
                                  : _mauNenPhu,
                              borderRadius:
                                  BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? xanhDam
                                    : Colors.transparent,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Icon(
                                  iconsList[index]['icon'],
                                  color: selected
                                      ? xanhDam
                                      : _mauChuPhu,
                                  size: 24,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  iconsList[index]['label'],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 18),

                    _buildLabel('Mô tả ngắn (Tùy chọn)'),

                    SizedBox(height: 8),

                    TextField(
                      controller: moTaCtrl,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        'Ghi chú mục tiêu hoặc phạm vi kiến thức...',
                      ),
                    ),

                    SizedBox(height: 22),

                    _buildPopupButtons(
                      cancelText: 'Hủy',
                      confirmText: 'Tạo chủ đề',
                      onCancel: () =>
                          Navigator.pop(dialogContext),
                      onConfirm: () {
                        final ten = tenCtrl.text.trim();

                        if (ten.isEmpty) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                'Vui lòng nhập tên chủ đề!',
                              ),
                            ),
                          );
                          return;
                        }
                    Navigator.pop(dialogContext, {
                      'title': ten,
                      'subtitle': moTaCtrl.text.trim(),
                      'icon': iconsList[selectedIconIdx]['icon'],
                      'iconLabel': iconsList[selectedIconIdx]['label'],
                      'iconKey': iconsList[selectedIconIdx]['key'],
                    });
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    tenCtrl.dispose();
    moTaCtrl.dispose();


if (result == null || !mounted) return;

setState(() {
  dangXuLy = true;
});

try {
  await chuDeVM.themChuDe(
    result['title'].toString(),
    result['subtitle'].toString(),
    result['iconKey'].toString(),
  );

  if (!mounted) return;

  await _taiDanhSachChuDe();

  if (!mounted) return;

  hienThongBao('Thêm chủ đề thành công!');
} catch (e) {
  if (!mounted) return;
  hienThongBao('Lỗi thêm chủ đề: $e');
} finally {
  if (mounted) {
    setState(() {
      dangXuLy = false;
    });
  }
}

  }



  Future<void> _hienThiPopupSuaChuDe(int index) async {
    final chuDe = danhSachChuDe[index];

    final tenCtrl = TextEditingController(
      text: chuDe['title'],
    );

    final moTaCtrl = TextEditingController(
      text: chuDe['subtitle'],
    );

    int selectedIconIdx = iconsList.indexWhere(
      (item) => item['icon'] == chuDe['icon'],
    );

    if (selectedIconIdx < 0) selectedIconIdx = 0;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              backgroundColor: _mauThe,
              insetPadding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPopupHeader(
                      Icons.edit_note,
                      'Chỉnh Sửa Chủ Đề',
                      'Mã: ${chuDe['code']}',
                    ),

                    SizedBox(height: 20),

                    _buildLabel('Tên chủ đề'),

                    SizedBox(height: 8),

                    TextField(
                      controller: tenCtrl,
                      decoration: _inputDecoration(
                        'Nhập tên chủ đề',
                        Icons.label_outline,
                      ),
                    ),

                    SizedBox(height: 18),

                    _buildLabel('Mô tả ngắn'),

                    SizedBox(height: 8),

                    TextField(
                      controller: moTaCtrl,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        'Nhập mô tả chủ đề',
                      ),
                    ),

                    SizedBox(height: 18),

                    _buildLabel('Biểu tượng đại diện'),

                    SizedBox(height: 10),

                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _mauNenPhu,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _mauNenPhu,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  iconsList[selectedIconIdx]['icon'],
                                  color: xanhDam,
                                  size: 25,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Biểu tượng: ${iconsList[selectedIconIdx]['label']}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 14),

                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: List.generate(
                              iconsList.length,
                              (i) {
                                final selected =
                                    selectedIconIdx == i;

                                return InkWell(
                                  onTap: () {
                                    setStateDialog(() {
                                      selectedIconIdx = i;
                                    });
                                  },
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? xanhDam
                                          : _mauVien,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      iconsList[i]['icon'],
                                      color: selected
                                          ? Colors.white
                                          : _mauChuPhu,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 22),

                    _buildPopupButtons(
                      cancelText: 'Hủy bỏ',
                      confirmText: 'Cập nhật',
                      onCancel: () =>
                          Navigator.pop(dialogContext),
                      onConfirm: () {
                        final ten = tenCtrl.text.trim();

                        if (ten.isEmpty) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                'Vui lòng nhập tên chủ đề!',
                              ),
                            ),
                          );
                          return;
                        }

                       
                        Navigator.pop(dialogContext, {
                          'title': ten,
                          'subtitle': moTaCtrl.text.trim(),
                          'icon': iconsList[selectedIconIdx]['icon'],
                          'iconKey': iconsList[selectedIconIdx]['key'],
                        });

                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    tenCtrl.dispose();
    moTaCtrl.dispose();

if (result == null || !mounted) return;
final int maChuDe = danhSachChuDe[index]['id'] as int;

setState(() {
  dangXuLy = true;
});

try {
  await chuDeVM.suaChuDe(
    maChuDe,
    result['title'].toString(),
    result['subtitle'].toString(),
    result['iconKey'].toString(),
  );

  if (!mounted) return;

  await _taiDanhSachChuDe();

  if (!mounted) return;

  hienThongBao('Cập nhật chủ đề thành công!');
} catch (e) {
  if (!mounted) return;
  hienThongBao('Lỗi cập nhật chủ đề: $e');
} finally {
  if (mounted) {
    setState(() {
      dangXuLy = false;
    });
  }
}

  }


  Future<void> _hienThiPopupXoaChuDe(int index) async {
    final chuDe = danhSachChuDe[index];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: _mauThe,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Color(0xFFFEE2E2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_forever_outlined,
                    color: Color(0xFFDC2626),
                    size: 30,
                  ),
                ),

                SizedBox(height: 16),

                Text(
                  'Xóa chủ đề này?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _mauChu,
                  ),
                ),

                SizedBox(height: 10),

                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: _mauChuPhu,
                    ),
                    children: [
                      TextSpan(text: 'Bạn có chắc muốn xóa '),
                      TextSpan(
                        text: chuDe['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _mauChu,
                        ),
                      ),
                      TextSpan(text: '?'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 24),

                _buildPopupButtons(
                  cancelText: 'Hủy',
                  confirmText: 'Xác nhận xóa',
                  isDelete: true,
                  onCancel: () =>
                      Navigator.pop(dialogContext, false),
                  onConfirm: () =>
                      Navigator.pop(dialogContext, true),
                ),
              ],
            ),
          ),
        );
      },
    );

    
   if (confirm != true || !mounted) return;

try {
  setState(() {
    dangXuLy = true;
  });

  // Lấy mã chủ đề từ dữ liệu SQL
  final int maChuDe = danhSachChuDe[index]['id'];

  // Gọi API xóa trong SQL Server
  await chuDeVM.xoaChuDe(maChuDe);

  if (!mounted) return;

  // Chỉ tải lại danh sách khi API xóa thành công
  await _taiDanhSachChuDe();

  if (!mounted) return;

  hienThongBao('Đã xóa chủ đề thành công!');
} catch (e) {
  if (!mounted) return;

  hienThongBao('Không thể xóa chủ đề: $e');
} finally {
  if (mounted) {
    setState(() {
      dangXuLy = false;
    });
  }
}
  }



  Widget _buildPopupHeader(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: xanh,
            size: 24,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _mauChu,
                ),
              ),
              SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: _mauChuPhu,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: _mauChu,
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint, [
    IconData? icon,
  ]) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: _mauChuPhu,
        fontSize: 13,
      ),
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              color: _mauChuPhu,
              size: 20,
            ),
      filled: true,
      fillColor: _mauNenPhu,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 13,
      ),
    );
  }

  Widget _buildPopupButtons({
    required String cancelText,
    required String confirmText,
    required VoidCallback onCancel,
    required VoidCallback onConfirm,
    bool isDelete = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              backgroundColor: _mauNenPhu,
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              cancelText,
              style: TextStyle(
                color: _mauChuPhu,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        SizedBox(width: 12),

        Expanded(
          child: ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDelete
                  ? Color(0xFFDC2626)
                  : xanh,
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              confirmText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void hienThongBao(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =========================
  // GIAO DIỆN CHÍNH
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mauNen,

      appBar: buildAdminAppBar(
        title: _isTopicTab
            ? 'Chủ Đề Câu Hỏi'
            : 'Câu Hỏi',
      ),

      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _mauNenPhu,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  _buildTab(
                    title: 'Chủ đề',
                    icon: Icons.folder,
                    selected: _isTopicTab,
                    onTap: () {
                      setState(() {
                        _isTopicTab = true;
                      });
                      _taiDanhSachChuDe();
                    },
                  ),

                  _buildTab(
                    title: 'Ngân hàng câu hỏi',
                    icon: Icons.quiz_outlined,
                    selected: !_isTopicTab,
                    onTap: () {
                      setState(() {
                        _isTopicTab = false;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _isTopicTab
                ? _buildTopicList()
                : ManHinhQuanLyCauHoiDapAn(
    onDuLieuThayDoi: _taiDanhSachChuDe,
  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? xanh : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? Colors.white
                    : _mauChuPhu,
              ),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: selected
                        ? Colors.white
                        : _mauChuPhu,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // DANH SÁCH CHỦ ĐỀ
  // =========================

  Widget _buildTopicList() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Danh mục chính',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _mauChu,
                  ),
                ),
              ),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${danhSachChuDe.length} chủ đề',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: xanh,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: dangXuLy ? null : _hienThiPopupThemChuDe,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF1D6CE0),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(Icons.add_circle_outline),
              label: Text(
                'Thêm chủ đề',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          SizedBox(height: 14),

          
          if (dangTaiDuLieu)
            Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (loiTaiDuLieu != null)
            Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 45,
                    color: Colors.red,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Không tải được chủ đề:\n$loiTaiDuLieu',
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _taiDanhSachChuDe,
                    icon: Icon(Icons.refresh),
                    label: Text('Thử lại'),
                  ),
                ],
              ),
            )
          else if (danhSachChuDe.isEmpty)
            Padding(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 50,
                    color: _mauChuPhu,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Chưa có chủ đề nào',
                    style: TextStyle(
                      color: _mauChuPhu,
                    ),
                  ),
                ],
              ),
            )
          else
            ...List.generate(
              danhSachChuDe.length,
              (index) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: _buildTopicCard(index),
                );
              },
            ),
        ],
      ),
    );
  }


  Widget _buildTopicCard(int index) {
    final item = danhSachChuDe[index];

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _mauVien,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item['iconBg'],
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              item['icon'],
              color: item['iconColor'],
              size: 24,
            ),
          ),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'],
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _mauChu,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  item['subtitle'],
                  style: TextStyle(
                    fontSize: 12,
                    color: _mauChuPhu,
                    height: 1.4,
                  ),
                ),

                SizedBox(height: 9),

                Row(
                  children: [
                    Icon(
                      Icons.tag,
                      size: 13,
                      color: _mauChuPhu,
                    ),
                    SizedBox(width: 4),
                    Text(
                      item['code'],
                      style: TextStyle(
                        fontSize: 11,
                        color: _mauChuPhu,
                      ),
                    ),

                    SizedBox(width: 10),

                    Icon(
                      Icons.format_list_numbered,
                      size: 13,
                      color: _mauChuPhu,
                    ),
                    SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        item['count'],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _mauChuPhu,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 4),

          Column(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                onPressed: () =>
                    _hienThiPopupSuaChuDe(index),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: _mauChuPhu,
                ),
              ),

              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                onPressed: () =>
                    _hienThiPopupXoaChuDe(index),
                icon: Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: Color(0xFFB91C1C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
