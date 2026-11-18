import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';

class ManHinhQuanLyDiemCapBac extends StatefulWidget {
  const ManHinhQuanLyDiemCapBac({super.key});

  @override
  State<ManHinhQuanLyDiemCapBac> createState() =>
      _ManHinhQuanLyDiemCapBacState();
}

class _ManHinhQuanLyDiemCapBacState
    extends State<ManHinhQuanLyDiemCapBac> {
  static const Color xanh = Color(0xFF0A49B5);
  static const Color xanhNhat = Color(0xFFD6E4FF);
  static const Color nen = Color(0xFFF4F6FA);

  String chuDeDangChon = 'Cây cối & Thực vật';
  String quyTacReset = 'Hạ 1 bậc rank toàn bộ người dùng';
  final TextEditingController timKiemCtrl = TextEditingController();

  final List<String> danhSachChuDe = [
    'Cây cối & Thực vật',
    'Động vật',
    'Ẩm thực',
    'Âm nhạc',
    'Thể thao',
    'Khoa học',
    'Địa lý',
  ];

  final Map<String, Map<String, int>> diemTheoChuDe = {
    'Cây cối & Thực vật': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    'Động vật': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    'Ẩm thực': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    'Âm nhạc': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    'Thể thao': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    'Khoa học': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    'Địa lý': {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
  };

  final List<Map<String, dynamic>> danhSachRank = [
    {
      'ten': 'Cao Thủ',
      'moTa': 'Top tinh hoa học sinh',
      'diem': 2500,
      'icon': Icons.workspace_premium,
      'mauIcon': Colors.white,
      'mauNen': xanh,
    },
    {
      'ten': 'Kim Cương',
      'moTa': 'Năng lực xuất sắc',
      'diem': 1800,
      'icon': Icons.diamond,
      'mauIcon': xanh,
      'mauNen': Color(0xFF93C5FD),
    },
    {
      'ten': 'Vàng',
      'moTa': 'Nắm vững kiến thức',
      'diem': 1000,
      'icon': Icons.military_tech,
      'mauIcon': xanh,
      'mauNen': Color(0xFFDBEAFE),
    },
    {
      'ten': 'Bạc',
      'moTa': 'Tiến bộ tích cực',
      'diem': 500,
      'icon': Icons.shield,
      'mauIcon': Color(0xFF475569),
      'mauNen': Color(0xFFE2E8F0),
    },
    {
      'ten': 'Đồng',
      'moTa': 'Khởi đầu thử thách',
      'diem': 0,
      'icon': Icons.stars,
      'mauIcon': Color(0xFF78350F),
      'mauNen': Color(0xFFFEE2E2),
    },
  ];

  final List<Map<String, dynamic>> danhSachNguoiDung = [
    {
      'initials': 'MQ',
      'ten': 'Trần Minh Quân',
      'rank': 'Cao Thủ',
      'sub': 'ID: TS-9021 • Lớp 12A1',
      'diem': 2840,
      'chuDe': 'Cây cối & Thực vật',
    },
    {
      'initials': 'BC',
      'ten': 'Lê Bảo Châu',
      'rank': 'Cao Thủ',
      'sub': 'ID: TS-8842 • Lớp 12A2',
      'diem': 2510,
      'chuDe': 'Động vật',
    },
    {
      'initials': 'ĐK',
      'ten': 'Nguyễn Đăng Khôi',
      'rank': 'Kim Cương',
      'sub': 'ID: TS-7619 • Lớp 11B3',
      'diem': 2380,
      'chuDe': 'Địa lý',
    },
  ];

  @override
  void dispose() {
    timKiemCtrl.dispose();
    super.dispose();
  }

  void thongBao(String noiDung) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(noiDung),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String dinhDangDiem(int diem) {
    return diem.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  InputDecoration inputStyle(String hint, {Widget? prefix, String? suffix}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      suffixText: suffix,
      filled: true,
      fillColor: const Color(0xFFF1F4FF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  // ------------------------------------------------------------
  // POPUP: THÊM / SỬA BẬC RANK
  // ------------------------------------------------------------

  Future<void> moPopupRank({int? index}) async {
    final bool dangSua = index != null;
    final Map<String, dynamic>? rankCu =
        dangSua ? danhSachRank[index] : null;

    final tenCtrl = TextEditingController(
      text: rankCu?['ten'] ?? '',
    );
    final diemCtrl = TextEditingController(
      text: (rankCu?['diem'] ?? 450).toString(),
    );
    final moTaCtrl = TextEditingController(
      text: rankCu?['moTa'] ?? '',
    );

    final List<IconData> icons = [
      Icons.workspace_premium,
      Icons.military_tech,
      Icons.diamond,
      Icons.stars,
      Icons.emoji_events,
      Icons.shield,
    ];

    int iconIndex = rankCu == null
        ? 0
        : icons.indexOf(rankCu['icon'] as IconData);
    if (iconIndex < 0) iconIndex = 0;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: xanhNhat,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        dangSua ? Icons.edit_note : Icons.military_tech,
                        color: xanh,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dangSua ? 'Sửa Bậc Rank' : 'Thêm Bậc Rank Mới',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            dangSua
                                ? 'Cập nhật thông tin bậc xếp hạng'
                                : 'Cấu hình cấp bậc & mốc điểm tích lũy',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text('Tên bậc rank *'),
                const SizedBox(height: 7),
                TextField(
                  controller: tenCtrl,
                  maxLength: 24,
                  decoration: inputStyle('Nhập tên bậc rank').copyWith(
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Mô tả bậc rank'),
                const SizedBox(height: 7),
                TextField(
                  controller: moTaCtrl,
                  decoration: inputStyle('Nhập mô tả ngắn'),
                ),
                const SizedBox(height: 14),
                const Text('Điểm tối thiểu *'),
                const SizedBox(height: 7),
                TextField(
                  controller: diemCtrl,
                  keyboardType: TextInputType.number,
                  decoration: inputStyle('Nhập điểm', suffix: 'điểm'),
                ),
                const SizedBox(height: 18),
                const Text('Biểu tượng huy hiệu'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(icons.length, (i) {
                    final selected = iconIndex == i;
                    return InkWell(
                      onTap: () => setDialogState(() => iconIndex = i),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: selected ? xanhNhat : nen,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? xanh : Colors.transparent,
                          ),
                        ),
                        child: Icon(
                          icons[i],
                          color: xanh,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Hủy bỏ'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final ten = tenCtrl.text.trim();
                          final diem = int.tryParse(diemCtrl.text.trim());

                          if (ten.isEmpty || diem == null || diem < 0) {
                            thongBao('Vui lòng nhập tên và điểm hợp lệ!');
                            return;
                          }

                          Navigator.pop(dialogContext, {
                            'ten': ten,
                            'moTa': moTaCtrl.text.trim().isEmpty
                                ? 'Chưa có mô tả'
                                : moTaCtrl.text.trim(),
                            'diem': diem,
                            'icon': icons[iconIndex],
                          });
                        },
                        icon: Icon(
                          dangSua ? Icons.save_outlined : Icons.add,
                          size: 18,
                        ),
                        label: Text(dangSua ? 'Lưu thay đổi' : 'Thêm bậc rank'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: xanh,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    tenCtrl.dispose();
    diemCtrl.dispose();
    moTaCtrl.dispose();

    if (result == null || !mounted) return;

    setState(() {
      if (dangSua) {
        danhSachRank[index]
          ..['ten'] = result['ten']
          ..['moTa'] = result['moTa']
          ..['diem'] = result['diem']
          ..['icon'] = result['icon'];
      } else {
        danhSachRank.add({
          ...result,
          'mauIcon': xanh,
          'mauNen': xanhNhat,
        });
      }
    });

    thongBao(dangSua ? 'Đã cập nhật bậc Rank!' : 'Đã thêm bậc Rank!');
  }

  Future<void> xacNhanXoaRank(int index) async {
    final ten = danhSachRank[index]['ten'] as String;
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa bậc Rank?'),
        content: Text('Bạn có chắc muốn xóa bậc "$ten" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xác nhận xóa'),
          ),
        ],
      ),
    );

    if (dongY == true && mounted) {
      setState(() => danhSachRank.removeAt(index));
      thongBao('Đã xóa bậc $ten');
    }
  }



  Future<void> moPopupSuaDiem(String capDo) async {
    final int diemHienTai =
        diemTheoChuDe[chuDeDangChon]?[capDo] ?? 0;
    final diemCtrl = TextEditingController(
      text: diemHienTai.toString(),
    );

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.edit_square, color: xanh, size: 25),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Sửa Điểm Cấp Độ',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Chủ đề: $chuDeDangChon',
                    style: const TextStyle(
                      color: xanh,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _levelChip('Dễ', '1đ', capDo == 'Dễ'),
                    const SizedBox(width: 5),
                    _levelChip('Trung bình', '3đ', capDo == 'Trung bình'),
                    const SizedBox(width: 5),
                    _levelChip('Khó', '5đ', capDo == 'Khó'),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F4FF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.filledTonal(
                        onPressed: () {
                          final value = int.tryParse(diemCtrl.text) ?? 0;
                          if (value > 0) {
                            setDialogState(() {
                              diemCtrl.text = '${value - 1}';
                            });
                          }
                        },
                        icon: const Icon(Icons.remove),
                      ),
                      SizedBox(
                        width: 95,
                        child: TextField(
                          controller: diemCtrl,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            color: xanh,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            suffixText: 'đ',
                          ),
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () {
                          final value = int.tryParse(diemCtrl.text) ?? 0;
                          setDialogState(() {
                            diemCtrl.text = '${value + 1}';
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Điểm này được tự động cộng vào bảng xếp hạng người dùng sau khi hoàn thành câu hỏi ở mức độ này.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final value = int.tryParse(diemCtrl.text.trim());
                      if (value == null || value < 0) {
                        thongBao('Điểm phải là số nguyên không âm!');
                        return;
                      }
                      Navigator.pop(dialogContext, value);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Cập nhật điểm'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: xanh,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    diemCtrl.dispose();
    if (result == null || !mounted) return;

    setState(() {
      diemTheoChuDe[chuDeDangChon]![capDo] = result;
    });
    thongBao('Đã cập nhật điểm cấp độ $capDo!');
  }

  Widget _levelChip(String title, String diem, bool selected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
        decoration: BoxDecoration(
          color: selected ? xanhNhat : nen,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? xanh : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: selected ? xanh : const Color(0xFF475569),
              ),
            ),
            Text(
              diem,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> moPopupCaiDatChuDe() async {
    String topic = chuDeDangChon;
    final Map<String, int> points = Map<String, int>.from(
      diemTheoChuDe[topic] ?? {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
    );

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.tune, color: xanh, size: 25),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Cài Đặt Điểm Theo Chủ Đề',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Chủ đề áp dụng',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 7),
                DropdownButtonFormField<String>(
                  value: topic,
                  isExpanded: true,
                  decoration: inputStyle('Chọn chủ đề'),
                  items: danhSachChuDe.map((e) {
                    return DropdownMenuItem(
                      value: e,
                      child: Text(e, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setDialogState(() {
                      topic = value;
                      points
                        ..clear()
                        ..addAll(
                          diemTheoChuDe[topic] ??
                              {'Dễ': 1, 'Trung bình': 3, 'Khó': 5},
                        );
                    });
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Điểm số theo 3 cấp độ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...['Dễ', 'Trung bình', 'Khó'].map((level) {
                  final color = level == 'Dễ'
                      ? const Color(0xFF15803D)
                      : level == 'Khó'
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF3B82F6);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F4FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: color),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Cấp độ $level',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setDialogState(() {
                              if ((points[level] ?? 0) > 0) {
                                points[level] = points[level]! - 1;
                              }
                            });
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${points[level] ?? 0}đ',
                          style: const TextStyle(
                            color: xanh,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            setDialogState(() {
                              points[level] = (points[level] ?? 0) + 1;
                            });
                          },
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(dialogContext, {
                            'topic': topic,
                            'points': points,
                          });
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Lưu quy tắc'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: xanh,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      chuDeDangChon = result['topic'] as String;
      diemTheoChuDe[chuDeDangChon] = Map<String, int>.from(
        result['points'] as Map,
      );
    });
    thongBao('Đã lưu quy tắc điểm cho $chuDeDangChon!');
  }

  // ------------------------------------------------------------
  // POPUP: RESET MÙA MỚI
  // ------------------------------------------------------------

  Future<void> moPopupResetMuaMoi() async {
    String rule = quyTacReset;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Color(0xFFFEE2E2),
                      child: Icon(Icons.sync, color: Color(0xFFDC2626)),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Reset Xếp Hạng Mùa Mới',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Quy tắc điều chỉnh thứ hạng',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: rule,
                  isExpanded: true,
                  decoration: inputStyle('Chọn quy tắc'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Reset về mốc ban đầu',
                      child: Text('Reset về mốc ban đầu'),
                    ),
                    DropdownMenuItem(
                      value: 'Hạ 1 bậc rank toàn bộ người dùng',
                      child: Text('Hạ 1 bậc rank toàn bộ người dùng'),
                    ),
                    DropdownMenuItem(
                      value: 'Giữ nguyên điểm tích lũy',
                      child: Text('Giữ nguyên điểm tích lũy'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => rule = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  rule == 'Reset về mốc ban đầu'
                      ? '0 điểm tích lũy • Trở lại bậc Đồng'
                      : rule == 'Hạ 1 bậc rank toàn bộ người dùng'
                          ? 'Mỗi người dùng sẽ giảm một bậc xếp hạng'
                          : 'Giữ nguyên điểm hiện tại của người dùng',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Hủy bỏ'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.pop(dialogContext, rule),
                        icon: const Icon(Icons.sync, size: 17),
                        label: const Text('Xác nhận Reset'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      quyTacReset = result;
      if (result == 'Reset về mốc ban đầu') {
        for (final user in danhSachNguoiDung) {
          user['diem'] = 0;
          user['rank'] = 'Đồng';
        }
      } else if (result == 'Hạ 1 bậc rank toàn bộ người dùng') {
        const thuTu = ['Cao Thủ', 'Kim Cương', 'Vàng', 'Bạc', 'Đồng'];
        for (final user in danhSachNguoiDung) {
          final current = thuTu.indexOf(user['rank'] as String);
          user['rank'] = thuTu[(current < 0 ? 4 : (current + 1).clamp(0, 4))];
        }
      }
    });

    thongBao('Đã áp dụng quy tắc mùa mới: $result');
  }

  // ------------------------------------------------------------
  // POPUP: CHỈNH ĐIỂM NGƯỜI DÙNG
  // ------------------------------------------------------------

  Future<void> moPopupSuaDiemNguoiDung(int index) async {
    final user = danhSachNguoiDung[index];
    final diemCtrl = TextEditingController(
      text: user['diem'].toString(),
    );

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Điều chỉnh điểm - ${user['ten']}'),
        content: TextField(
          controller: diemCtrl,
          keyboardType: TextInputType.number,
          decoration: inputStyle('Nhập điểm mới', suffix: 'điểm'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(diemCtrl.text.trim());
              if (value == null || value < 0) {
                thongBao('Điểm không hợp lệ!');
                return;
              }
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    diemCtrl.dispose();
    if (result == null || !mounted) return;

    setState(() {
      danhSachNguoiDung[index]['diem'] = result;
      danhSachNguoiDung[index]['rank'] = tinhRank(result);
    });
    thongBao('Đã cập nhật điểm người dùng!');
  }

  String tinhRank(int diem) {
    final sorted = List<Map<String, dynamic>>.from(danhSachRank)
      ..sort((a, b) => (b['diem'] as int).compareTo(a['diem'] as int));

    for (final rank in sorted) {
      if (diem >= (rank['diem'] as int)) {
        return rank['ten'] as String;
      }
    }
    return 'Đồng';
  }

  Future<void> xacNhanXoaNguoiDung(int index) async {
    final ten = danhSachNguoiDung[index]['ten'] as String;
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa dữ liệu điểm?'),
        content: Text('Bạn muốn xóa dữ liệu điểm của $ten?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (dongY == true && mounted) {
      setState(() => danhSachNguoiDung.removeAt(index));
      thongBao('Đã xóa dữ liệu điểm của $ten');
    }
  }

  // ------------------------------------------------------------
  // GIAO DIỆN CHÍNH
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final users = danhSachNguoiDung.where((user) {
      final keyword = timKiemCtrl.text.trim().toLowerCase();
      return user['ten'].toString().toLowerCase().contains(keyword) ||
          user['chuDe'].toString().toLowerCase().contains(keyword) ||
          user['sub'].toString().toLowerCase().contains(keyword);
    }).toList();

    final points = diemTheoChuDe[chuDeDangChon] ??
        {'Dễ': 1, 'Trung bình': 3, 'Khó': 5};

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: buildAdminAppBar(title: 'Xét Điểm & Hạng'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // CÀI ĐẶT ĐIỂM THEO CHỦ ĐỀ
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.tune, color: xanh, size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cài Đặt Điểm Theo Chủ Đề',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Sửa điểm số theo 3 cấp độ: Dễ, Trung bình, Khó',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: moPopupCaiDatChuDe,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: xanh,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text(
                          'Thêm',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Chọn Chủ Đề Cần Sửa Điểm:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: chuDeDangChon,
                    isExpanded: true,
                    decoration: inputStyle('Chọn chủ đề'),
                    items: danhSachChuDe.map((topic) {
                      return DropdownMenuItem(
                        value: topic,
                        child: Text(
                          'Chủ đề: $topic',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => chuDeDangChon = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPointBox(
                          'Dễ',
                          '${points['Dễ']} đ',
                          Icons.check_circle_outline,
                          const Color(0xFF15803D),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildPointBox(
                          'Trung bình',
                          '${points['Trung bình']} đ',
                          Icons.bolt,
                          xanh,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildPointBox(
                          'Khó',
                          '${points['Khó']} đ',
                          Icons.local_fire_department_outlined,
                          xanh,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Áp dụng tức thì cho đề kiểm tra & xếp hạng',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => xacNhanXoaQuyTac(),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 15,
                              color: Color(0xFFB91C1C),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Xóa quy tắc',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB91C1C),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DANH SÁCH RANK
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bậc Xếp Hạng (Rank)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Các bậc hạng đang hoạt động',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => moPopupRank(),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Thêm bậc'),
                        style: TextButton.styleFrom(
                          backgroundColor: xanhNhat,
                          foregroundColor: xanh,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(danhSachRank.length, (index) {
                    final rank = danhSachRank[index];
                    return _buildRankRow(
                      icon: rank['icon'] as IconData,
                      iconFg: rank['mauIcon'] as Color,
                      iconBg: rank['mauNen'] as Color,
                      title: 'Bậc ${rank['ten']}',
                      desc: rank['moTa'] as String,
                      threshold: '≥ ${dinhDangDiem(rank['diem'] as int)} đ',
                      highlightBadge: index == 0,
                      onEdit: () => moPopupRank(index: index),
                      onDelete: () => xacNhanXoaRank(index),
                    );
                  }),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => moPopupRank(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: xanh,
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.add_circle_outline, size: 18),
                      label: const Text(
                        '+ Thêm bậc rank mới',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // RESET MÙA MỚI
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFFFEE2E2),
                        child: Icon(
                          Icons.refresh,
                          color: Color(0xFFB91C1C),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reset Xếp Hạng Mùa Mới',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Hạ điểm & cập nhật lại bậc rank theo mùa thi đua',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: nen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quy tắc mùa mới hiện tại:',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          quyTacReset,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: moPopupResetMuaMoi,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: xanh,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.history, size: 18),
                      label: const Text(
                        'Reset Xếp Hạng Mùa Mới',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // QUẢN LÝ ĐIỂM NGƯỜI DÙNG
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quản Lý Điểm Người Dùng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Thêm, sửa, xóa điểm theo người dùng & chủ đề',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: timKiemCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm theo tên người dùng, chủ đề...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF64748B),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (users.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('Không tìm thấy người dùng phù hợp.'),
                    ),
                  ...users.map((user) {
                    final index = danhSachNguoiDung.indexOf(user);
                    return _buildUserPointCard(
                      index: index,
                      initials: user['initials'] as String,
                      name: user['ten'] as String,
                      rank: user['rank'] as String,
                      sub: user['sub'] as String,
                      pts: dinhDangDiem(user['diem'] as int),
                      topic: 'Chủ đề: ${user['chuDe']}',
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> xacNhanXoaQuyTac() async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa quy tắc chủ đề?'),
        content: Text('Bạn muốn đặt lại điểm của chủ đề "$chuDeDangChon"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (dongY == true && mounted) {
      setState(() {
        diemTheoChuDe[chuDeDangChon] = {
          'Dễ': 1,
          'Trung bình': 3,
          'Khó': 5,
        };
      });
      thongBao('Đã đặt lại quy tắc điểm của chủ đề!');
    }
  }

  // ------------------------------------------------------------
  // WIDGET ĐIỂM THEO CẤP ĐỘ
  // ------------------------------------------------------------

  Widget _buildPointBox(
    String level,
    String pts,
    IconData icon,
    Color color,
  ) {
    return InkWell(
      onTap: () => moPopupSuaDiem(level),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: nen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    level,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, size: 14, color: color),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              pts,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const Text(
              '/ câu đúng',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFF64748B),
              ),
            ),
            const Divider(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.edit_outlined, size: 15, color: xanh),
                SizedBox(width: 8),
                Icon(
                  Icons.touch_app_outlined,
                  size: 15,
                  color: Color(0xFF64748B),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // WIDGET MỘT DÒNG RANK
  // ------------------------------------------------------------

  Widget _buildRankRow({
    required IconData icon,
    required Color iconFg,
    required Color iconBg,
    required String title,
    required String desc,
    required String threshold,
    bool highlightBadge = false,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: nen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: iconBg,
            child: Icon(icon, color: iconFg, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: highlightBadge ? xanh : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              threshold,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: highlightBadge ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18, color: xanh),
                    SizedBox(width: 8),
                    Text('Chỉnh sửa'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Xóa'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.more_vert, size: 20),
          ),
        ],
      ),
    );
  }


  Widget _buildUserPointCard({
    required int index,
    required String initials,
    required String name,
    required String rank,
    required String sub,
    required String pts,
    required String topic,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: nen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: xanh,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: xanhNhat,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            rank,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: xanh,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    pts,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: xanh,
                    ),
                  ),
                  const Text(
                    'điểm',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              const Icon(
                Icons.category_outlined,
                size: 14,
                color: xanh,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  topic,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF334155),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => moPopupSuaDiemNguoiDung(index),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: xanh,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => xacNhanXoaNguoiDung(index),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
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
