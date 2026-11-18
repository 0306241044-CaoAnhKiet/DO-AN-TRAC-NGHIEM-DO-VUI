
import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';
import 'man_hinh_quan_ly_cau_hoi_dap_an.dart';

class ManHinhQuanLyChuDe extends StatefulWidget {
  const ManHinhQuanLyChuDe({super.key});

  @override
  State<ManHinhQuanLyChuDe> createState() =>
      _ManHinhQuanLyChuDeState();
}

class _ManHinhQuanLyChuDeState
    extends State<ManHinhQuanLyChuDe> {
  bool _isTopicTab = true;

  final Color xanh = const Color(0xFF0A49B5);
  final Color xanhDam = const Color(0xFF065F46);

  final List<Map<String, dynamic>> iconsList = [
    {'icon': Icons.park_outlined, 'label': 'Cây cối'},
    {'icon': Icons.pets, 'label': 'Động vật'},
    {'icon': Icons.restaurant, 'label': 'Ẩm thực'},
    {'icon': Icons.music_note, 'label': 'Âm nhạc'},
    {'icon': Icons.sports_soccer, 'label': 'Thể thao'},
    {'icon': Icons.science_outlined, 'label': 'Khoa học'},
    {'icon': Icons.public, 'label': 'Địa lý'},
  ];

  final List<Map<String, dynamic>> danhSachChuDe = [
    {
      'code': '#CD01',
      'title': 'Thiên nhiên',
      'subtitle': 'Sinh thái, thời tiết, môi trường rừng & núi',
      'count': '320 câu hỏi',
      'icon': Icons.park_outlined,
      'iconColor': const Color(0xFF15803D),
      'iconBg': const Color(0xFFD1FAE5),
    },
    {
      'code': '#CD02',
      'title': 'Động vật',
      'subtitle': 'Sinh vật bay, động vật mặt đất, đại dương',
      'count': '360 câu hỏi',
      'icon': Icons.pets,
      'iconColor': const Color(0xFF0A49B5),
      'iconBg': const Color(0xFFD6E4FF),
    },
    {
      'code': '#CD03',
      'title': 'Ẩm thực',
      'subtitle': 'Món ăn truyền thống, văn hóa ẩm thực thế giới',
      'count': '450 câu hỏi',
      'icon': Icons.restaurant,
      'iconColor': const Color(0xFFB91C1C),
      'iconBg': const Color(0xFFFEE2E2),
    },
    {
      'code': '#CD04',
      'title': 'Âm nhạc',
      'subtitle': 'Nhạc lý, nghệ sĩ, nhạc cụ & lịch sử âm nhạc',
      'count': '200 câu hỏi',
      'icon': Icons.music_note,
      'iconColor': const Color(0xFF0A49B5),
      'iconBg': const Color(0xFFD6E4FF),
    },
  ];

  // Tạo mã chủ đề tự động
  String taoMaChuDe() {
    int maxId = 0;

    for (var item in danhSachChuDe) {
      String code = item['code'].toString();
      int? id = int.tryParse(code.replaceAll('#CD', ''));

      if (id != null && id > maxId) {
        maxId = id;
      }
    }

    return '#CD${(maxId + 1).toString().padLeft(2, '0')}';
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
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPopupHeader(
                      Icons.create_new_folder_outlined,
                      'Thêm Chủ Đề Mới',
                      'Tạo danh mục mới cho bài thi',
                    ),

                    const SizedBox(height: 20),

                    _buildLabel('Tên chủ đề *'),

                    const SizedBox(height: 8),

                    TextField(
                      controller: tenCtrl,
                      decoration: _inputDecoration(
                        'VD: Lịch sử, Khoa học vũ trụ...',
                        Icons.label_outline,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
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

                    const SizedBox(height: 10),

                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount: iconsList.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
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
                                  ? const Color(0xFFD1FAE5)
                                  : const Color(0xFFF1F5F9),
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
                                      : const Color(0xFF334155),
                                  size: 24,
                                ),
                                const SizedBox(height: 4),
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

                    const SizedBox(height: 18),

                    _buildLabel('Mô tả ngắn (Tùy chọn)'),

                    const SizedBox(height: 8),

                    TextField(
                      controller: moTaCtrl,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        'Ghi chú mục tiêu hoặc phạm vi kiến thức...',
                      ),
                    ),

                    const SizedBox(height: 22),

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
                            const SnackBar(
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
                          'iconLabel':
                              iconsList[selectedIconIdx]['label'],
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
      danhSachChuDe.add({
        'code': taoMaChuDe(),
        'title': result['title'],
        'subtitle': result['subtitle'].isEmpty
            ? 'Chưa có mô tả'
            : result['subtitle'],
        'count': '0 câu hỏi',
        'icon': result['icon'],
        'iconColor': const Color(0xFF15803D),
        'iconBg': const Color(0xFFD1FAE5),
      });
    });

    hienThongBao('Thêm chủ đề thành công!');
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
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPopupHeader(
                      Icons.edit_note,
                      'Chỉnh Sửa Chủ Đề',
                      'Mã: ${chuDe['code']}',
                    ),

                    const SizedBox(height: 20),

                    _buildLabel('Tên chủ đề'),

                    const SizedBox(height: 8),

                    TextField(
                      controller: tenCtrl,
                      decoration: _inputDecoration(
                        'Nhập tên chủ đề',
                        Icons.label_outline,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _buildLabel('Mô tả ngắn'),

                    const SizedBox(height: 8),

                    TextField(
                      controller: moTaCtrl,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        'Nhập mô tả chủ đề',
                      ),
                    ),

                    const SizedBox(height: 18),

                    _buildLabel('Biểu tượng đại diện'),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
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
                                  color: const Color(0xFFD1FAE5),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  iconsList[selectedIconIdx]['icon'],
                                  color: xanhDam,
                                  size: 25,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Biểu tượng: ${iconsList[selectedIconIdx]['label']}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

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
                                          : const Color(0xFFE2E8F0),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      iconsList[i]['icon'],
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFF475569),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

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
                            const SnackBar(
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
      danhSachChuDe[index]['title'] = result['title'];
      danhSachChuDe[index]['subtitle'] =
          result['subtitle'].isEmpty
              ? 'Chưa có mô tả'
              : result['subtitle'];
      danhSachChuDe[index]['icon'] = result['icon'];
    });

    hienThongBao('Cập nhật chủ đề thành công!');
  }


  Future<void> _hienThiPopupXoaChuDe(int index) async {
    final chuDe = danhSachChuDe[index];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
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

                const Text(
                  'Xóa chủ đề này?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),

                const SizedBox(height: 10),

                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF475569),
                    ),
                    children: [
                      const TextSpan(text: 'Bạn có chắc muốn xóa '),
                      TextSpan(
                        text: chuDe['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const TextSpan(text: '?'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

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

    setState(() {
      danhSachChuDe.removeAt(index);
    });

    hienThongBao('Đã xóa chủ đề!');
  }



  Widget _buildPopupHeader(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFD6E4FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: xanh,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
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
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0F172A),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint, [
    IconData? icon,
  ]) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 13,
      ),
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              color: const Color(0xFF64748B),
              size: 20,
            ),
      filled: true,
      fillColor: const Color(0xFFF1F5F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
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
              backgroundColor: const Color(0xFFE9EEF6),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              cancelText,
              style: const TextStyle(
                color: Color(0xFF334155),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: isDelete
                  ? const Color(0xFFDC2626)
                  : xanh,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              confirmText,
              textAlign: TextAlign.center,
              style: const TextStyle(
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
      backgroundColor: const Color(0xFFF8FAFC),

      appBar: buildAdminAppBar(
        title: _isTopicTab
            ? 'Chủ Đề Câu Hỏi'
            : 'Câu Hỏi',
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEF6),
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
                : const ManHinhQuanLyCauHoiDapAn(),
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
          padding: const EdgeInsets.symmetric(vertical: 11),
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
                    : const Color(0xFF475569),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: selected
                        ? Colors.white
                        : const Color(0xFF475569),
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
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Danh mục chính',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD6E4FF),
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

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _hienThiPopupThemChuDe,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D6CE0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text(
                'Thêm chủ đề',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          if (danhSachChuDe.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 50,
                    color: Color(0xFF94A3B8),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Chưa có chủ đề nào',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

          ...List.generate(
            danhSachChuDe.length,
            (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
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

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  item['subtitle'],
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 9),

                Row(
                  children: [
                    const Icon(
                      Icons.tag,
                      size: 13,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item['code'],
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Icon(
                      Icons.format_list_numbered,
                      size: 13,
                      color: Color(0xFF334155),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        item['count'],
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 4),

          Column(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                onPressed: () =>
                    _hienThiPopupSuaChuDe(index),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Color(0xFF334155),
                ),
              ),

              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 34,
                  minHeight: 34,
                ),
                onPressed: () =>
                    _hienThiPopupXoaChuDe(index),
                icon: const Icon(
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
