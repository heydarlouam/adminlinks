//
// //
// // 1334|5ECgQ1PpVYD1QcurmnwWc3IeO691Go5xVkXHjdhDbcb1f7b2
//
// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:link_mita/core/di/injection.dart';
// import 'package:responsive_framework/responsive_framework.dart';
// import 'package:link_mita/core/presentation/home/profile/profile_page.dart';
//
// import '../../link_mita/lib/config/theme/theme.dart';
//
// import 'package:flutter/services.dart';
//
//
// // flutter build web --release --pwa-strategy offline-first
// // flutter build web --release
// // cd ~/Public/project_flutter/link_mita
//
// // ssh root@87.107.12.194 -p 9011 "rm -rf /var/www/tmlinks/*"
// // scp -P 9011 -r build/web/* root@87.107.12.194:/var/www/tmlinks/
//
// // # به فایل اجرایی تبدیل کنید
// // chmod +x deploy.sh
// //
// // # اجرا کنید
// //     ./deploy.sh
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   LicenseRegistry.addLicense(() async* {
//     yield LicenseEntryWithLineBreaks(['dummy'], '');
//   });
//   configureDependencies();
//   runApp(const MyApp());
// }
// class MyApp extends StatelessWidget
//
// {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return AdaptiveTheme(
//       light: buildThemeData(context: context),
//       dark: buildThemeData(context: context, isDarkTheme: true),
//       initial: AdaptiveThemeMode.dark,
//
//       builder: (theme, darkTheme) => MaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'TmLink',
//         theme: theme,
//         darkTheme: darkTheme,
//
//         home: const DomainResolverScreen(),
//
//         builder: (context, child) => ResponsiveBreakpoints.builder(
//           breakpoints: const [
//             Breakpoint(start: 0, end: 360, name: 'SMALL_MOBILE'),
//             Breakpoint(start: 361, end: 450, name: 'MOBILE'),
//             Breakpoint(start: 451, end: 800, name: 'TABLET'),
//             Breakpoint(start: 801, end: 1920, name: 'DESKTOP'),
//             Breakpoint(start: 1921, end: double.infinity, name: '4K'),
//           ],
//           child: child!,
//         ),
//       ),
//     );
//   }
// }
//
//
// class DomainResolverScreen extends StatefulWidget {
//   const DomainResolverScreen({super.key});
//
//   @override
//   State<DomainResolverScreen> createState() => _DomainResolverScreenState();
// }
//
// class _DomainResolverScreenState extends State<DomainResolverScreen> {
//   String? _domain;
//   String? _path;
//   bool _isLoading = true;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//
//     debugPrint('==============================');
//     debugPrint('URI: ${Uri.base}');
//     debugPrint('==============================');
//
//     _resolveDomain();
//   }
//
//   String _extractPath(Uri uri) {
//     try {
//       String path = uri.path.trim();
//
//       debugPrint('RAW PATH => $path');
//
//       if (path.startsWith('/')) {
//         path = path.substring(1);
//       }
//
//       if (path.isEmpty) {
//         return '';
//       }
//
//       // فایل های استاتیک را path حساب نکن
//       if (path.contains('.')) {
//         return '';
//       }
//
//       return path;
//     } catch (e) {
//       debugPrint('PATH ERROR => $e');
//       return '';
//     }
//   }
//
//   Future<void> _resolveDomain() async {
//     try {
//       final uri = Uri.base;
//
//       String host = uri.host.toLowerCase();
//
//       if (host.startsWith('www.')) {
//         host = host.substring(4);
//       }
//
//       String path = _extractPath(uri);
//
//       if (host.isEmpty ||
//           host == 'localhost' ||
//           host == '127.0.0.1') {
//         host = 'localhost:${uri.port}';
//       }
//
//       debugPrint('HOST => $host');
//       debugPrint('PATH => $path');
//
//       setState(() {
//         _domain = host;
//         _path = path;
//         _isLoading = false;
//       });
//     } catch (e) {
//       debugPrint('RESOLVE ERROR => $e');
//
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) {
//       return const Scaffold(
//         body: Center(
//           child: CircularProgressIndicator.adaptive(),
//         ),
//       );
//     }
//
//     if (_error != null) {
//       return Scaffold(
//         body: Center(
//           child: Text(
//             _error!,
//             textAlign: TextAlign.center,
//           ),
//         ),
//       );
//     }
//
//     if (_domain == null) {
//       return const Scaffold(
//         body: Center(
//           child: Text('Domain Not Found'),
//         ),
//       );
//     }
//
//     debugPrint('==============================');
//     debugPrint('DOMAIN => $_domain');
//     debugPrint('PATH => $_path');
//     debugPrint('==============================');
//
//     return ProfilePage(
//       domain: _domain!,
//       path: _path,
//     );
//   }
// }
