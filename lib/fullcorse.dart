// import 'package:flutter/material.dart';
//
//
// ThemeData buildThemeData({
//   required BuildContext context,
//   bool isDarkTheme = false,
// }) {
//   return ThemeData(
//     // useMaterial3: true,
//     fontFamily: 'mh',
//     brightness: isDarkTheme ? Brightness.dark : Brightness.light,
//     colorScheme: isDarkTheme ? flexSchemeDark : flexSchemeLight,
//     textTheme: isDarkTheme ? _darkTextTheme : _lightextTheme,
//   );
// }
//
// TextTheme get _darkTextTheme {
//   return const TextTheme(
//     displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w300, letterSpacing: -0.25),
//     displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
//     displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
//     headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
//     headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
//     headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
//     titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//     titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15),
//     titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5),
//     bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25),
//     bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4),
//     labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//     labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//   ).apply(
//     fontFamily: 'mh',  // ← فونت رو اینجا هم اعمال کن
//     bodyColor: Colors.white,
//     displayColor: Colors.white,
//   );
// }
//
// TextTheme get _lightextTheme {
//   return const TextTheme(
//     displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.w300, letterSpacing: -0.25),
//     displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.w400),
//     displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
//     headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
//     headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
//     headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
//     titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
//     titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.15),
//     titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5),
//     bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25),
//     bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, letterSpacing: 0.4),
//     labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
//     labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//     labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
//   ).apply(
//     fontFamily: 'mh',
//     bodyColor: Colors.black87,
//     displayColor: Colors.black87,
//   );
// }
//
// // ColorSchemes (همون قبلی)
// const ColorScheme flexSchemeLight = ColorScheme(
//   brightness: Brightness.light,
//   primary: Color(0xff1460a5),
//   onPrimary: Color(0xffffffff),
//   primaryContainer: Color(0xffd3e4ff),
//   onPrimaryContainer: Color(0xff001c38),
//   secondary: Color(0xff545f70),
//   onSecondary: Color(0xffffffff),
//   secondaryContainer: Color(0xffd7e3f8),
//   onSecondaryContainer: Color(0xff111c2b),
//   tertiary: Color(0xff6c5677),
//   onTertiary: Color(0xffffffff),
//   tertiaryContainer: Color(0xfff5d9ff),
//   onTertiaryContainer: Color(0xff261431),
//   error: Color(0xffba1a1a),
//   onError: Color(0xffffffff),
//   errorContainer: Color(0xffffdad6),
//   onErrorContainer: Color(0xff410002),
//   background: Color(0xfffdfcff),
//   onBackground: Color(0xff1a1c1e),
//   surface: Color(0xfffdfcff),
//   onSurface: Color(0xff1a1c1e),
//   surfaceVariant: Color(0xffdfe2eb),
//   onSurfaceVariant: Color(0xff43474e),
//   outline: Color(0xff73777f),
//   outlineVariant: Color(0xffc3c6cf),
//   shadow: Color(0xff000000),
//   scrim: Color(0xff000000),
//   inverseSurface: Color(0xff2f3033),
//   onInverseSurface: Color(0xfff1f0f4),
//   inversePrimary: Color(0xffa2c9ff),
//   surfaceTint: Color(0xff1460a5),
// );
//
// const ColorScheme flexSchemeDark = ColorScheme(
//   brightness: Brightness.dark,
//   primary: Color(0xffa0c9ff),
//   onPrimary: Color(0xff003259),
//   primaryContainer: Color(0xff00497f),
//   onPrimaryContainer: Color(0xffd2e4ff),
//   secondary: Color(0xffbbc7db),
//   onSecondary: Color(0xff253141),
//   secondaryContainer: Color(0xff3c4858),
//   onSecondaryContainer: Color(0xffd7e3f8),
//   tertiary: Color(0xffd7bde4),
//   onTertiary: Color(0xff3b2947),
//   tertiaryContainer: Color(0xff533f5f),
//   onTertiaryContainer: Color(0xfff3daff),
//   error: Color(0xffffb4ab),
//   onError: Color(0xff690005),
//   errorContainer: Color(0xff93000a),
//   onErrorContainer: Color(0xffffb4ab),
//   background: Color(0xff1a1c1e),
//   onBackground: Color(0xffe3e2e6),
//   surface: Color(0xff1a1c1e),
//   onSurface: Color(0xffe3e2e6),
//   surfaceVariant: Color(0xff43474e),
//   onSurfaceVariant: Color(0xffc3c6cf),
//   outline: Color(0xff8d9199),
//   outlineVariant: Color(0xff43474e),
//   shadow: Color(0xff000000),
//   scrim: Color(0xff000000),
//   inverseSurface: Color(0xffe3e2e6),
//   onInverseSurface: Color(0xff2f3033),
//   inversePrimary: Color(0xff0b61a4),
//   surfaceTint: Color(0xffa0c9ff),
// );
//
//
//
// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
//
// class ThemedLottie extends StatelessWidget {
//   final String assetPath;
//   final double width;
//   final double height;
//
//   const ThemedLottie({
//     required this.assetPath,
//     this.width = 60,
//     this.height = 60,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return ListenableBuilder(
//       listenable: AdaptiveTheme.of(context).modeChangeNotifier,
//       builder: (context, _) {
//         final isDark = AdaptiveTheme.of(context).mode.isDark;
//
//         return SizedBox(
//           width: width,
//           height: height,
//           child: ColorFiltered(
//             colorFilter: ColorFilter.mode(
//               isDark ? Colors.white : Colors.black,
//               BlendMode.srcIn,
//             ),
//             child: Lottie.asset(assetPath, fit: BoxFit.contain, repeat: true),
//           ),
//         );
//       },
//     );
//   }
// }
//
// // lib/core/presentation/utils/date_utils.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:shamsi_date/shamsi_date.dart';
//
// class DateUtils_tm {
//   static String toPersianDate(DateTime? date) {
//     if (date == null) return '';
//     try {
//       final persianDate = Jalali.fromDateTime(date);
//       return '${persianDate.year}-${persianDate.month.toString().padLeft(2, '0')}-${persianDate.day.toString().padLeft(2, '0')}';
//     } catch (e) {
//       return '';
//     }
//   }
//
//   static String toPersianDateDisplay(DateTime? date) {
//     if (date == null) return '';
//     try {
//       final persianDate = Jalali.fromDateTime(date);
//       const monthNames = [
//         'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
//         'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند'
//       ];
//       return '${persianDate.day} ${monthNames[persianDate.month - 1]} ${persianDate.year}';
//     } catch (e) {
//       return '';
//     }
//   }
// }
//
// class Validator {
//   static String? validateName(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'لطفاً نام و نام خانوادگی را وارد کنید';
//     }
//     if (value.trim().length < 3) {
//       return 'نام باید حداقل ۳ کاراکتر باشد';
//     }
//     if (value.trim().length > 50) {
//       return 'نام نباید بیشتر از ۵۰ کاراکتر باشد';
//     }
//     final RegExp regex = RegExp(r'^[\u0600-\u06FF\s\w]{3,50}$');
//     if (!regex.hasMatch(value.trim())) {
//       return 'نام معتبر نیست (فقط حروف فارسی و انگلیسی)';
//     }
//     return null;
//   }
//
//   static String? validatePhone(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'لطفاً شماره تماس را وارد کنید';
//     }
//     final RegExp regex = RegExp(r'^09[0-9]{9}$');
//     if (!regex.hasMatch(value.trim())) {
//       return 'شماره تماس معتبر نیست (مثال: 09123456789)';
//     }
//     return null;
//   }
// }
//
// class PhoneInputFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//       TextEditingValue oldValue,
//       TextEditingValue newValue,
//       ) {
//     final String newText = _toEnglish(newValue.text);
//     if (newText == newValue.text) return newValue;
//
//     int newOffset = newValue.selection.baseOffset;
//     if (newOffset > newText.length) {
//       newOffset = newText.length;
//     }
//
//     return TextEditingValue(
//       text: newText,
//       selection: TextSelection.collapsed(offset: newOffset),
//     );
//   }
//
//   String _toEnglish(String input) {
//     const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
//     const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
//
//     String result = input;
//     for (int i = 0; i < persian.length; i++) {
//       result = result.replaceAll(persian[i], english[i]);
//     }
//     return result;
//   }
// }
//
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_bloc.dart';
// import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_event.dart';
// import 'package:open_file/open_file.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart';
// import 'dart:io';
// import 'dart:convert';
// import 'package:path_provider/path_provider.dart';
// import 'package:universal_html/html.dart' as html;
//
// class LaunchUtil {
//   static Future<void> launchWeb(String? url, String id) async {
//     if (url == null || url.isEmpty) return;
//
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         print('🚀 Launching web with ID: $id');
//         await launchUrl(uri, webOnlyWindowName: '_blank');
//       }
//     } catch (e) {
//       debugPrint('Error launching web: $e');
//     }
//   }
//
//   // متد جدید با پشتیبانی از بازدید (بیصدا)
//   static Future<void> launchWebWithVisit(
//       BuildContext context,
//       String? url,
//       String linkId,
//       ) async {
//     if (url == null || url.isEmpty) return;
//
//     try {
//       final visitBloc = context.read<VisitBloc>();
//
//       // اضافه کردن رویداد افزایش بازدید (کاربر چیزی نمی‌بینه)
//       visitBloc.add(IncreaseVisitEvent(
//         linkId: linkId,
//         linkUrl: url,
//       ));
//     } catch (e) {
//       // اگر Bloc در دسترس نبود، فقط لینک را باز کن
//       await launchWeb(url, linkId);
//       debugPrint('VisitBloc not available: $e');
//     }
//   }
//
//   static Future<void> launchWebMe(String? url) async {
//     if (url == null || url.isEmpty) return;
//
//     try {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         print('inam hast');
//         await launchUrl(uri, webOnlyWindowName: '_blank');
//       }
//     } catch (e) {
//       debugPrint('Error launching web: $e');
//     }
//   }
//
//   static Future<void> launchEmail(String? email) async {
//     if (email == null || email.isEmpty) return;
//
//     try {
//       final uri = Uri.parse('mailto:$email');
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri);
//       }
//     } catch (e) {
//       debugPrint('Error launching email: $e');
//     }
//   }
//
//   static Future<void> launchPhone(String? phoneNumber) async {
//     if (phoneNumber == null || phoneNumber.isEmpty) return;
//
//     try {
//       final uri = Uri(scheme: 'tel', path: phoneNumber);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri);
//       }
//     } catch (e) {
//       debugPrint('Error launching phone: $e');
//     }
//   }
//
//   static Future<void> launchSms(String? phoneNumber) async {
//     if (phoneNumber == null || phoneNumber.isEmpty) return;
//
//     try {
//       final uri = Uri(scheme: 'sms', path: phoneNumber);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri);
//       }
//     } catch (e) {
//       debugPrint('Error launching SMS: $e');
//     }
//   }
//
//   static void copyToClipboard(BuildContext context, String? text, String label) {
//     if (text == null || text.isEmpty) return;
//
//     Clipboard.setData(ClipboardData(text: text));
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$label کپی شد!'),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }
//
//   static Future<void> shareContact(BuildContext context, String vcfContent, String fileName) async {
//     try {
//       if (kIsWeb) {
//         // ===== وب =====
//         final bytes = utf8.encode(vcfContent);
//         final blob = html.Blob([bytes], 'text/vcard;charset=utf-8');
//         final url = html.Url.createObjectUrlFromBlob(blob);
//
//         final anchor = html.AnchorElement(href: url)
//           ..setAttribute('download', fileName)
//           ..style.display = 'none';
//         html.document.body!.append(anchor);
//         anchor.click();
//
//         html.Url.revokeObjectUrl(url);
//         anchor.remove();
//
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('✅ فایل vcf دانلود شد'),
//               duration: Duration(seconds: 3),
//             ),
//           );
//         }
//       } else {
//         // ===== موبایل و دسکتاپ =====
//         final directory = await getTemporaryDirectory();
//         final file = File('${directory.path}/$fileName');
//         await file.writeAsString(vcfContent);
//
//         // اندروید: سعی کن با OpenFile باز کنی
//         if (Platform.isAndroid) {
//           try {
//             final result = await OpenFile.open(
//               file.path,
//               type: 'text/vcard',
//             );
//
//             if (result.type != ResultType.done && context.mounted) {
//               await Share.shareXFiles(
//                 [XFile(file.path, mimeType: 'text/vcard')],
//                 text: 'ذخیره تماس',
//               );
//             }
//
//             if (context.mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('✅ مخاطب ذخیره شد'),
//                   duration: Duration(seconds: 2),
//                 ),
//               );
//             }
//           } catch (e) {
//             // اگر OpenFile کار نکرد، از Share استفاده کن
//             await Share.shareXFiles(
//               [XFile(file.path, mimeType: 'text/vcard')],
//               text: 'ذخیره تماس',
//             );
//
//             if (context.mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('✅ فایل vcf به اشتراک گذاشته شد'),
//                   duration: Duration(seconds: 2),
//                 ),
//               );
//             }
//           }
//         } else {
//           // iOS و سایر پلتفرم‌ها
//           await Share.shareXFiles(
//             [XFile(file.path, mimeType: 'text/vcard')],
//             text: 'ذخیره تماس',
//           );
//
//           if (context.mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text('✅ فایل vcf به اشتراک گذاشته شد'),
//                 duration: Duration(seconds: 2),
//               ),
//             );
//           }
//         }
//       }
//     } catch (e) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('❌ خطا: $e'),
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//       debugPrint('Error sharing contact: $e');
//     }
//   }
// }
//
// // lib/core/data/services/appwrite_service.dart
// import 'package:appwrite/appwrite.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/models/appointment_domain.dart';
// import 'package:link_mita/core/data/models/appointment_models.dart';
// import 'package:link_mita/core/data/models/working_hour_model.dart';
// import 'package:shamsi_date/shamsi_date.dart';
//
// @lazySingleton
// class AppwriteService {
//   late final Client _client;
//   late final Databases _databases;
//
//   static const String endpoint = 'https://p.tmapp.ir/v1';
//   static const String projectId = '6a33c3ab002a69762b8d';
//   static const String databaseId = '6a33c3d8002c94b1221a';
//   static const String collectionId = 'profile_links';
//   static const String collectionProfilesId = 'profiles';
//   static const String collectionAppointmentsId = 'appointments';
//   static const String categoriesCollection = 'profile_categories';
//   static const String itemsCollection = 'category_items';
//   static const String collectionWorkingHoursId = 'working_hours';
//
//   AppwriteService() {
//     _client = Client().setEndpoint(endpoint).setProject(projectId);
//     _databases = Databases(_client);
//   }
//
//   Future<List<WorkingHour>> getWorkingHours(String profileId) async {
//     try {
//
//       final response = await _databases.listDocuments(
//         databaseId: databaseId,
//         collectionId: collectionWorkingHoursId,
//         queries: [
//           Query.equal('profile_id', profileId),
//           Query.equal('is_active', 1),
//         ],
//       );
//
//
//       if (response.documents.isEmpty) {
//
//         return [];
//       }
//
//       final models = response.documents
//           .map((doc) {
//
//         return WorkingHourModel.fromJson(doc.data);
//       })
//           .toList();
//
//       final result = models.map((model) => WorkingHour.fromModel(model)).toList();
//
//       return result;
//     } catch (e) {
//
//       throw Exception('خطا در دریافت ساعات کاری: $e');
//     }
//   }
//
//
//   Future<List<Appointment>> getAppointmentsByDate(
//       String profileId,
//       String date,
//       ) async {
//     try {
//       List<AppointmentModel> allModels = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.equal('appointment_date_only', date),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await _databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: collectionAppointmentsId,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') ||
//                 status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         final models = filteredDocs
//             .map((doc) => AppointmentModel.fromJson(doc.data))
//             .toList();
//
//         allModels.addAll(models);
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       return allModels
//           .map((model) => Appointment.fromModel(model))
//           .where((app) => app.isRegistered)
//           .toList();
//     } catch (e) {
//       return [];
//     }
//   }
//
//   Future<Appointment> createAppointment({
//     required String profileId,
//     required String userFullname,
//     required String userPhone,
//     required String appointmentDate,
//     required String appointmentTimeStart,
//     required String appointmentTimeEnd,
//     required int serviceDuration,
//   }) async {
//     final data = {
//       'profile_id': profileId,
//       'user_fullname': userFullname,
//       'user_phone': userPhone,
//       'appointment_date_only': appointmentDate,
//       'appointment_time_start': appointmentTimeStart,
//       'appointment_time_end': appointmentTimeEnd,
//       'status': ['registered'],
//       'service_duration': serviceDuration,
//     };
//
//     final response = await _databases.createDocument(
//       databaseId: databaseId,
//       collectionId: collectionAppointmentsId,
//       documentId: ID.unique(),
//       data: data,
//     );
//
//     final model = AppointmentModel.fromJson(response.data);
//     return Appointment.fromModel(model);
//   }
//
//   // ============================================================
//   // SEARCH APPOINTMENTS
//   // ============================================================
//
//   Future<List<Appointment>> searchAppointments({
//     required String profileId,
//     required String phone,
//   }) async {
//     try {
//       List<AppointmentModel> allModels = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.equal('user_phone', phone),
//           Query.orderDesc('appointment_date_only'),
//           Query.orderDesc('appointment_time_start'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await _databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: collectionAppointmentsId,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') ||
//                 status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         final models = filteredDocs
//             .map((doc) => AppointmentModel.fromJson(doc.data))
//             .toList();
//
//         allModels.addAll(models);
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       return allModels
//           .map((model) => Appointment.fromModel(model))
//           .where((app) => app.isRegistered)
//           .toList();
//     } catch (e) {
//       throw Exception('خطا در جستجوی رزروها: $e');
//     }
//   }
//
//   // ============================================================
//   // PROFILE
//   // ============================================================
//
//   Future<Map<String, dynamic>> getProfile(String profileId) async {
//     try {
//       final result = await _databases.getDocument(
//         databaseId: databaseId,
//         collectionId: collectionProfilesId,
//         documentId: profileId,
//       );
//       return result.data;
//     } catch (e) {
//       throw Exception('خطا در دریافت پروفایل: $e');
//     }
//   }
//
//
//   Future<void> increaseVisit(String documentId) async {
//     try {
//       await _databases.incrementDocumentAttribute(
//         databaseId: databaseId,
//         collectionId: collectionId,
//         documentId: documentId,
//         attribute: 'visit',
//         value: 1,
//       );
//     } on AppwriteException catch (e) {
//
//     } catch (e) {
//
//     }
//   }
//
//   // متدهای جدید برای کالکشن‌ها
//   Future<List<Map<String, dynamic>>> getCategories(String profileId) async {
//     try {
//       final response = await _databases.listDocuments(
//         databaseId: databaseId,
//         collectionId: categoriesCollection,
//         queries: [
//           Query.equal('profile_id', profileId),
//           Query.equal('is_active', true),
//         ],
//       );
//       return response.documents.map((e) => e.data).toList();
//     } catch (e) {
//
//       return [];
//     }
//   }
//
//   Future<List<Map<String, dynamic>>> getCategoryItems(
//       String categoryId, {
//         int offset = 0,
//         int limit = 10,
//       }) async {
//     try {
//       final response = await _databases.listDocuments(
//         databaseId: databaseId,
//         collectionId: itemsCollection,
//         queries: [
//           Query.equal('profile_category_id', categoryId),
//           Query.equal('is_active', true),
//           Query.limit(limit),
//           Query.offset(offset),
//         ],
//       );
//       return response.documents.map((e) => e.data).toList();
//     } catch (e) {
//
//       return [];
//     }
//   }
//
//
//   // ✅ متد getProfile برگرداندن Document.data به جای خود Document
//   Future<Map<String, dynamic>> getProfiles(String profileId) async {
//     try {
//       final result = await _databases.getDocument(
//         databaseId: databaseId,
//         collectionId: collectionProfilesId,
//         documentId: profileId,
//       );
//       return result.data; // ← برگرداندن data
//     } catch (e) {
//       throw Exception('خطا در دریافت پروفایل: $e');
//     }
//   }
//
//   Future<Map<String, dynamic>> getMonthlyAppointments(
//       String profileId,
//       int year,
//       int month,
//       ) async {
//     try {
//       final jalaliMonth = Jalali(year, month, 1);
//       final daysInMonth = jalaliMonth.monthLength;
//
//       final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
//       final endDate =
//           '$year-${month.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';
//
//       List<Map<String, dynamic>> allDocuments = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.greaterThanEqual('appointment_date_only', startDate),
//           Query.lessThanEqual('appointment_date_only', endDate),
//           Query.orderAsc('appointment_date_only'),
//           Query.orderAsc('appointment_time'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await _databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: collectionAppointmentsId,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') ||
//                 status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         allDocuments.addAll(filteredDocs.map((e) => e.data).toList());
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       final grouped = <String, List<Map<String, dynamic>>>{};
//       for (var doc in allDocuments) {
//         final date = doc['appointment_date_only'] as String? ?? '';
//         if (date.isNotEmpty) {
//           if (!grouped.containsKey(date)) {
//             grouped[date] = [];
//           }
//           grouped[date]!.add(doc);
//         }
//       }
//
//       return {
//         collectionAppointmentsId: allDocuments,
//         'groupedByDate': grouped,
//         'total': allDocuments.length,
//       };
//     } catch (e) {
//       return {'error': 'خطا در دریافت رزروهای ماه: $e'};
//     }
//   }
//
//   Future<List<Map<String, dynamic>>> getAppointmentsForDate(
//       String profileId,
//       String date,
//       ) async {
//     try {
//       List<Map<String, dynamic>> allDocuments = [];
//       String? cursor;
//       bool hasMore = true;
//       const int limit = 100;
//
//       while (hasMore) {
//         final queries = [
//           Query.equal('profile_id', profileId),
//           Query.equal('appointment_date_only', date),
//           Query.orderAsc('appointment_time'),
//           Query.limit(limit),
//         ];
//
//         if (cursor != null) {
//           queries.add(Query.cursorAfter(cursor));
//         }
//
//         final result = await _databases.listDocuments(
//           databaseId: databaseId,
//           collectionId: collectionAppointmentsId,
//           queries: queries,
//         );
//
//         final filteredDocs = result.documents.where((doc) {
//           final status = doc.data['status'];
//           if (status is List) {
//             return status.contains('registered') ||
//                 status.contains('confirmed');
//           }
//           if (status is String) {
//             return status == 'registered' || status == 'confirmed';
//           }
//           return false;
//         }).toList();
//
//         allDocuments.addAll(filteredDocs.map((e) => e.data).toList());
//
//         if (result.documents.length < limit) {
//           hasMore = false;
//         } else {
//           cursor = result.documents.last.$id;
//         }
//       }
//
//       return allDocuments;
//     } catch (e) {
//       throw Exception('خطا در دریافت رزروها: $e');
//     }
//   }
//
//
// }
//
//
//
//
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
// import '../models/appointment_domain.dart';
//
//
// abstract class AppointmentRemoteDataSource {
//   Future<List<WorkingHour>> getWorkingHours(String profileId);
//   Future<List<Appointment>> getAppointmentsByDate(
//       String profileId,
//       String date,
//       );
//   Future<Appointment> createAppointment({
//     required String profileId,
//     required String userFullname,
//     required String userPhone,
//     required String appointmentDate,
//     required String appointmentTimeStart,
//     required String appointmentTimeEnd,
//     required int serviceDuration,
//   });
//   Future<List<Appointment>> searchAppointments({
//     required String profileId,
//     required String phone,
//   });
//   Future<Map<String, dynamic>> getProfile(String profileId);
// }
//
// @LazySingleton(as: AppointmentRemoteDataSource)
// class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const AppointmentRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<List<WorkingHour>> getWorkingHours(String profileId) async {
//     return await _appwriteService.getWorkingHours(profileId);
//   }
//
//   @override
//   Future<List<Appointment>> getAppointmentsByDate(
//       String profileId,
//       String date,
//       ) async {
//     return await _appwriteService.getAppointmentsByDate(profileId, date);
//   }
//
//   @override
//   Future<Appointment> createAppointment({
//     required String profileId,
//     required String userFullname,
//     required String userPhone,
//     required String appointmentDate,
//     required String appointmentTimeStart,
//     required String appointmentTimeEnd,
//     required int serviceDuration,
//   }) async {
//     return await _appwriteService.createAppointment(
//       profileId: profileId,
//       userFullname: userFullname,
//       userPhone: userPhone,
//       appointmentDate: appointmentDate,
//       appointmentTimeStart: appointmentTimeStart,
//       appointmentTimeEnd: appointmentTimeEnd,
//       serviceDuration: serviceDuration,
//     );
//   }
//
//   @override
//   Future<List<Appointment>> searchAppointments({
//     required String profileId,
//     required String phone,
//   }) async {
//     return await _appwriteService.searchAppointments(
//       profileId: profileId,
//       phone: phone,
//     );
//   }
//
//   @override
//   Future<Map<String, dynamic>> getProfile(String profileId) async {
//     return await _appwriteService.getProfile(profileId);
//   }
// }
//
// // lib/core/data/datasource/category_remote_datasource.dart
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
// import 'package:link_mita/core/data/models/category_model.dart';
//
// abstract class CategoryRemoteDataSource {
//   Future<List<CategoryModel>> getCategories(String profileId);
//   Future<List<CategoryItemModel>> getCategoryItems(
//       String categoryId, {
//         int offset,
//         int limit,
//       });
// }
//
// @LazySingleton(as: CategoryRemoteDataSource)
// class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const CategoryRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<List<CategoryModel>> getCategories(String profileId) async {
//     final data = await _appwriteService.getCategories(profileId);
//     return data.map((e) => CategoryModel.fromJson(e)).toList();
//   }
//
//   @override
//   Future<List<CategoryItemModel>> getCategoryItems(
//       String categoryId, {
//         int offset = 0,
//         int limit = 10,
//       }) async {
//     final data = await _appwriteService.getCategoryItems(
//       categoryId,
//       offset: offset,
//       limit: limit,
//     );
//     return data.map((e) => CategoryItemModel.fromJson(e)).toList();
//   }
// }
//
//
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/models/domain_response_model.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
// import 'package:link_mita/core/data/network/api_constant.dart';
//
// abstract class DomainRemoteDataSource {
//   Future<DomainResponseModel> sendDomainRequest(String domain);
//   Future<DomainResponseModel> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRemoteDataSource)  // ← این annotation مهم است
// class DomainRemoteDataSourceImpl implements DomainRemoteDataSource {
//   final ApiClient apiClient;
//
//   const DomainRemoteDataSourceImpl(this.apiClient);
//
//   @override
//   Future<DomainResponseModel> sendDomainRequest(String domain) {
//
//     // print('az domain mizaneh');
//     print(domain);
//     return apiClient.postTM(
//       ApiConstant.executions,
//       data: {'domain': domain},
//       converter: (e) => DomainResponseModel.fromJson(e),
//     );
//   }
//
//   @override
//   Future<DomainResponseModel> sendPathRequest(String path) {
//
//     //  print('az path mizaneh');
//     print(path);
//     return apiClient.postTM(
//
//       ApiConstant.executions,
//       data: {'path': path},
//       converter: (e) => DomainResponseModel.fromJson(e),
//     );
//   }
// }
//
// // lib/core/data/datasource/visit_remote_datasource.dart
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/services/appwrite_service.dart';
//
// abstract class VisitRemoteDataSource {
//   Future<void> increaseVisit(String linkId);
// }
//
// @LazySingleton(as: VisitRemoteDataSource)
// class VisitRemoteDataSourceImpl implements VisitRemoteDataSource {
//   final AppwriteService _appwriteService;
//
//   const VisitRemoteDataSourceImpl(this._appwriteService);
//
//   @override
//   Future<void> increaseVisit(String linkId) async {
//     // فقط بازدید رو افزایش بده، هیچ چیزی برنگردون
//     await _appwriteService.increaseVisit(linkId);
//   }
// }
//
// abstract class BaseException implements Exception {
//   final String? message;
//
//   BaseException(this.message);
// }
//
// class RemoteException extends BaseException {
//   final int? status;
//
//   RemoteException({String? message, this.status}) : super(message);
// }
//
// class LocalException extends BaseException {
//   LocalException({String? message}) : super(message);
// }
//
// import 'package:equatable/equatable.dart';
//
// class Failure extends Equatable {
//   final String message;
//
//   const Failure({required this.message});
//
//   @override
//   List<Object?> get props => [message];
// }
// import 'appointment_models.dart';
// import 'working_hour_model.dart';
//
// // ============================================================
// // WORKING HOUR (DOMAIN)
// // ============================================================
//
// class WorkingHour {
//   final String id;
//   final String profileId;
//   final int dayOfWeek;
//   final String startTime;
//   final String endTime;
//   final int isActive;
//   final String? lunchBreak;
//   final int breakDuration;
//   final int slotDuration;
//   final int slotGap;
//   final int breakAfterSlots;
//
//   WorkingHour({
//     required this.id,
//     required this.profileId,
//     required this.dayOfWeek,
//     required this.startTime,
//     required this.endTime,
//     required this.isActive,
//     this.lunchBreak,
//     required this.breakDuration,
//     required this.slotDuration,
//     required this.slotGap,
//     required this.breakAfterSlots,
//   });
//
//   factory WorkingHour.fromModel(WorkingHourModel model) {
//     return WorkingHour(
//       id: model.id ?? '',
//       profileId: model.profileId ?? '',
//       dayOfWeek: model.dayOfWeek,        // الان required هست و int
//       startTime: model.startTime,         // الان required هست
//       endTime: model.endTime,             // الان required هست
//       isActive: model.isActive,           // الان required هست و int
//       lunchBreak: model.lunchBreak,
//       breakDuration: model.breakDuration, // الان required هست و int
//       slotDuration: model.slotDuration,   // الان required هست و int
//       slotGap: model.slotGap,             // الان required هست و int
//       breakAfterSlots: model.breakAfterSlots, // الان required هست و int
//     );
//   }
//
//   WorkingHourModel toModel() {
//     return WorkingHourModel(
//       id: id,
//       profileId: profileId,
//       dayOfWeek: dayOfWeek,
//       startTime: startTime,
//       endTime: endTime,
//       isActive: isActive,
//       lunchBreak: lunchBreak,
//       breakDuration: breakDuration,
//       slotDuration: slotDuration,
//       slotGap: slotGap,
//       breakAfterSlots: breakAfterSlots,
//     );
//   }
//
//   (String start, String end)? getLunchBreakTimes() {
//     if (lunchBreak == null || lunchBreak!.isEmpty) return null;
//     final parts = lunchBreak!.split('-');
//     if (parts.length != 2) return null;
//     return (parts[0].trim(), parts[1].trim());
//   }
// }
//
// // ============================================================
// // APPOINTMENT (DOMAIN)
// // ============================================================
//
// class Appointment {
//   final String id;
//   final String profileId;
//   final String userFullname;
//   final String userPhone;
//   final String appointmentDateOnly;
//   final String appointmentTimeStart;
//   final String appointmentTimeEnd;
//   final int serviceDuration;
//   final List<dynamic> status;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//
//   Appointment({
//     required this.id,
//     required this.profileId,
//     required this.userFullname,
//     required this.userPhone,
//     required this.appointmentDateOnly,
//     required this.appointmentTimeStart,
//     required this.appointmentTimeEnd,
//     required this.serviceDuration,
//     required this.status,
//     required this.createdAt,
//     required this.updatedAt,
//   });
//
//   factory Appointment.fromModel(AppointmentModel model) {
//     List<dynamic> statusList = [];
//     if (model.status != null) {
//       statusList = model.status!;
//     }
//
//     return Appointment(
//       id: model.id ?? '',
//       profileId: model.profileId ?? '',
//       userFullname: model.userFullname ?? 'ناشناس',
//       userPhone: model.userPhone ?? '',
//       appointmentDateOnly: model.appointmentDateOnly ?? '',
//       appointmentTimeStart: model.appointmentTimeStart ?? '',
//       appointmentTimeEnd: model.appointmentTimeEnd ?? '',
//       serviceDuration: model.serviceDuration ?? 25,
//       status: statusList,
//       createdAt: model.createdAt != null
//           ? DateTime.tryParse(model.createdAt!) ?? DateTime.now()
//           : DateTime.now(),
//       updatedAt: model.updatedAt != null
//           ? DateTime.tryParse(model.updatedAt!) ?? DateTime.now()
//           : DateTime.now(),
//     );
//   }
//
//   AppointmentModel toModel() {
//     return AppointmentModel(
//       id: id,
//       profileId: profileId,
//       userFullname: userFullname,
//       userPhone: userPhone,
//       appointmentDateOnly: appointmentDateOnly,
//       appointmentTimeStart: appointmentTimeStart,
//       appointmentTimeEnd: appointmentTimeEnd,
//       serviceDuration: serviceDuration,
//       status: status.map((e) => e.toString()).toList(),
//       createdAt: createdAt.toIso8601String(),
//       updatedAt: updatedAt.toIso8601String(),
//     );
//   }
//
//   bool get isRegistered {
//     if (status.isEmpty) return false;
//     return status.any((s) => s.toString().toLowerCase() == 'registered');
//   }
// }
//
// // ============================================================
// // SLOT STATE
// // ============================================================
//
// enum SlotState { available, occupied, past, lunch, selected }
//
// // ============================================================
// // TIME SLOT
// // ============================================================
//
// class TimeSlot {
//   final String startTime;
//   final String endTime;
//   final int duration;
//   final SlotState state;
//   final Appointment? appointment;
//
//   const TimeSlot({
//     required this.startTime,
//     required this.endTime,
//     required this.duration,
//     this.state = SlotState.available,
//     this.appointment,
//   });
//
//   TimeSlot copyWith({
//     String? startTime,
//     String? endTime,
//     int? duration,
//     SlotState? state,
//     Appointment? appointment,
//   }) {
//     return TimeSlot(
//       startTime: startTime ?? this.startTime,
//       endTime: endTime ?? this.endTime,
//       duration: duration ?? this.duration,
//       state: state ?? this.state,
//       appointment: appointment ?? this.appointment,
//     );
//   }
// }
//
// // ============================================================
// // SLOT UI
// // ============================================================
//
// class SlotUI {
//   final String startTime;
//   final String endTime;
//   final bool isOccupied;
//   final bool isPast;
//   final bool isLunch;
//   final bool isSelected;
//   final String? appointmentUser;
//
//   const SlotUI({
//     required this.startTime,
//     required this.endTime,
//     this.isOccupied = false,
//     this.isPast = false,
//     this.isLunch = false,
//     this.isSelected = false,
//     this.appointmentUser,
//   });
//
//   factory SlotUI.fromTimeSlot(TimeSlot slot, {bool isSelected = false}) {
//     return SlotUI(
//       startTime: slot.startTime,
//       endTime: slot.endTime,
//       isOccupied: slot.state == SlotState.occupied,
//       isPast: slot.state == SlotState.past,
//       isLunch: slot.state == SlotState.lunch,
//       isSelected: isSelected,
//       appointmentUser: slot.appointment?.userFullname,
//     );
//   }
//
//   bool get isDisabled => isOccupied || isPast || isLunch;
//
//   String get statusText {
//     if (isPast) return 'گذشته';
//     if (isOccupied) return 'رزرو شده';
//     if (isLunch) return 'ناهار';
//     return 'قابل رزرو';
//   }
// }
//
// import 'package:equatable/equatable.dart';
//
// class DomainResponseModel extends Equatable {
//   final String type;
//   final String value;
//   final Map<String, dynamic> data;  // کل پاسخ را نگه می‌دارد
//   final int statusCode;
//   final bool isSuccess;
//
//   const DomainResponseModel({
//     required this.type,
//     required this.value,
//     required this.data,
//     required this.statusCode,
//     required this.isSuccess,
//   });
//
//   factory DomainResponseModel.fromJson(Map<String, dynamic> json) {
//     return DomainResponseModel(
//       type: json['type'] ?? 'domain',
//       value: json['value'] ?? '',
//       data: json,  // ← کل json را به عنوان data ذخیره کن
//       statusCode: json['statusCode'] ?? 200,
//       isSuccess: json['isSuccess'] ?? true,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'type': type,
//       'value': value,
//       'data': data,
//       'statusCode': statusCode,
//       'isSuccess': isSuccess,
//     };
//   }
//
//   @override
//   List<Object?> get props => [type, value, statusCode, isSuccess];
// }
// import 'package:json_annotation/json_annotation.dart';
//
// part 'profile_response_model.g.dart';
//
// enum PageType {
//   @JsonValue('menu')
//   menu,
//   @JsonValue('portfolio')
//   portfolio,
//   @JsonValue('reserve')
//   reserve,
//   @JsonValue('Empty')
//   empty,
// }
//
// @JsonSerializable()
// class ProfileModel {
//   final String? fullname;
//   final String? brand_name;
//   final String? bio;
//   final String? phone;
//   final String? logo_url;
//   final String? path_url;
//   final String? domain_url;
//   final String? $id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   // ✅ فیلدهای جدید از دیتابیس
//   @JsonKey(fromJson: _pageTypeFromJson, toJson: _pageTypeToJson)
//   final List<PageType>? page_type;
//
//   final String? expire_date;
//   final bool? change_logo_color;
//   final bool? save_contact;
//   final bool? view_phone_number;
//
//   final List<BankCardModel>? bank_cards;
//   final List<ProfileLinkModel>? custom;
//   final List<ProfileLinkModel>? address;
//   final ProfileLinksModel? links;
//
//   ProfileModel({
//     this.fullname,
//     this.brand_name,
//     this.bio,
//     this.phone,
//     this.logo_url,
//     this.path_url,
//     this.domain_url,
//     this.$id,
//     this.$createdAt,
//     this.$updatedAt,
//     this.page_type,
//     this.expire_date,
//     this.change_logo_color,
//     this.save_contact,
//     this.view_phone_number,
//     this.bank_cards,
//     this.custom,
//     this.address,
//     this.links,
//   });
//
//   factory ProfileModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileModelToJson(this);
//
//   // ✅ Converters برای page_type
//   static List<PageType>? _pageTypeFromJson(dynamic value) {
//     if (value == null) return null;
//     if (value is String) {
//       // اگه رشته بود (مثل "portfolio, menu")
//       final types = value.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
//       return types.map((s) {
//         switch(s) {
//           case 'menu': return PageType.menu;
//           case 'portfolio': return PageType.portfolio;
//           case 'reserve': return PageType.reserve;
//           case 'Empty': return PageType.empty;
//           default: return PageType.empty;
//         }
//       }).toList();
//     } else if (value is List) {
//       // اگه لیست بود
//       return value.map((e) {
//         if (e is String) {
//           switch(e) {
//             case 'menu': return PageType.menu;
//             case 'portfolio': return PageType.portfolio;
//             case 'reserve': return PageType.reserve;
//             case 'Empty': return PageType.empty;
//             default: return PageType.empty;
//           }
//         }
//         return PageType.empty;
//       }).toList();
//     }
//     return null;
//   }
//
//   static dynamic _pageTypeToJson(List<PageType>? value) {
//     if (value == null) return null;
//     return value.map((e) => e.toString().split('.').last).toList();
//   }
// }
//
// @JsonSerializable()
// class ProfileLinksModel {
//   final List<ProfileLinkModel>? social;
//   final List<ProfileLinkModel>? audio;
//   final List<ProfileLinkModel>? video;
//   final List<ProfileLinkModel>? messenger;
//
//   ProfileLinksModel({
//     this.social,
//     this.audio,
//     this.video,
//     this.messenger,
//   });
//
//   factory ProfileLinksModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileLinksModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileLinksModelToJson(this);
// }
//
// @JsonSerializable()
// class ProfileResponseModel {
//   final bool success;
//   final String message;
//   final String searchMethod;
//   final ProfileModel profile;
//
//   ProfileResponseModel({
//     required this.success,
//     required this.message,
//     required this.searchMethod,
//     required this.profile,
//   });
//
//   factory ProfileResponseModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileResponseModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileResponseModelToJson(this);
// }
//
// @JsonSerializable()
// class BankCardModel {
//   final String? profile_id;
//   final String? card_number;
//   final String? shaba_number;
//   final String? icon_url;
//   final String? name_fa;
//   final String? fullname;
//   final String? $id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   BankCardModel({
//     this.profile_id,
//     this.card_number,
//     this.shaba_number,
//     this.icon_url,
//     this.name_fa,
//     this.fullname,
//     this.$id,
//     this.$createdAt,
//     this.$updatedAt,
//   });
//
//   factory BankCardModel.fromJson(Map<String, dynamic> json) =>
//       _$BankCardModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$BankCardModelToJson(this);
// }
//
// @JsonSerializable()
// class ProfileLinkModel {
//   final String? profile_id;
//   final String? icon_url;
//   final String? name_fa;
//   final String? link_url;
//   final String? type;
//   final int? visit;
//   final String? $id;
//   final String? $createdAt;
//   final String? $updatedAt;
//
//   ProfileLinkModel({
//     this.profile_id,
//     this.icon_url,
//     this.name_fa,
//     this.link_url,
//     this.type,
//     this.visit,
//     this.$id,
//     this.$createdAt,
//     this.$updatedAt,
//   });
//
//   factory ProfileLinkModel.fromJson(Map<String, dynamic> json) =>
//       _$ProfileLinkModelFromJson(json);
//
//   Map<String, dynamic> toJson() => _$ProfileLinkModelToJson(this);
// }
// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'profile_response_model.dart';
//
// // **************************************************************************
// // JsonSerializableGenerator
// // **************************************************************************
//
// ProfileModel _$ProfileModelFromJson(Map<String, dynamic> json) => ProfileModel(
//   fullname: json['fullname'] as String?,
//   brand_name: json['brand_name'] as String?,
//   bio: json['bio'] as String?,
//   phone: json['phone'] as String?,
//   logo_url: json['logo_url'] as String?,
//   path_url: json['path_url'] as String?,
//   domain_url: json['domain_url'] as String?,
//   $id: json[r'$id'] as String?,
//   $createdAt: json[r'$createdAt'] as String?,
//   $updatedAt: json[r'$updatedAt'] as String?,
//   page_type: ProfileModel._pageTypeFromJson(json['page_type']),
//   expire_date: json['expire_date'] as String?,
//   change_logo_color: json['change_logo_color'] as bool?,
//   save_contact: json['save_contact'] as bool?,
//   view_phone_number: json['view_phone_number'] as bool?,
//   bank_cards: (json['bank_cards'] as List<dynamic>?)
//       ?.map((e) => BankCardModel.fromJson(e as Map<String, dynamic>))
//       .toList(),
//   custom: (json['custom'] as List<dynamic>?)
//       ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//       .toList(),
//   address: (json['address'] as List<dynamic>?)
//       ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//       .toList(),
//   links: json['links'] == null
//       ? null
//       : ProfileLinksModel.fromJson(json['links'] as Map<String, dynamic>),
// );
//
// Map<String, dynamic> _$ProfileModelToJson(ProfileModel instance) =>
//     <String, dynamic>{
//       'fullname': instance.fullname,
//       'brand_name': instance.brand_name,
//       'bio': instance.bio,
//       'phone': instance.phone,
//       'logo_url': instance.logo_url,
//       'path_url': instance.path_url,
//       'domain_url': instance.domain_url,
//       r'$id': instance.$id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//       'page_type': ProfileModel._pageTypeToJson(instance.page_type),
//       'expire_date': instance.expire_date,
//       'change_logo_color': instance.change_logo_color,
//       'save_contact': instance.save_contact,
//       'view_phone_number': instance.view_phone_number,
//       'bank_cards': instance.bank_cards,
//       'custom': instance.custom,
//       'address': instance.address,
//       'links': instance.links,
//     };
//
// ProfileLinksModel _$ProfileLinksModelFromJson(Map<String, dynamic> json) =>
//     ProfileLinksModel(
//       social: (json['social'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       audio: (json['audio'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       video: (json['video'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//       messenger: (json['messenger'] as List<dynamic>?)
//           ?.map((e) => ProfileLinkModel.fromJson(e as Map<String, dynamic>))
//           .toList(),
//     );
//
// Map<String, dynamic> _$ProfileLinksModelToJson(ProfileLinksModel instance) =>
//     <String, dynamic>{
//       'social': instance.social,
//       'audio': instance.audio,
//       'video': instance.video,
//       'messenger': instance.messenger,
//     };
//
// ProfileResponseModel _$ProfileResponseModelFromJson(
//     Map<String, dynamic> json) =>
//     ProfileResponseModel(
//       success: json['success'] as bool,
//       message: json['message'] as String,
//       searchMethod: json['searchMethod'] as String,
//       profile: ProfileModel.fromJson(json['profile'] as Map<String, dynamic>),
//     );
//
// Map<String, dynamic> _$ProfileResponseModelToJson(
//     ProfileResponseModel instance) =>
//     <String, dynamic>{
//       'success': instance.success,
//       'message': instance.message,
//       'searchMethod': instance.searchMethod,
//       'profile': instance.profile,
//     };
//
// BankCardModel _$BankCardModelFromJson(Map<String, dynamic> json) =>
//     BankCardModel(
//       profile_id: json['profile_id'] as String?,
//       card_number: json['card_number'] as String?,
//       shaba_number: json['shaba_number'] as String?,
//       icon_url: json['icon_url'] as String?,
//       name_fa: json['name_fa'] as String?,
//       fullname: json['fullname'] as String?,
//       $id: json[r'$id'] as String?,
//       $createdAt: json[r'$createdAt'] as String?,
//       $updatedAt: json[r'$updatedAt'] as String?,
//     );
//
// Map<String, dynamic> _$BankCardModelToJson(BankCardModel instance) =>
//     <String, dynamic>{
//       'profile_id': instance.profile_id,
//       'card_number': instance.card_number,
//       'shaba_number': instance.shaba_number,
//       'icon_url': instance.icon_url,
//       'name_fa': instance.name_fa,
//       'fullname': instance.fullname,
//       r'$id': instance.$id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//     };
//
// ProfileLinkModel _$ProfileLinkModelFromJson(Map<String, dynamic> json) =>
//     ProfileLinkModel(
//       profile_id: json['profile_id'] as String?,
//       icon_url: json['icon_url'] as String?,
//       name_fa: json['name_fa'] as String?,
//       link_url: json['link_url'] as String?,
//       type: json['type'] as String?,
//       visit: (json['visit'] as num?)?.toInt(),
//       $id: json[r'$id'] as String?,
//       $createdAt: json[r'$createdAt'] as String?,
//       $updatedAt: json[r'$updatedAt'] as String?,
//     );
//
// Map<String, dynamic> _$ProfileLinkModelToJson(ProfileLinkModel instance) =>
//     <String, dynamic>{
//       'profile_id': instance.profile_id,
//       'icon_url': instance.icon_url,
//       'name_fa': instance.name_fa,
//       'link_url': instance.link_url,
//       'type': instance.type,
//       'visit': instance.visit,
//       r'$id': instance.$id,
//       r'$createdAt': instance.$createdAt,
//       r'$updatedAt': instance.$updatedAt,
//     };
//
// import 'package:dio/dio.dart';
// import 'package:dio_http_formatter/dio_http_formatter.dart';
// import 'package:flutter/foundation.dart';
// import 'package:link_mita/core/data/util/data_source_util.dart';
// import 'package:link_mita/core/data/util/isolate_parser.dart';
//
// typedef ResponseConverter<T> = T Function(dynamic response);
//
// class ApiClient {
//
//   late Dio _tmDio; // Dio جدید برای TM API
//
//   ApiClient() {
//
//     _tmDio = _createTMDio(); // Dio مخصوص TM
//   }
//
//
//
//
//
//
//   Dio _createTMDio() {
//     const baseUrl = 'https://api.p.tmapp.ir/executions';
//
//     final dio = Dio()
//       ..options = BaseOptions(
//         baseUrl: baseUrl,
//         headers: {
//
//           'Content-Type': 'application/json',
//           'X-Appwrite-Project': '6a33c3ab002a69762b8d',
//           'X-Appwrite-Key': 'standard_53bd34ab07a4b84de782759cf6a226866b0bbc4a8ae5f82f001a485c034a75e29ffdcab39c98b2f72e5f09cded878d8967fee2e4be1737748fe0ae577dcda11724fdcdf15f8318b3af3479cd9f1a4fe90513af4f83c10e529564fc755e97e4c038bc97c20e4527cf833e55d7c0136cc00cf9109f1fa27d46b6257a7f6a4a0a06',
//         },
//       )
//       ..interceptors.addAll([
//         if (kDebugMode) HttpFormatter(),
//       ]);
//
//     return dio;
//   }
//
//   Future<T> postTM<T>(
//       String url, {
//         required Map<String, dynamic> data,
//         required ResponseConverter<T> converter,
//         bool newIsolate = true,
//       }) async {
//     return DataSourceUtil.dioCatchOrThrow(() async {
//       Response response = await _tmDio.post(
//         url,
//         data: data,
//       );
//
//       final useIsolate = !kIsWeb && newIsolate;
//
//       if (!useIsolate) {
//         return converter(response.data);
//       }
//
//       final isolateParse = IsolateParser<T>(
//         response.data as Map<String, dynamic>,
//         converter,
//       );
//       return await isolateParse.parseInBackground();
//     });
//   }
//
//
//
//
// }
//
//
// // lib/core/data/network/api_constant.dart
// class ApiConstant {
//   static const String data = 'data.json';
//
//   // API جدید
//   static const String baseUrl = 'https://p.tmapp.ir/';
//   static const String executions = 'executions';
// }
//
// import 'package:dartz/dartz.dart';
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/datasource/domain_remote_datasource.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import 'package:link_mita/core/data/models/domain_response_model.dart';
// import 'package:link_mita/core/data/util/repository_util.dart';
//
// abstract class DomainRepository {
//   Future<Either<Failure, DomainResponseModel>> sendDomainRequest(String domain);
//   Future<Either<Failure, DomainResponseModel>> sendPathRequest(String path);
// }
//
// @LazySingleton(as: DomainRepository)  // ← این annotation مهم است
// class DomainRepositoryImpl implements DomainRepository {
//   final DomainRemoteDataSource remoteDataSource;
//
//   const DomainRepositoryImpl(this.remoteDataSource);
//
//   @override
//   Future<Either<Failure, DomainResponseModel>> sendDomainRequest(String domain) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => remoteDataSource.sendDomainRequest(domain),
//     );
//   }
//
//   @override
//   Future<Either<Failure, DomainResponseModel>> sendPathRequest(String path) async {
//     return RepositoryUtil.catchOrThrow(
//       body: () => remoteDataSource.sendPathRequest(path),
//     );
//   }
// }
//
// import 'package:dio/dio.dart';
// import '../error/exceptions.dart';
//
// class DataSourceUtil {
//   static Future<T> dioCatchOrThrow<T>(Future<T> Function() body) async {
//     try {
//       return await body();
//     } on DioException catch (e) {
//       throw RemoteException(message: e.response?.statusMessage);
//     } catch (e) {
//       throw RemoteException(message: 'Something went wrong!');
//     }
//   }
// }
//
//
// import 'package:flutter/foundation.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
//
// class IsolateParser<T> {
//   final Map<String, dynamic> json;
//
//   ResponseConverter<T> converter;
//
//   IsolateParser(this.json, this.converter);
//
//   Future<T> parseInBackground() async {
//     return compute((message) => _parseListOfJson(message), json);
//   }
//
//   T _parseListOfJson(Map<String, dynamic> json) {
//     return converter(json);
//   }
// }
// import 'package:dartz/dartz.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import '../error/exceptions.dart';
//
// class RepositoryUtil {
//   static Future<Either<Failure, T>> catchOrThrow<T>({
//     required Future<T> Function() body,
//     Future Function(Object e)? error,
//   }) async {
//     try {
//       return Right(await body());
//     } on BaseException catch (e) {
//       if (error != null) await error(e);
//       return Left(Failure(message: e.message ?? 'Something went wrong!'));
//     } catch (e) {
//       if (error != null) await error(e);
//       return const Left(Failure(message: 'Something went wrong!'));
//     }
//   }
// }import 'package:dartz/dartz.dart';
// import 'package:link_mita/core/data/error/failures.dart';
// import '../error/exceptions.dart';
//
// class RepositoryUtil {
//   static Future<Either<Failure, T>> catchOrThrow<T>({
//     required Future<T> Function() body,
//     Future Function(Object e)? error,
//   }) async {
//     try {
//       return Right(await body());
//     } on BaseException catch (e) {
//       if (error != null) await error(e);
//       return Left(Failure(message: e.message ?? 'Something went wrong!'));
//     } catch (e) {
//       if (error != null) await error(e);
//       return const Left(Failure(message: 'Something went wrong!'));
//     }
//   }
// }
//
// import 'package:injectable/injectable.dart';
// import 'package:link_mita/core/data/network/api_client.dart';
// import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_appointment/time_slot_service.dart';
//
//
//
//
// @module
// abstract class CoreInjectionModule {
//   @lazySingleton
//   ApiClient get apiClient => ApiClient();
// }
//
// extension GetItInjectableX on _i174.GetIt {
// // initializes the registration of main-scope dependencies inside of GetIt
//   _i174.GetIt init({
//     String? environment,
//     _i526.EnvironmentFilter? environmentFilter,
//   }) {
//     final gh = _i526.GetItHelper(
//       this,
//       environment,
//       environmentFilter,
//     );
//     final coreInjectionModule = _$CoreInjectionModule();
//     gh.lazySingleton<_i1013.ApiClient>(() => coreInjectionModule.apiClient);
//     gh.lazySingleton<_i193.AppwriteService>(() => _i193.AppwriteService());
//     gh.lazySingleton<_i739.TimeSlotService>(() => _i739.TimeSlotService());
//     gh.lazySingleton<_i410.AppointmentRemoteDataSource>(() =>
//         _i410.AppointmentRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
//     gh.factory<_i587.AppointmentBottomSheet>(() => _i587.AppointmentBottomSheet(
//       key: gh<_i409.Key>(),
//       profileId: gh<String>(),
//     ));
//     gh.lazySingleton<_i1005.CategoryRemoteDataSource>(
//             () => _i1005.CategoryRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
//     gh.lazySingleton<_i55.VisitRemoteDataSource>(
//             () => _i55.VisitRemoteDataSourceImpl(gh<_i193.AppwriteService>()));
//     gh.lazySingleton<_i701.DomainRemoteDataSource>(
//             () => _i701.DomainRemoteDataSourceImpl(gh<_i1013.ApiClient>()));
//     gh.lazySingleton<_i136.CategoryRepository>(() =>
//         _i136.CategoryRepositoryImpl(gh<_i1005.CategoryRemoteDataSource>()));
//     gh.lazySingleton<_i167.DomainRepository>(
//             () => _i167.DomainRepositoryImpl(gh<_i701.DomainRemoteDataSource>()));
//     gh.factory<_i610.ProfileBloc>(
//             () => _i610.ProfileBloc(gh<_i167.DomainRepository>()));
//     gh.lazySingleton<_i939.AppointmentRepository>(() =>
//         _i939.AppointmentRepositoryImpl(
//             gh<_i410.AppointmentRemoteDataSource>()));
//     gh.factory<_i9.CategoryBloc>(
//             () => _i9.CategoryBloc(gh<_i136.CategoryRepository>()));
//     gh.lazySingleton<_i435.VisitRepository>(
//             () => _i435.VisitRepositoryImpl(gh<_i55.VisitRemoteDataSource>()));
//     gh.factory<_i663.VisitBloc>(
//             () => _i663.VisitBloc(gh<_i435.VisitRepository>()));
//     gh.factory<_i405.AppointmentBloc>(() => _i405.AppointmentBloc(
//       gh<_i939.AppointmentRepository>(),
//       gh<_i739.TimeSlotService>(),
//     ));
//     return this;
//   }
// }
//
// class _$CoreInjectionModule extends _i331.CoreInjectionModule {}
//
//
// import 'package:get_it/get_it.dart';
// import 'package:injectable/injectable.dart';
//
// import 'injection.config.dart';
//
// final getIt = GetIt.instance;
//
// @InjectableInit(
//   initializerName: 'init',
//   preferRelativeImports: true,
//   asExtension: true,
// )
// void configureDependencies() => getIt.init();
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:fluttericon/typicons_icons.dart';
// import 'package:link_mita/core/data/models/profile_response_model.dart';
// import 'package:link_mita/core/di/injection.dart';
// import 'package:link_mita/core/presentation/home/constant/gap_constant.dart';
// import 'package:link_mita/core/presentation/home/extensions/responsive_extension.dart';
// import 'package:link_mita/core/presentation/home/profile/category/bottom_sheet_menu_portfolio/bloc/category_bloc.dart';
// import 'package:link_mita/core/presentation/home/profile/bloc_profile/profile_bloc.dart';
// import 'package:link_mita/core/presentation/home/profile/bloc_profile/profile_event.dart';
// import 'package:link_mita/core/presentation/home/profile/bloc_profile/profile_state.dart';
// import 'package:link_mita/core/presentation/home/profile/all_links/bloc/visit_bloc.dart';
// import 'package:link_mita/core/presentation/home/profile/all_links/all_links.dart';
// import 'package:link_mita/core/presentation/home/profile/bank_cards/Bank_cards_section.dart';
// import 'package:link_mita/core/presentation/home/profile/category/page_type.dart';
// import 'package:link_mita/core/presentation/home/profile/custom_link/custom_link_Item.dart';
// import 'package:link_mita/core/presentation/home/profile/emty_page/empty_state.dart';
// import 'package:link_mita/core/presentation/home/profile/footer/bottom_layout.dart';
// import 'package:link_mita/core/presentation/home/profile/footer/contact_layout.dart';
// import 'package:link_mita/core/presentation/home/profile/header/drawer/profile_drawer.dart';
// import 'package:link_mita/core/presentation/home/profile/header/drawer/toolbar.dart';
// import 'package:link_mita/core/presentation/home/profile/header/profile_header.dart';
// import 'package:link_mita/core/presentation/home/profile/links_address/links_address.dart';
// import 'package:link_mita/core/presentation/home/profile/header/widget/dark_mode_widget.dart';
// import 'package:link_mita/core/presentation/home/profile/widget_global/toolbar_text_widget.dart';
// import 'package:adaptive_theme/adaptive_theme.dart';
// import 'package:link_mita/core/presentation/home/constant/size_constant.dart';
// import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
// import 'package:flutter/foundation.dart';
// import 'category/bottom_sheet_appointment/bloc/appointment_bloc.dart';
//
// class ProfilePage extends StatefulWidget {
//   final String domain;
//   final String? path;
//
//   const ProfilePage({super.key, required this.domain, this.path});
//
//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }
//
// class _ProfilePageState extends State<ProfilePage> {
//   late final ProfileBloc _profileBloc;
//   final ItemScrollController _itemScrollController = ItemScrollController();
//
//   // ✅ کلیدهای جهانی برای هر بخش
//   final GlobalKey _profileHeaderKey = GlobalKey();
//   final GlobalKey _pageTypeKey = GlobalKey();
//   final GlobalKey _bankCardsKey = GlobalKey();
//   final GlobalKey _linksKey = GlobalKey();
//   final GlobalKey _addressKey = GlobalKey();
//   final GlobalKey _customLinksKey = GlobalKey();
//   final GlobalKey _contactKey = GlobalKey();
//
//   @override
//   void initState() {
//     super.initState();
//
//     debugPrint('================================');
//     debugPrint('PROFILE PAGE');
//     debugPrint('DOMAIN=${widget.domain}');
//     debugPrint('PATH=${widget.path}');
//     debugPrint('================================');
//
//     _profileBloc = getIt<ProfileBloc>()
//       ..add(GetProfileEvent(domain: widget.domain, path: widget.path));
//   }
//
//   @override
//   void dispose() {
//     _profileBloc.close();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(value: _profileBloc, child: _buildContent());
//   }
//
//   Widget _buildContent() {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider.value(value: _profileBloc),
//         BlocProvider(create: (context) => getIt<VisitBloc>()),
//         BlocProvider(create: (context) => getIt<CategoryBloc>()),
//         // ✅ اینجا CategoryBloc را ایجاد می‌کنیم
//         BlocProvider(create: (context) => getIt<AppointmentBloc>()),
//         // ✅ اضافه کنید
//       ],
//       child: ValueListenableBuilder(
//         valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
//         builder: (context, _, __) {
//           return Scaffold(
//             key: _scaffoldKey,
//             appBar: _appBar(context),
//             body: _body(context),
//             endDrawer: _drawer(context),
//           );
//         },
//       ),
//     );
//   }
//
//   // AppBar _appBar(BuildContext context) {
//   //   return AppBar(
//   //     centerTitle: false,
//   //     automaticallyImplyLeading: false,
//   //     titleSpacing: 32,
//   //     titleTextStyle: Theme.of(context).textTheme.titleSmall,
//   //     scrolledUnderElevation: 4,
//   //     shadowColor: Colors.grey.shade50.withOpacity(0.2),
//   //     title: _appBarContent(context),
//   //
//   //   );
//   // }
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   AppBar _appBar(BuildContext context) {
//     return AppBar(
//       centerTitle: false,
//       automaticallyImplyLeading: false,
//       titleSpacing: 32,
//       titleTextStyle: Theme.of(context).textTheme.titleSmall,
//       scrolledUnderElevation: 4,
//       shadowColor: Colors.grey.shade50.withOpacity(0.2),
//       title: _appBarContent(context),
//       actions: [
//         if (!context.isDisplayLargeThanTablet)
//           IconButton(
//             icon: Icon(Typicons.menu, size: 28),
//             onPressed: () {
//               _scaffoldKey.currentState?.openEndDrawer();
//             },
//             tooltip: 'منو',
//             color: Theme.of(context).iconTheme.color, // ✅ رنگ از Theme
//           ),
//       ],
//     );
//   }
//
//   Widget _appBarContent(BuildContext context) {
//     return BlocBuilder<ProfileBloc, ProfileState>(
//       builder: (context, state) {
//         String brandName = '@TmLink';
//         ProfileModel? profile;
//
//         if (state is GetProfileLoaded) {
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             profile = ProfileModel.fromJson(profileData['profile']);
//             final name = profile?.brand_name ?? '';
//             brandName = name.isNotEmpty ? '@$name' : '@TmLink';
//           }
//         }
//
//         return Center(
//           child: ConstrainedBox(
//             constraints: BoxConstraints(maxWidth: MaxSizeConstant.maxWidth),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   brandName,
//                   style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                     fontWeight: FontWeight.w900,
//                   ),
//                 ),
//                 if (context.isDisplayLargeThanTablet && profile != null)
//                   _toolbarItems(context, profile!),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _toolbarItems(BuildContext context, ProfileModel profile) {
//     final items = _generateToolbarItem(profile).reversed.toList();
//
//     return Row(
//       children: [
//         ...items
//             .map(
//               (e) => Padding(
//             padding: const EdgeInsets.only(left: 24),
//             child: ToolbarTextWidget(text: e.text, onTap: e.onTap),
//           ),
//         )
//             .toList(),
//         GapConstant.w24,
//         const DarkModeWidget(),
//       ],
//     );
//   }
//
//   Widget? _drawer(BuildContext context) {
//     if (context.isDisplayLargeThanTablet) return null;
//
//     return BlocBuilder<ProfileBloc, ProfileState>(
//       builder: (context, state) {
//         if (state is GetProfileLoaded) {
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             final profile = ProfileModel.fromJson(profileData['profile']);
//             return ProfileDrawer(items: _generateToolbarItem(profile));
//           }
//         }
//         return const SizedBox.shrink();
//       },
//     );
//   }
//
//   Widget _body(BuildContext context) {
//     return BlocBuilder<ProfileBloc, ProfileState>(
//       builder: (context, state) {
//         if (state is GetProfileLoading) {
//           return const Center(child: CircularProgressIndicator.adaptive());
//         }
//
//         if (state is GetProfileError) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text(
//                   '⚠️ خطا در اتصال',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'خطا: ${state.message}',
//                   style: const TextStyle(fontSize: 14, color: Colors.grey),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 16),
//                 const Text(
//                   '🔒🍬 لطفاً قند شکن خود را خاموش کنید و دوباره تلاش کنید',
//                   style: TextStyle(fontSize: 14, color: Colors.orange),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                   onPressed: () {
//                     context.read<ProfileBloc>().add(
//                       GetProfileEvent(domain: widget.domain, path: widget.path),
//                     );
//                   },
//                   child: const Text('تلاش دوباره'),
//                 ),
//               ],
//             ),
//           );
//         }
//         if (state is GetProfileLoaded) {
//           final profileData = state.data.data;
//           if (profileData.containsKey('profile')) {
//             final profile = ProfileModel.fromJson(profileData['profile']);
//             final items = _buildBodyItems(profile);
//
//             return ScrollablePositionedList.builder(
//               itemCount: items.length,
//               itemBuilder: (context, index) => items[index],
//               itemScrollController: _itemScrollController,
//             );
//           }
//           return const SizedBox.shrink();
//         }
//
//         return const SizedBox.shrink();
//       },
//     );
//   }
//
//   // ✅ متد اسکرول به یک کلید خاص
//   void _scrollToKey(GlobalKey key) {
//     final context = key.currentContext;
//     if (context != null) {
//       Scrollable.ensureVisible(
//         context,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   List<Widget> _buildBodyItems(ProfileModel profile) {
//     List<Widget> items = [];
//     int greyIndex = 0;
//
//     // ===== 1. هدر پروفایل =====
//     final hasHeaderInfo =
//         (profile.fullname != null && profile.fullname!.isNotEmpty) ||
//             (profile.bio != null && profile.bio!.isNotEmpty) ||
//             (profile.phone != null && profile.phone!.isNotEmpty) ||
//             (profile.logo_url != null && profile.logo_url!.isNotEmpty);
//
//     if (hasHeaderInfo) {
//       items.add(
//         Container(
//           key: _profileHeaderKey,
//           child: ProfileHeader(profile: profile),
//         ),
//       );
//     }
//
//     // ===== 2. بخش page_type =====
//     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
//       final filteredTypes = profile.page_type!
//           .where((type) => type != PageType.empty)
//           .toList();
//
//       if (filteredTypes.isNotEmpty) {
//         items.add(
//           Container(
//             key: _pageTypeKey,
//             child: PageTypeSection(
//               pageTypes: filteredTypes,
//               isGrey: greyIndex % 2 == 0,
//               profileId: profile.$id ?? '', // ✅ ارسال profileId
//             ),
//           ),
//         );
//         greyIndex++;
//       }
//     }
//
//     // ===== 3. شماره کارت =====
//     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
//       items.add(
//         Container(
//           key: _bankCardsKey,
//           child: BankCardsSection(
//             cards: profile.bank_cards!,
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 4. لینک‌ها =====
//     final hasLinks =
//         profile.links != null &&
//             ((profile.links!.social ?? []).isNotEmpty ||
//                 (profile.links!.audio ?? []).isNotEmpty ||
//                 (profile.links!.video ?? []).isNotEmpty ||
//                 (profile.links!.messenger ?? []).isNotEmpty);
//
//     if (hasLinks) {
//       items.add(
//         Container(
//           key: _linksKey,
//           child: AllLinksSection(
//             social: profile.links!.social ?? [],
//             audio: profile.links!.audio ?? [],
//             video: profile.links!.video ?? [],
//             messenger: profile.links!.messenger ?? [],
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 5. آدرس =====
//     if (profile.address != null && profile.address!.isNotEmpty) {
//       items.add(
//         Container(
//           key: _addressKey,
//           child: LinksAddressSection(
//             title: 'آدرس',
//             items: profile.address!,
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 6. لینک‌های سفارشی =====
//     if (profile.custom != null && profile.custom!.isNotEmpty) {
//       items.add(
//         Container(
//           key: _customLinksKey,
//           child: CustomLinksSection(
//             items: profile.custom!,
//             isGrey: greyIndex % 2 == 0,
//           ),
//         ),
//       );
//       greyIndex++;
//     }
//
//     // ===== 7. بخش Contact (ثابت) =====
//     items.add(
//       Container(
//         key: _contactKey,
//         child: ContactLayout(isGrey: greyIndex % 2 == 0),
//       ),
//     );
//     greyIndex++;
//     // ===== حالت خالی =====
//     if (items.isEmpty) {
//       items.add(const EmptyState());
//     }
//
//     // ===== فوتر =====
//     items.add(const BottomLayout());
//
//     return items;
//   }
//
//   List<ToolbarItem> _generateToolbarItem(ProfileModel profile) {
//     List<ToolbarItem> items = [];
//
//     // 1. اطلاعات من - همیشه
//     items.add(
//       ToolbarItem(
//         text: 'اطلاعات من',
//         onTap: () => _scrollToKey(_profileHeaderKey),
//       ),
//     );
//
//     if (profile.page_type != null && profile.page_type!.isNotEmpty) {
//       final filteredTypes = profile.page_type!
//           .where((type) => type != PageType.empty)
//           .toList();
//
//       if (filteredTypes.isNotEmpty) {
//         // ✅ نام مناسب برای نمایش
//         String toolbarText = 'دسته‌بندی';
//         if (filteredTypes.length == 1) {
//           final type = filteredTypes.first;
//           if (type == PageType.menu)
//             toolbarText = 'منو';
//           else if (type == PageType.portfolio)
//             toolbarText = 'نمونه کارها';
//           else if (type == PageType.reserve)
//             toolbarText = 'رزرو';
//         }
//
//         items.add(
//           ToolbarItem(
//             text: toolbarText,
//             onTap: () => _scrollToKey(_pageTypeKey),
//           ),
//         );
//       }
//     }
//
//     // 3. شماره کارت
//     if (profile.bank_cards != null && profile.bank_cards!.isNotEmpty) {
//       items.add(
//         ToolbarItem(
//           text: 'شماره کارت',
//           onTap: () => _scrollToKey(_bankCardsKey),
//         ),
//       );
//     }
//
//     // 4. ارتباط با من
//     final hasLinks =
//         profile.links != null &&
//             ((profile.links!.social != null && profile.links!.social!.isNotEmpty) ||
//                 (profile.links!.audio != null &&
//                     profile.links!.audio!.isNotEmpty) ||
//                 (profile.links!.video != null &&
//                     profile.links!.video!.isNotEmpty) ||
//                 (profile.links!.messenger != null &&
//                     profile.links!.messenger!.isNotEmpty));
//
//     if (hasLinks) {
//       items.add(
//         ToolbarItem(text: 'ارتباط با من', onTap: () => _scrollToKey(_linksKey)),
//       );
//     }
//
//     // 5. آدرس
//     if (profile.address != null && profile.address!.isNotEmpty) {
//       items.add(
//         ToolbarItem(text: 'آدرس', onTap: () => _scrollToKey(_addressKey)),
//       );
//     }
//
//     // 6. لینک‌های سفارشی
//     if (profile.custom != null && profile.custom!.isNotEmpty) {
//       items.add(
//         ToolbarItem(
//           text: 'لینک‌های سفارشی',
//           onTap: () => _scrollToKey(_customLinksKey),
//         ),
//       );
//     }
//
//     return items;
//   }
// }
//
//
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
