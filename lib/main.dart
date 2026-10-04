import 'package:adminlinks/pages/auth/page/auth_login.dart';
import 'package:adminlinks/pages/auth/bloc/auth_bloc.dart';
import 'package:adminlinks/pages/global/drawer_menu.dart';

import 'package:adminlinks/data/datasources/local/prefs_holder.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/injection.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  await PrefsHolder.init();

  // ✅ مقداردهیِ کانتینرِ وابستگی‌ها (get_it + injectable)
  // پس از Supabase و SharedPreferences انجام می‌شود چون NetworkClient
  // و LocalDataSource به آن‌ها وابسته‌اند.
  await configureDependencies();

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
      home: getIt<UserLocalStorage>().isLoggedIn
          ? const MainScreen()
          : BlocProvider<AuthBloc>(
              create: (_) => AuthBloc(),
              child: const AuthScreen(),
            ),
    );
  }
}
