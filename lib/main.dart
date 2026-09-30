import 'package:adminlinks/admin/auth_login.dart';

import 'package:adminlinks/admin/drawer_menu.dart';

import 'package:adminlinks/admin/service/offline.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ راه‌اندازی Supabase
  await Supabase.initialize(
    url: 'https://rzkhudutsavbbdzkrpsr.supabase.co',
    anonKey: 'sb_publishable_rUvGJLJFJMDh2wpyfcRRdA_wVrPFtKe',
  );

  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['dummy'], '');
  });

  await SharedPrefManager.init();
  // ❌ AppwriteService.init() رو حذف کن

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TMApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'vazir',
      ),
      // ✅ راست‌چین کردن کل اپ
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: SharedPrefManager.isLoggedIn
          ? const MainScreen()
          : const AuthScreen(),
    );
  }
}
