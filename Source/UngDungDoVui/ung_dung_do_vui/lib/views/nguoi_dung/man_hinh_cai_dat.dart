import 'package:flutter/material.dart';

import 'package:ung_dung_do_vui/views/nguoi_dung/sang_toi.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/cai_dat_viewmodel.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final CaiDatViewModel _caiDatVM = CaiDatViewModel();

  bool _dangCapNhat = false;

  Future<void> _doiGiaoDien(bool batToi) async {
    if (_dangCapNhat) return;

    setState(() {
      _dangCapNhat = true;
    });

    final thanhCong = await _caiDatVM.capNhatGiaoDien(batToi);

    if (!mounted) return;

    setState(() {
      _dangCapNhat = false;
    });

    if (!thanhCong) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _caiDatVM.loi ?? 'Không thể cập nhật giao diện lên SQL Server!',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _caiDatVM.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        final bool isDarkMode = themeMode == ThemeMode.dark;

        return Scaffold(
          backgroundColor: isDarkMode
              ? const Color(0xFF303030)
              : const Color(0xFFEEEEEE),
          appBar: AppBar(
            backgroundColor: isDarkMode
                ? const Color(0xFF303030)
                : Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: Text(
              'Cài đặt',
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, thickness: 1),
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    const Icon(Icons.tune, color: Color(0xFF448AFF), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Giao diện cài đặt',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE5E3FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.nightlight_round,
                        color: Color(0xFF536DFE),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chế độ tối (Dark Mode)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tối ưu thị giác khi học vào ban đêm',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDarkMode
                                  ? Colors.white70
                                  : const Color(0xFF555555),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isDarkMode,
                      activeThumbColor: Colors.white,
                      activeTrackColor: const Color(0xFF448AFF),
                      onChanged: _dangCapNhat ? null : _doiGiaoDien,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 105),
              Divider(
                color: isDarkMode ? Colors.white12 : Colors.black12,
                thickness: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}
