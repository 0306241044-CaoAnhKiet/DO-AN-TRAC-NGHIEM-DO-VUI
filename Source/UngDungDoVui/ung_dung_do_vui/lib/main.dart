import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'views/dang_nhap/man_hinh_dang_nhap.dart';
import 'services/theme_manager.dart';
import 'viewmodels/quan_tri/cai_dat_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Tải giao diện đã lưu từ SQL Server
  try {
    final viewModel = CaiDatViewModel();
    final giaoDien = await viewModel.layGiaoDien();

    themeModeNotifier.value = giaoDien == 'Tối'
        ? ThemeMode.dark
        : ThemeMode.light;
  } catch (e) {
    debugPrint('Không tải được cài đặt: $e');
  }

  runApp(const UngDungQuanTri());
}

class UngDungQuanTri extends StatelessWidget {
  const UngDungQuanTri({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'Quản Trị Hệ Thống',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,

          theme: ThemeData(
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFFF4F6FA),
            cardColor: Colors.white,
            useMaterial3: true,
            fontFamily: 'Roboto',
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFF121826),
            cardColor: const Color(0xFF1E293B),
            useMaterial3: true,
            fontFamily: 'Roboto',
          ),

          home: const ManHinhDangNhap(),
        );
      },
    );
  }
}
