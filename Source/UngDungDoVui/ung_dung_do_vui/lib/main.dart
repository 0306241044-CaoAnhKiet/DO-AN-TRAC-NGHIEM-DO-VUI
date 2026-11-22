import 'package:flutter/material.dart';

import 'views/quan_tri/dieu_huong_quan_tri.dart';
import 'config/theme_manager.dart';
import 'viewmodels/quan_tri/cai_dat_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tải giao diện đã lưu từ SQL Server
  try {
    final viewModel = CaiDatViewModel();
    final giaoDien = await viewModel.layGiaoDien();

    themeModeNotifier.value =
        giaoDien == 'Tối' ? ThemeMode.dark : ThemeMode.light;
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
          scrollBehavior: const MaterialScrollBehavior().copyWith(
          overscroll: false,),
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

          home: const DieuHuongQuanTri(),
        );
      },
    );
  }
}