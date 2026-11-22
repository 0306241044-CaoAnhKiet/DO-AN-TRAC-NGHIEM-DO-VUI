
import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/models/cap_bac.dart';
import 'package:ung_dung_do_vui/models/nguoi_dung.dart';
import 'package:ung_dung_do_vui/viewmodels/quan_tri/cap_bac_viewmodel.dart';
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
  static const Color xanhDam = Color(0xFF0345B5);

  final CapBacViewModel capBacVM = CapBacViewModel();
  final TextEditingController timKiemCtrl = TextEditingController();
final TextEditingController _tenRankCtrl = TextEditingController();
final TextEditingController _diemRankCtrl = TextEditingController();
final TextEditingController _suaDiemCtrl = TextEditingController();
  List<CapBac> danhSachRank = [];
  List<NguoiDung> danhSachNguoiDung = [];

  bool dangTai = true;
  bool dangXuLy = false;
  String? loi;

  Color get _mauNen =>
      Theme.of(context).scaffoldBackgroundColor;

  Color get _mauThe =>
      Theme.of(context).colorScheme.surface;

  Color get _mauChu =>
      Theme.of(context).colorScheme.onSurface;

  Color get _mauChuPhu =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  Color get _mauNenPhu =>
      Theme.of(context).colorScheme.surfaceContainerHighest;

  Color get _mauVien => _dangToi
    ? const Color(0xFF293548)
    : const Color(0xFFF1F3F5);

  bool get _dangToi =>
      Theme.of(context).brightness == Brightness.dark;

  final List<Map<String, dynamic>> iconsList = [
    {
      'icon': Icons.military_tech,
      'label': 'Huy hiệu',
      'key': 'military_tech',
    },
    {
      'icon': Icons.diamond,
      'label': 'Kim cương',
      'key': 'diamond',
    },
    {
      'icon': Icons.workspace_premium,
      'label': 'Cúp cao cấp',
      'key': 'workspace_premium',
    },
    {
      'icon': Icons.emoji_events,
      'label': 'Cúp chiến thắng',
      'key': 'emoji_events',
    },
    {
      'icon': Icons.shield,
      'label': 'Khiên',
      'key': 'shield',
    },
  ];

  @override
  void initState() {
    super.initState();
    taiDuLieu();
  }

@override
void dispose() {
  timKiemCtrl.dispose();

  _tenRankCtrl.dispose();
  _diemRankCtrl.dispose();
  _suaDiemCtrl.dispose();

  capBacVM.dispose();

  super.dispose();
}


  Future<void> taiDuLieu() async {
    if (!mounted) return;

    setState(() {
      dangTai = true;
      loi = null;
    });

    try {
      final ketQua = await Future.wait([
        capBacVM.layDanhSachCapBac(),
        capBacVM.layDanhSachNguoiDung(),
      ]);

      if (!mounted) return;

      setState(() {
        danhSachRank = ketQua[0] as List<CapBac>;
        danhSachNguoiDung = ketQua[1] as List<NguoiDung>;

        danhSachRank.sort(
          (a, b) => b.diemYeuCau.compareTo(a.diemYeuCau),
        );
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          loi = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => dangTai = false);
      }
    }
  }

  void thongBao(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _dangToi
            ? const Color(0xFF334155)
            : xanh,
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

  IconData iconTuKey(String? key) {
    final index = iconsList.indexWhere(
      (item) => item['key'] == key,
    );

    if (index == -1) {
      return Icons.military_tech;
    }

    return iconsList[index]['icon'] as IconData;
  }

  Color mauNenRank(int index) {
    const colors = [
      Color(0xFFDBEAFE),
      Color(0xFFE0E7FF),
      Color(0xFFFEF3C7),
      Color(0xFFE2E8F0),
      Color(0xFFFEE2E2),
    ];

    return colors[index % colors.length];
  }

  Color mauHuyHieu(int index) {
    const colors = [
      Color(0xFF064BC2),
      Color(0xFF0870B5),
      Color(0xFFD69B00),
      Color(0xFF64748B),
      Color(0xFFB45353),
    ];

    return colors[index % colors.length];
  }

  String vietTatTen(String ten) {
    final parts = ten
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts[parts.length - 2][0]}${parts.last[0]}'
        .toUpperCase();
  }

  String tenNguoiDung(NguoiDung user) {
    return user.tenHienThi.trim().isEmpty
        ? user.tenTaiKhoan
        : user.tenHienThi;
  }

  InputDecoration _input(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: _mauChuPhu,
      ),
      filled: true,
      fillColor: _mauNenPhu,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: xanh,
          width: 1.3,
        ),
      ),
    );
  }

  Future<void> moPopupRank({CapBac? rank}) async {
 final tenCtrl = _tenRankCtrl
  ..text = rank?.tenCapBac ?? '';

final diemCtrl = _diemRankCtrl
  ..text = rank?.diemYeuCau.toString() ?? '0';

    int selectedIconIdx = iconsList.indexWhere(
      (item) => item['key'] == rank?.iconKey,
    );

    if (selectedIconIdx < 0) selectedIconIdx = 0;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.military_tech,
                          color: xanh,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            rank == null
                                ? 'Thêm cấp bậc'
                                : 'Sửa cấp bậc',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                          icon: Icon(
                            Icons.close,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Tên cấp bậc *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),

                    TextField(
                      controller: tenCtrl,
                      maxLength: 50,
                      style: TextStyle(color: colors.onSurface),
                      decoration: _input(
                        'Nhập tên cấp bậc',
                      ).copyWith(counterText: ''),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Điểm yêu cầu *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),

                    TextField(
                      controller: diemCtrl,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: colors.onSurface),
                      decoration: _input(
                        'Nhập điểm tối thiểu',
                      ).copyWith(suffixText: 'điểm'),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      'Biểu tượng cấp bậc',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _mauNenPhu,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: colors.primaryContainer,
                                child: Icon(
                                  iconsList[selectedIconIdx]['icon']
                                      as IconData,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                iconsList[selectedIconIdx]['label']
                                    as String,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 9,
                            runSpacing: 9,
                            children: List.generate(
                              iconsList.length,
                              (i) {
                                final selected =
                                    selectedIconIdx == i;

                                return InkWell(
                                  onTap: () {
                                    setDialogState(() {
                                      selectedIconIdx = i;
                                    });
                                  },
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? xanh
                                          : colors.surface,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                        color: selected
                                            ? xanh
                                            : colors.outlineVariant,
                                      ),
                                    ),
                                    child: Icon(
                                      iconsList[i]['icon']
                                          as IconData,
                                      color: selected
                                          ? Colors.white
                                          : colors.primary,
                                      size: 25,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: xanh,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              final ten = tenCtrl.text.trim();
                              final diem = int.tryParse(
                                diemCtrl.text.trim(),
                              );

                              if (ten.isEmpty ||
                                  diem == null ||
                                  diem < 0) {
                                thongBao(
                                  'Vui lòng nhập tên và điểm hợp lệ.',
                                );
                                return;
                              }

                              Navigator.pop(
                                dialogContext,
                                {
                                  'ten': ten,
                                  'diem': diem,
                                  'iconKey':
                                      iconsList[selectedIconIdx]
                                          ['key'],
                                },
                              );
                            },
                            child: const Text('Lưu'),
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

    

    if (result == null || !mounted) return;

    setState(() => dangXuLy = true);

    try {
      if (rank == null) {
        await capBacVM.themCapBac(
          result['ten'] as String,
          result['diem'] as int,
          result['iconKey'] as String,
        );
      } else {
        await capBacVM.suaCapBac(
          rank.maCapBac,
          result['ten'] as String,
          result['diem'] as int,
          result['iconKey'] as String,
        );
      }

      await taiDuLieu();

      thongBao(
        rank == null
            ? 'Đã thêm cấp bậc.'
            : 'Đã cập nhật cấp bậc.',
      );
    } catch (e) {
      thongBao(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => dangXuLy = false);
      }
    }
  }


  Future<void> xacNhanXoaRank(CapBac rank) async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = Theme.of(ctx).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            'Xóa cấp bậc?',
            style: TextStyle(color: colors.onSurface),
          ),
          content: Text(
            'Bạn có chắc muốn xóa cấp bậc "${rank.tenCapBac}"? '
            'Nếu có người dùng đang sử dụng, hệ thống sẽ không cho xóa.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (dongY != true || !mounted) return;

    setState(() => dangXuLy = true);

    try {
      await capBacVM.xoaCapBac(rank.maCapBac);
      await taiDuLieu();
      thongBao('Đã xóa cấp bậc.');
    } catch (e) {
      thongBao(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => dangXuLy = false);
      }
    }
  }


  Future<void> suaDiemNguoiDung(NguoiDung user) async {
    final ctrl = _suaDiemCtrl
  ..text = user.diemSo.toString();

    final ten = tenNguoiDung(user);

    final diem = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return Dialog(
          backgroundColor: colors.surface,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
     
                    Row(
                      children: [
                        const Icon(
                          Icons.edit_note,
                          color: xanh,
                          size: 27,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sửa Điểm Người Dùng',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: colors.onSurface,
                                ),
                              ),
                              Text(
                                'Cập nhật điểm theo chủ đề và xét hạng',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              Navigator.pop(dialogContext),
                          icon: Icon(
                            Icons.close,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),

                    Divider(
                      height: 18,
                      color: colors.outlineVariant,
                    ),

          
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: xanh,
                          child: Text(
                            vietTatTen(ten),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      ten,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        borderRadius:
                                            BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        user.tenCapBac,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: colors.onPrimaryContainer,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'ID: ${user.maHienThi}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              dinhDangDiem(user.diemSo),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: xanh,
                              ),
                            ),
                            Text(
                              'Tổng điểm hiện tại',
                              style: TextStyle(
                                fontSize: 10,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

           
                    TextField(
                      controller: ctrl,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: colors.onSurface),
                      decoration: _input('').copyWith(
                        hintText: 'Nhập điểm mới',
                        suffixText: 'điểm',
                        prefixIcon: const Icon(
                          Icons.edit,
                          color: xanh,
                        ),
                      ),
                      onChanged: (_) => setDialogState(() {}),
                    ),

                    const SizedBox(height: 14),

              
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: colors.surfaceContainerHighest,
                                foregroundColor: colors.onSurface,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () =>
                                  Navigator.pop(dialogContext),
                              child: const Text('Hủy bỏ'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: xanh,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                final value = int.tryParse(
                                  ctrl.text.trim(),
                                );

                                if (value == null || value < 0) {
                                  thongBao(
                                    'Điểm phải là số nguyên không âm.',
                                  );
                                  return;
                                }

                                Navigator.pop(
                                  dialogContext,
                                  value,
                                );
                              },
                              icon: const Icon(
                                Icons.check,
                                size: 17,
                              ),
                              label: const Text(
                                'Lưu điểm số',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

   

    if (diem == null || !mounted) return;

    setState(() => dangXuLy = true);

    try {
      await capBacVM.capNhatDiem(
        user.maNguoiDung,
        diem,
      );

      await taiDuLieu();

      thongBao(
        'Đã cập nhật điểm và tự động xét lại cấp bậc.',
      );
    } catch (e) {
      thongBao(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => dangXuLy = false);
      }
    }
  }


  Future<void> resetMuaMoi() async {
    final dongY = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = Theme.of(ctx).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            'Reset xếp hạng mùa mới?',
            style: TextStyle(color: colors.onSurface),
          ),
          content: Text(
            'Tất cả người dùng không phải Admin sẽ được đưa về '
            '0 điểm và cấp bậc thấp nhất. Tài khoản Admin không '
            'bị ảnh hưởng. Lịch sử trong BaiLam, ChiTietLamBai '
            'và LichSuTraLoi được giữ nguyên.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xác nhận reset'),
            ),
          ],
        );
      },
    );

    if (dongY != true || !mounted) return;

    setState(() => dangXuLy = true);

    try {
      final count = await capBacVM.resetMuaMoi();

      await taiDuLieu();

      thongBao(
        'Đã reset điểm cho $count người dùng. '
        'Lịch sử làm bài được giữ nguyên.',
      );
    } catch (e) {
      thongBao(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => dangXuLy = false);
      }
    }
  }


  Widget _buildDanhSachRank() {
    return _khung(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bậc Xếp Hạng (Rank)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _mauChu,
                      ),
                    ),
                    Text(
                      'Quản lý tên, mốc điểm và biểu tượng',
                      style: TextStyle(
                        fontSize: 12,
                        color: _mauChuPhu,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed:
                    dangXuLy ? null : () => moPopupRank(),
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Thêm'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: xanh,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (danhSachRank.isEmpty)
            Text(
              'Chưa có cấp bậc nào.',
              style: TextStyle(color: _mauChuPhu),
            ),

          ...danhSachRank.asMap().entries.map((entry) {
            final i = entry.key;
            final rank = entry.value;

            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: _mauNenPhu,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: mauNenRank(i),
                    child: Icon(
                      iconTuKey(rank.iconKey),
                      color: xanh,
                      size: 27,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          rank.tenCapBac,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: _mauChu,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Từ ${dinhDangDiem(rank.diemYeuCau)} điểm',
                          style: TextStyle(
                            fontSize: 12,
                            color: _mauChuPhu,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: dangXuLy
                        ? null
                        : () => moPopupRank(rank: rank),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: xanh,
                    ),
                  ),

                  IconButton(
                    onPressed: dangXuLy
                        ? null
                        : () => xacNhanXoaRank(rank),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }


  Widget _buildResetMuaMoi() {
    return _khung(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.restart_alt,
                color: Colors.red,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Reset Xếp Hạng Mùa Mới',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _mauChu,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Reset tất cả người dùng trừ Admin về 0 điểm '
            'và cấp bậc thấp nhất. Không xóa lịch sử làm bài.',
            style: TextStyle(
              fontSize: 12,
              color: _mauChuPhu,
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: dangXuLy || danhSachRank.isEmpty
                  ? null
                  : resetMuaMoi,
              icon: const Icon(Icons.sync),
              label: const Text('Reset mùa mới'),
              style: ElevatedButton.styleFrom(
                backgroundColor: xanh,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildUserCard(NguoiDung user) {
    final ten = tenNguoiDung(user);

    final rankIndex = danhSachRank.indexWhere(
      (rank) => rank.maCapBac == user.maCapBac,
    );

    final mauAvatar = mauHuyHieu(
      rankIndex < 0 ? 0 : rankIndex,
    );

    return InkWell(
      onTap: dangXuLy
          ? null
          : () => suaDiemNguoiDung(user),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: _mauThe,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: _mauVien),
        ),
        child: Row(
          children: [
           
            CircleAvatar(
              radius: 25,
              backgroundColor: mauAvatar,
              child: Text(
                vietTatTen(ten),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),

            const SizedBox(width: 11),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        ten,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _mauChu,
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _dangToi
                              ? const Color(0xFF1E3A5F)
                              : const Color(0xFFD6E4FF),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          user.tenCapBac.isEmpty
                              ? 'Chưa xếp hạng'
                              : user.tenCapBac,
                          style: TextStyle(
                            color: _dangToi
                                ? const Color(0xFF93C5FD)
                                : xanhDam,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'ID: ${user.maHienThi}',
                    style: TextStyle(
                      fontSize: 12,
                      color: _mauChuPhu,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  dinhDangDiem(user.diemSo),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: xanh,
                  ),
                ),
                Text(
                  'điểm',
                  style: TextStyle(
                    fontSize: 11,
                    color: _mauChuPhu,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildQuanLyNguoiDung(List<NguoiDung> users) {
    return _khung(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quản Lý Điểm Người Dùng',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _mauChu,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'Dữ liệu lấy trực tiếp từ SQL Server.',
            style: TextStyle(
              fontSize: 12,
              color: _mauChuPhu,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: timKiemCtrl,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: _mauChu),
            decoration: _input(
              'Tìm theo tên, tài khoản, SĐT hoặc mã người dùng',
            ).copyWith(
              prefixIcon: Icon(
                Icons.search,
                color: _mauChuPhu,
              ),
              suffixIcon: timKiemCtrl.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        timKiemCtrl.clear();
                        setState(() {});
                      },
                      icon: Icon(
                        Icons.close,
                        color: _mauChuPhu,
                      ),
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 12),

          if (users.isEmpty)
            Padding(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: Text(
                  'Không có người dùng phù hợp.',
                  style: TextStyle(color: _mauChuPhu),
                ),
              ),
            ),

          ...users.map(_buildUserCard),
        ],
      ),
    );
  }


  Widget _khung({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _mauVien),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              _dangToi ? 0.12 : 0.035,
            ),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }


  @override
  Widget build(BuildContext context) {
    final keyword = timKiemCtrl.text.trim().toLowerCase();

    final users = danhSachNguoiDung.where((u) {
      return u.tenTaiKhoan.toLowerCase().contains(keyword) ||
          u.tenHienThi.toLowerCase().contains(keyword) ||
          u.sdt.toLowerCase().contains(keyword) ||
          u.maNguoiDung.toString().contains(keyword) ||
          u.tenCapBac.toLowerCase().contains(keyword);
    }).toList();

    return Scaffold(
      backgroundColor: _mauNen,
      appBar: buildAdminAppBar(
        title: 'Xét Điểm & Hạng',
      ),

      body: dangTai &&
              danhSachRank.isEmpty &&
              danhSachNguoiDung.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                color: xanh,
              ),
            )
          : loi != null &&
                  danhSachRank.isEmpty &&
                  danhSachNguoiDung.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 45,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          loi!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _mauChu),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: taiDuLieu,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    RefreshIndicator(
                      color: xanh,
                      onRefresh: taiDuLieu,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildDanhSachRank(),

                          const SizedBox(height: 14),

                          _buildResetMuaMoi(),

                          const SizedBox(height: 14),

                          _buildQuanLyNguoiDung(users),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                    if (dangXuLy)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(0.08),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: xanh,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
