// import 'dart:async';
// import 'dart:convert';
// import 'dart:typed_data';
// import 'dart:html' as html;
// import 'dart:js' as js;
// import 'package:adminlinks/pages/auth/auth_login.dart';
// import 'package:adminlinks/pages/dashboard/dashboard.dart';
// import 'package:adminlinks/pages/service/offline.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:heic_to_png_jpg/heic_to_png_jpg.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:fluttericon/typicons_icons.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:shamsi_date/shamsi_date.dart';
// import 'package:dio/dio.dart';
// import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:http/http.dart' as http;

// class AppwriteService {
//   // ============================================================
//   // 🔑 دسترسی به Supabase Client
//   // ============================================================
//   static SupabaseClient get _client => Supabase.instance.client;

//   // ============================================================
//   // 🔑 Getters
//   // ============================================================
//   static String get userId => SharedPrefManager.userId;

//   static String get userEmail => SharedPrefManager.userEmail;

//   static String get userFullName => SharedPrefManager.userFullName;

//   static String get userBrandName => SharedPrefManager.userBrandName;

//   static String get userPhone => SharedPrefManager.userPhone;

//   static String get userPathUrl => SharedPrefManager.userPathUrl;

//   static String get userLogoUrl => SharedPrefManager.userLogoUrl;

//   static String get userBio => SharedPrefManager.userBio;

//   static String get userDomainUrl => SharedPrefManager.userDomainUrl;

//   static String get userFont => SharedPrefManager.userFont;

//   static List<String> get userPageType => SharedPrefManager.userPageType;

//   static int get userVisit => SharedPrefManager.userVisit;

//   static bool get userChangeLogoColor => SharedPrefManager.userChangeLogoColor;

//   static bool get userSaveContact => SharedPrefManager.userSaveContact;

//   static bool get userViewPhoneNumber => SharedPrefManager.userViewPhoneNumber;

//   static String get userExpireDate => SharedPrefManager.userExpireDate;

//   static String get documentId => SharedPrefManager.documentId;

//   static bool get isLoggedIn => SharedPrefManager.isLoggedIn;
//   // ============================================================
//   // 🎨 بنرها (Banners)
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getBanners(String profileId) async {
//     try {
//       final response = await _client
//           .from('banners')
//           .select()
//           .eq('profiles_id', profileId)
//           .order('sort_order', ascending: true)
//           .order('created_at', ascending: false);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting banners: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createBanner({
//     required String profileId,
//     required String imageUrl,
//     String? linkUrl,
//     int sortOrder = 0,
//     int isActive = 1,
//   }) async {
//     try {
//       return await _client
//           .from('banners')
//           .insert({
//             'profiles_id': profileId,
//             'image_url': imageUrl,
//             'link_url': linkUrl ?? '',
//             'sort_order': sortOrder,
//             'is_active': isActive,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating banner: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateBanner({
//     required String documentId,
//     required String imageUrl,
//     String? linkUrl,
//     int? sortOrder,
//     int? isActive,
//   }) async {
//     try {
//       final data = <String, dynamic>{'image_url': imageUrl};
//       if (linkUrl != null) data['link_url'] = linkUrl;
//       if (sortOrder != null) data['sort_order'] = sortOrder;
//       if (isActive != null) data['is_active'] = isActive;

//       await _client.from('banners').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating banner: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteBanner(String documentId) async {
//     try {
//       await _client.from('banners').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting banner: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 📜 مجوزها (Certificates)
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getCertificates(
//     String profileId,
//   ) async {
//     try {
//       final response = await _client
//           .from('certificates')
//           .select()
//           .eq('profiles_id', profileId)
//           .order('created_at', ascending: false);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting certificates: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createCertificate({
//     required String profileId,
//     required String imageUrl,
//     required String nameFa,
//     String? linkUrl,
//     int isActive = 1,
//   }) async {
//     try {
//       return await _client
//           .from('certificates')
//           .insert({
//             'profiles_id': profileId,
//             'image_url': imageUrl,
//             'name_fa': nameFa,
//             'link_url': linkUrl ?? '',
//             'is_active': isActive,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating certificate: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateCertificate({
//     required String documentId,
//     required String imageUrl,
//     required String nameFa,
//     String? linkUrl,
//     int? isActive,
//   }) async {
//     try {
//       final data = <String, dynamic>{'image_url': imageUrl, 'name_fa': nameFa};
//       if (linkUrl != null) data['link_url'] = linkUrl;
//       if (isActive != null) data['is_active'] = isActive;

//       await _client.from('certificates').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating certificate: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteCertificate(String documentId) async {
//     try {
//       await _client.from('certificates').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting certificate: $e');
//       return false;
//     }
//   }
//   // ============================================================
//   // 🆕 AUTH (اضافه شده)
//   // ============================================================

//   /// لاگین با ایمیل و رمز
//   static Future<AuthResponse> signInWithEmail({
//     required String email,
//     required String password,
//   }) async {
//     return await _client.auth.signInWithPassword(
//       email: email,
//       password: password,
//     );
//   }

//   /// خروج
//   static Future<void> signOut() async {
//     await _client.auth.signOut();
//   }

//   // ============================================================
//   // 📝 ثبت‌نام کاربر جدید (از طریق Edge Function)
//   // ============================================================
//   /// آدرس پروژه Supabase از همان کانفیگ `main.dart` خوانده می‌شود
//   /// (نیازی به SharedPrefManager نیست چون هنوز وارد نشده‌ایم).
//   ///
//   /// پاسخ موفق (HTTP 201):
//   /// ```
//   /// {
//   ///   "success": true,
//   ///   "user_id": "uuid",
//   ///   "email": "user@example.com",
//   ///   "path_url": "username",
//   ///   "message": "ثبت‌نام با موفقیت انجام شد...",
//   ///   "email_confirmed": false
//   /// }
//   /// ```
//   ///
//   /// پاسخ خطا:
//   /// ```
//   /// { "success": false, "error": "پیام خطا" }
//   /// ```
//   static Future<Map<String, dynamic>> registerUser({
//     required String email,
//     required String password,
//     required String apikeyPanel,
//     required String pathUrl,
//   }) async {
//     print('📝 registerUser: invoking "register-user"');
//     print('   📧 email: $email');
//     print('   👤 path_url: $pathUrl');

//     try {
//       final response = await _client.functions.invoke(
//         'register-user',
//         body: <String, String>{
//           'email': email,
//           'password': password,
//           'apikey_panel': apikeyPanel,
//           'path_url': pathUrl,
//         },
//       );

//       // 📦 بدنهٔ پاسخ (هم در موفقیت و هم در خطا JSON است)
//       final Map<String, dynamic> body = _parseFunctionBody(
//         response.data,
//         response.status,
//       );
//       if (body.isEmpty) {
//         return {
//           'success': false,
//           'error': 'پاسخ سرور نامعتبر است (کد ${response.status})',
//         };
//       }

//       // ✅ ثبت‌نام موفق
//       if (response.status == 201) {
//         print('✅ registerUser: success');
//         return body;
//       }

//       // ❌ خطای سرور (کدهای 400/409/500 ...)
//       return _errorFromBody(body, response.status);
//     } on FunctionException catch (e) {
//       // 🚨 خود Supabase هنگام کدهای غیر 2xx این استثنا را پرتاب می‌کند
//       print('❌ registerUser FunctionException: ${e.status} - ${e.details}');

//       final Map<String, dynamic> body = _parseFunctionBody(e.details, e.status);
//       return _errorFromBody(body, e.status);
//     } catch (e, stackTrace) {
//       print('❌ registerUser ERROR: $e');
//       print('❌ STACK TRACE: $stackTrace');
//       return {
//         'success': false,
//         'error': 'خطا در ارتباط با سرور. اینترنت خود را بررسی کنید.',
//       };
//     }
//   }

//   /// تبدیل بدنهٔ پاسخ به Map (در صورت نامعتبر بودن Map خالی برمی‌گرداند)
//   static Map<String, dynamic> _parseFunctionBody(dynamic data, int status) {
//     if (data is Map<String, dynamic>) return data;

//     if (data is String) {
//       try {
//         final decoded = jsonDecode(data);
//         if (decoded is Map<String, dynamic>) return decoded;
//       } catch (e) {
//         print('❌ registerUser: body is not JSON ($status)');
//       }
//     }

//     return <String, dynamic>{};
//   }

//   /// استخراج پیام خطای فارسی از بدنهٔ پاسخ
//   static Map<String, dynamic> _errorFromBody(
//     Map<String, dynamic> body,
//     int status,
//   ) {
//     final errorMsg = (body['error']?.toString().isNotEmpty ?? false)
//         ? body['error'].toString()
//         : 'خطا در ثبت‌نام (کد $status)';

//     print('❌ registerUser: $errorMsg');
//     return {'success': false, 'error': errorMsg};
//   }

//   // ============================================================
//   //  دریافت اطلاعات پنل کاربر (expire_date / page_type) از پروژه دیگر
//   // ============================================================
//   /// با استفاده از `apikey_panel` یک ریکوست POST به Edge Function پروژه
//   /// `pvexkrjvpluqrsqhtxkq` می‌زند و مقادیر `expire_date` و `page_type`
//   /// پروفایل کاربر را برمی‌گرداند.
//   ///
//   /// ساختار پاسخ:
//   /// ```
//   /// {
//   ///   "api_bucket": {
//   ///     "accessKey": "...", "secretKey": "...", "bucket": "...",
//   ///     "region": "...", "endpoint": "...", "publicUrl": "..."
//   ///   },
//   ///   "profile": {
//   ///     "expire_date": "1405-12-28",
//   ///     "page_type": "profile,menu,portfolio,..."
//   ///   }
//   /// }
//   /// ```
//   static const String _profileBucketUrl =
//       'https://pvexkrjvpluqrsqhtxkq.supabase.co/functions/v1/get-profile-bucket';

//   static Future<Map<String, dynamic>?> fetchProfileBucket({
//     required String apiKeyPanel,
//   }) async {
//     if (apiKeyPanel.isEmpty) {
//       print('⚠️ fetchProfileBucket: apikey_panel is empty');
//       return null;
//     }

//     try {
//       final response = await http.post(
//         Uri.parse(_profileBucketUrl),
//         headers: <String, String>{'Content-Type': 'application/json'},
//         body: jsonEncode(<String, String>{'apikey_panel': apiKeyPanel}),
//       );

//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         print(
//           '❌ fetchProfileBucket: HTTP ${response.statusCode} -> ${response.body}',
//         );
//         return null;
//       }

//       final Map<String, dynamic> data =
//           jsonDecode(response.body) as Map<String, dynamic>;

//       print('✅ fetchProfileBucket: $data');

//       final profile = data['profile'];
//       if (profile is! Map) {
//         print('❌ fetchProfileBucket: invalid profile payload');
//         return null;
//       }

//       // 📦 کل پاسخ را برمی‌گردانیم تا `api_bucket` هم در دسترس باشد
//       // (آپلود عکسِ منو/نمونه‌کار/بنر/گواهی به این مقادیر نیاز دارد).
//       return Map<String, dynamic>.from(data);
//     } catch (e, stackTrace) {
//       print('❌ fetchProfileBucket ERROR: $e');
//       print('❌ STACK TRACE: $stackTrace');
//       return null;
//     }
//   }

//   // ============================================================
//   // 🔄 همگام‌سازی expire_date و page_type با پنل کاربر
//   // ============================================================
//   /// پروفایل را از Supabase می‌خواند، `apikey_panel` را ذخیره می‌کند، سپس
//   /// با آن مقادیر `expire_date` و `page_type` را از Edge Function گرفته و
//   /// هم در سشن محلی و هم در جدول `profiles` ذخیره می‌کند.
//   static Future<bool> refreshProfileFromPanel() async {
//     try {
//       final user = await findUserByPathUrl(SharedPrefManager.userPathUrl);
//       if (user == null) {
//         print('⚠️ refreshProfileFromPanel: user not found');
//         return false;
//       }

//       // 🆕 ذخیره apikey_panel
//       final apiKeyPanel = user['apikey_panel']?.toString() ?? '';
//       await SharedPrefManager.setApiKeyPanel(apiKeyPanel);

//       // 🌐 دریافت اطلاعات پنل
//       final bucket = await fetchProfileBucket(apiKeyPanel: apiKeyPanel);
//       if (bucket == null) return false;

//       final profile = bucket['profile'];
//       if (profile is! Map) {
//         print('❌ refreshProfileFromPanel: invalid profile payload');
//         return false;
//       }

//       // 📦 ذخیرهٔ تنظیمات فضای ابری (Arvan) برای آپلود عکس
//       // (منو / نمونه‌کار / بنر / گواهی). این مقادیر دیگر از جدول
//       // api_bucket خوانده نمی‌شوند — همگی از همین پاسخ می‌آیند.
//       final apiBucket = bucket['api_bucket'];
//       if (apiBucket is Map) {
//         await SharedPrefManager.saveArvanConfig(
//           accessKey:
//               apiBucket['accessKey']?.toString() ??
//               apiBucket['accesskey']?.toString() ??
//               '',
//           secretKey:
//               apiBucket['secretKey']?.toString() ??
//               apiBucket['secretkey']?.toString() ??
//               '',
//           bucket: apiBucket['bucket']?.toString() ?? '',
//           region: apiBucket['region']?.toString() ?? '',
//           endpoint: apiBucket['endpoint']?.toString() ?? '',
//           publicBaseUrl:
//               apiBucket['publicUrl']?.toString() ??
//               apiBucket['publicurl']?.toString() ??
//               '',
//           profileId: SharedPrefManager.userId,
//           apiKeyPanel: apiKeyPanel,
//         );
//         print('✅ refreshProfileFromPanel: api_bucket saved to prefs');
//       }

//       final expireDate =
//           profile['expire_date']?.toString() ??
//           SharedPrefManager.userExpireDate;

//       final pageTypeStr = profile['page_type']?.toString() ?? '';
//       final panelPageTypes = pageTypeStr
//           .split(',')
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();

//       // 🧑‍💼 برای کاربر عادی، page_type از پنل (که مساوی دسترسی‌های ادمین است)
//       // بازنویسی نمی‌شود. فقط مواردی که ادمین دیگر ندارد از کاربر گرفته می‌شود.
//       // برای ادمین، همان لیست پنل اعمال می‌شود.
//       final List<String> finalPageTypes;
//       if (SharedPrefManager.isAdmin) {
//         finalPageTypes = panelPageTypes;
//       } else {
//         // 📌 برای کاربر: page_type از خود ردیف پروفایل در DB خوانده می‌شود
//         // (تا تغییرات ادمین بلافاصله اعمال شود)، سپس محدود به دسترسی‌های
//         // فعلی ادمین می‌شود (چون پنل مشترک است).
//         final dbPageTypeStr = user['page_type']?.toString() ?? '';
//         final dbPageTypes = dbPageTypeStr
//             .split(',')
//             .map((e) => e.trim())
//             .where((e) => e.isNotEmpty)
//             .toList();
//         finalPageTypes = dbPageTypes
//             .where((t) => panelPageTypes.contains(t))
//             .toList();
//         print(
//           '👤 refreshProfileFromPanel (user): db=${dbPageTypes.length} types, '
//           'kept=$finalPageTypes (panel has ${panelPageTypes.length})',
//         );
//       }

//       // 💾 ذخیره در سشن محلی
//       await SharedPrefManager.instance.setString(
//         SharedPrefManager.keyUserExpireDate,
//         expireDate,
//       );
//       await SharedPrefManager.instance.setStringList(
//         SharedPrefManager.keyUserPageType,
//         finalPageTypes,
//       );
//       // 🆕 تاریخ ساخت پروفایل برای محاسبهٔ درصد پیشرفت اعتبار
//       await SharedPrefManager.setUserCreatedAt(user['created_at']?.toString());

//       // 🗄️ ذخیره در جدول profiles (Supabase)
//       final documentId =
//           user['document_id']?.toString() ?? user['id']?.toString() ?? '';
//       if (documentId.isNotEmpty) {
//         await _client
//             .from('profiles')
//             .update({
//               'expire_date': expireDate,
//               'page_type': finalPageTypes.join(','),
//             })
//             .eq('id', documentId);
//         print('✅ refreshProfileFromPanel: profiles row updated');
//       }

//       print(
//         '✅ refreshProfileFromPanel: expire_date=$expireDate, '
//         'page_type=$finalPageTypes',
//       );

//       return true;
//     } catch (e, stackTrace) {
//       print('❌ refreshProfileFromPanel ERROR: $e');
//       print('❌ STACK TRACE: $stackTrace');
//       return false;
//     }
//   }

//   // ============================================================
//   // 🗑️ پاک کردن جلسه
//   // ============================================================
//   static Future<void> clearSession() async {
//     try {
//       await _client.auth.signOut();
//     } catch (e) {
//       print('❌ SignOut error: $e');
//     }
//     await SharedPrefManager.clearAll();
//   }

//   static Future<Map<String, dynamic>?> findUserByPathUrl(String pathUrl) async {
//     try {
//       final response = await _client
//           .from('profiles')
//           .select()
//           .eq('path_url', pathUrl)
//           .maybeSingle();

//       if (response == null) return null;

//       // ✅ تبدیل به فرمت قدیمی
//       return {
//         'id': response['id']?.toString() ?? '',
//         'document_id': response['id']?.toString() ?? '', // ← alias
//         'user_id': response['user_id']?.toString() ?? '',
//         'fullname': response['fullname']?.toString() ?? '',
//         'brand_name': response['brand_name']?.toString() ?? '',
//         'bio': response['bio']?.toString() ?? '',
//         'path_url': response['path_url']?.toString() ?? '',
//         'phone': response['phone']?.toString() ?? '',
//         'logo_url': response['logo_url']?.toString() ?? '',
//         'domain_url': response['domain_url']?.toString() ?? '',
//         'expire_date': response['expire_date']?.toString() ?? '',
//         'visit': response['visit'] is int
//             ? response['visit']
//             : int.tryParse(response['visit']?.toString() ?? '0') ?? 0,
//         'change_logo_color': response['change_logo_color'] == true,
//         'save_contact': response['save_contact'] == true,
//         'view_phone_number': response['view_phone_number'] == true,
//         'page_type': response['page_type']?.toString() ?? '',
//         'fonts': response['fonts']?.toString() ?? 'vazir',
//         'created_at': response['created_at']?.toString() ?? '',
//         'apikey_panel': response['apikey_panel']?.toString() ?? '',
//       };
//     } catch (e) {
//       print('❌ Error finding user: $e');
//       return null;
//     }
//   }

//   static Future<Map<String, dynamic>?> getMyProfile() async {
//     try {
//       final currentUserId = _client.auth.currentUser?.id;
//       if (currentUserId == null) return null;

//       final response = await _client
//           .from('profiles')
//           .select()
//           .eq('user_id', currentUserId)
//           .maybeSingle();

//       return response;
//     } catch (e) {
//       print('❌ Error getting my profile: $e');
//       return null;
//     }
//   }

//   // ============================================================
//   // 🧑‍💼 مدیریت کاربران (فقط ادمین) — RLS به ادمین اجازه می‌دهد
//   // ============================================================

//   /// لیست تمام پروفایل‌ها را برمی‌گرداند (فقط ادمین می‌تواند بخواند).
//   static Future<List<Map<String, dynamic>>> listUsers() async {
//     try {
//       final response = await _client
//           .from('profiles')
//           .select(
//             'id, user_id, fullname, brand_name, path_url, phone, domain_url, '
//             'expire_date, page_type, created_at, logo_url',
//           )
//           .order('created_at', ascending: false);

//       if (response is! List) return [];
//       return response.cast<Map<String, dynamic>>();
//     } catch (e) {
//       print('❌ listUsers error: $e');
//       return [];
//     }
//   }

//   /// page_type یک کاربر را به‌روزرسانی می‌کند (فقط ادمین).
//   static Future<bool> updateUserPageTypes(
//     String documentId,
//     List<String> pageTypes,
//   ) async {
//     try {
//       await _client
//           .from('profiles')
//           .update({'page_type': pageTypes.join(',')})
//           .eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ updateUserPageTypes error: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 👤 به‌روزرسانی کاربر
//   // ============================================================
//   static Future<bool> updateUser({
//     required String documentId,
//     required String fullname,
//     required String brandName,
//     required String phone,
//     required String pathUrl,
//     String? bio,
//     String? logoUrl,
//     String? domainUrl,
//     String? font,
//     List<String>? pageType,
//     bool? changeLogoColor,
//     bool? saveContact,
//     bool? viewPhoneNumber,
//     String? expireDate,
//   }) async {
//     try {
//       final data = <String, dynamic>{
//         'fullname': fullname,
//         'brand_name': brandName,
//         'phone': phone,
//         'path_url': pathUrl,
//       };

//       if (bio != null) data['bio'] = bio;
//       if (logoUrl != null) data['logo_url'] = logoUrl;
//       if (domainUrl != null) data['domain_url'] = domainUrl;
//       if (font != null) data['fonts'] = font;
//       if (pageType != null) data['page_type'] = pageType.join(',');
//       if (changeLogoColor != null) data['change_logo_color'] = changeLogoColor;
//       if (saveContact != null) data['save_contact'] = saveContact;
//       if (viewPhoneNumber != null) data['view_phone_number'] = viewPhoneNumber;
//       if (expireDate != null) data['expire_date'] = expireDate;

//       await _client.from('profiles').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating user: $e');
//       return false;
//     }
//   }

//   static Future<bool> updateUserLogo({
//     required String documentId,
//     required String logoUrl,
//   }) async {
//     try {
//       await _client
//           .from('profiles')
//           .update({'logo_url': logoUrl})
//           .eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating user logo: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 🔗 لینک‌های پروفایل
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getProfileLinks(
//     String profileId,
//   ) async {
//     try {
//       final response = await _client
//           .from('profile_links')
//           .select()
//           .eq('profiles_id', profileId)
//           .order('created_at', ascending: true);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting profile links: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createProfileLink({
//     required String profileId,
//     required String iconUrl,
//     required String nameFa,
//     required String linkUrl,
//     required String type,
//   }) async {
//     try {
//       return await _client
//           .from('profile_links')
//           .insert({
//             'profiles_id': profileId,
//             'icon_url': iconUrl,
//             'name_fa': nameFa,
//             'link_url': linkUrl,
//             'type': type,
//             'visit': 0,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating profile link: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateProfileLink({
//     required String documentId,
//     required String nameFa,
//     required String linkUrl,
//     String? iconUrl,
//   }) async {
//     try {
//       final data = <String, dynamic>{'name_fa': nameFa, 'link_url': linkUrl};
//       if (iconUrl != null) data['icon_url'] = iconUrl;

//       await _client.from('profile_links').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating profile link: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteProfileLink(String documentId) async {
//     try {
//       await _client.from('profile_links').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting profile link: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 💳 کارت‌های بانکی
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getBankCards(
//     String profileId,
//   ) async {
//     try {
//       final response = await _client
//           .from('bank_cards')
//           .select()
//           .eq('profiles_id', profileId)
//           .order('created_at', ascending: true);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting bank cards: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createBankCard({
//     required String profileId,
//     required String cardNumber,
//     required String shabaNumber,
//     required String iconUrl,
//     required String nameFa,
//     required String fullname,
//   }) async {
//     try {
//       return await _client
//           .from('bank_cards')
//           .insert({
//             'profiles_id': profileId,
//             'card_number': cardNumber,
//             'shaba_number': shabaNumber,
//             'icon_url': iconUrl,
//             'name_fa': nameFa,
//             'fullname': fullname,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating bank card: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateBankCard({
//     required String documentId,
//     required String cardNumber,
//     required String shabaNumber,
//     required String fullname,
//   }) async {
//     try {
//       await _client
//           .from('bank_cards')
//           .update({
//             'card_number': cardNumber,
//             'shaba_number': shabaNumber,
//             'fullname': fullname,
//           })
//           .eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating bank card: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteBankCard(String documentId) async {
//     try {
//       await _client.from('bank_cards').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting bank card: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 📚 کاتالوگ لینک‌ها
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getCategoriesByType(
//     String type,
//   ) async {
//     try {
//       final response = await _client
//           .from('categories_link')
//           .select()
//           .eq('type', type);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting categories: $e');
//       return [];
//     }
//   }

//   // ============================================================
//   // 📂 دسته‌بندی‌های پروفایل
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getProfileCategories({
//     required String profileId,
//     String? type,
//   }) async {
//     try {
//       var query = _client
//           .from('profile_categories')
//           .select()
//           .eq('profiles_id', profileId);

//       if (type != null) {
//         query = query.eq('type', type);
//       }

//       final response = await query;
//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting profile categories: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createProfileCategory({
//     required String profileId,
//     required String nameFa,
//     required String type,
//     bool isActive = true,
//   }) async {
//     try {
//       return await _client
//           .from('profile_categories')
//           .insert({
//             'profiles_id': profileId,
//             'name_fa': nameFa,
//             'type': type,
//             'is_active': isActive,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating profile category: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateProfileCategory({
//     required String documentId,
//     required String nameFa,
//     bool? isActive,
//   }) async {
//     try {
//       final data = <String, dynamic>{'name_fa': nameFa};
//       if (isActive != null) data['is_active'] = isActive;

//       await _client
//           .from('profile_categories')
//           .update(data)
//           .eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating profile category: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteProfileCategory(String documentId) async {
//     try {
//       await _client.from('profile_categories').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting profile category: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 📦 آیتم‌های دسته‌بندی
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getCategoryItems({
//     required String profileCategoryId,
//   }) async {
//     try {
//       final response = await _client
//           .from('category_items')
//           .select()
//           .eq('profile_categories_id', profileCategoryId)
//           .order('created_at', ascending: true);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting category items: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createCategoryItem({
//     required String profileCategoryId,
//     required String title,
//     String? description,
//     String? imageUrl,
//     String? price,
//     String? clickUrl,
//     bool isActive = true,
//   }) async {
//     try {
//       return await _client
//           .from('category_items')
//           .insert({
//             'profile_categories_id': profileCategoryId,
//             'title': title,
//             'description': description ?? '',
//             'image_url': imageUrl ?? '',
//             'price': price ?? '',
//             'click_url': clickUrl ?? '',
//             'is_active': isActive,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating category item: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateCategoryItem({
//     required String documentId,
//     required String title,
//     String? description,
//     String? imageUrl,
//     String? price,
//     String? clickUrl,
//     bool? isActive,
//   }) async {
//     try {
//       final data = <String, dynamic>{'title': title};
//       if (description != null) data['description'] = description;
//       if (imageUrl != null) data['image_url'] = imageUrl;
//       if (price != null) data['price'] = price;
//       if (clickUrl != null) data['click_url'] = clickUrl;
//       if (isActive != null) data['is_active'] = isActive;

//       await _client.from('category_items').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating category item: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteCategoryItem(String documentId) async {
//     try {
//       await _client.from('category_items').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting category item: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 🕐 ساعات کاری
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getWorkingHours(
//     String profileId,
//   ) async {
//     try {
//       final response = await _client
//           .from('working_hours')
//           .select()
//           .eq('profiles_id', profileId)
//           .order('day_of_week', ascending: true);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting working hours: $e');
//       return [];
//     }
//   }

//   static Future<Map<String, dynamic>?> createWorkingHour({
//     required String profileId,
//     required String dayOfWeek,
//     required String startTime,
//     required String endTime,
//     bool isActive = true,
//     String lunchBreak = '',
//     int breakDuration = 0,
//     int slotDuration = 0,
//     int slotGap = 0,
//     int breakAfterSlots = 0,
//   }) async {
//     try {
//       final dayInt = int.tryParse(dayOfWeek) ?? 1;

//       return await _client
//           .from('working_hours')
//           .insert({
//             'profiles_id': profileId,
//             'day_of_week': dayInt,
//             'start_time': startTime,
//             'end_time': endTime,
//             'is_active': isActive ? 1 : 0,
//             'lunch_break': lunchBreak,
//             'break_duration': breakDuration,
//             'slot_duration': slotDuration,
//             'slot_gap': slotGap,
//             'break_after_slots': breakAfterSlots,
//           })
//           .select()
//           .single();
//     } catch (e) {
//       print('❌ Error creating working hour: $e');
//       return null;
//     }
//   }

//   static Future<bool> updateWorkingHour({
//     required String documentId,
//     required String startTime,
//     required String endTime,
//     bool? isActive,
//     String? lunchBreak,
//     int? breakDuration,
//     int? slotDuration,
//     int? slotGap,
//     int? breakAfterSlots,
//   }) async {
//     try {
//       final data = <String, dynamic>{
//         'start_time': startTime,
//         'end_time': endTime,
//       };

//       if (isActive != null) data['is_active'] = isActive ? 1 : 0;
//       if (lunchBreak != null) data['lunch_break'] = lunchBreak;
//       if (breakDuration != null) data['break_duration'] = breakDuration;
//       if (slotDuration != null) data['slot_duration'] = slotDuration;
//       if (slotGap != null) data['slot_gap'] = slotGap;
//       if (breakAfterSlots != null) data['break_after_slots'] = breakAfterSlots;

//       await _client.from('working_hours').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating working hour: $e');
//       return false;
//     }
//   }

//   static Future<bool> deleteWorkingHour(String documentId) async {
//     try {
//       await _client.from('working_hours').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting working hour: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 📅 نوبت‌ها
//   // ============================================================
//   static Future<List<Map<String, dynamic>>> getAppointments({
//     required String profileId,
//     int offset = 0,
//     int limit = 20,
//   }) async {
//     try {
//       final response = await _client
//           .from('appointments')
//           .select()
//           .eq('profiles_id', profileId)
//           .order('created_at', ascending: false)
//           .range(offset, offset + limit - 1);

//       return List<Map<String, dynamic>>.from(response);
//     } catch (e) {
//       print('❌ Error getting appointments: $e');
//       return [];
//     }
//   }

//   static Future<int> getAppointmentsCount(String profileId) async {
//     try {
//       final response = await _client
//           .from('appointments')
//           .select('id')
//           .eq('profiles_id', profileId);

//       return (response as List).length;
//     } catch (e) {
//       print('❌ Error getting appointments count: $e');
//       return 0;
//     }
//   }

//   static Future<bool> deleteAppointment(String documentId) async {
//     try {
//       await _client.from('appointments').delete().eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error deleting appointment: $e');
//       return false;
//     }
//   }

//   static Future<bool> updateAppointmentTime({
//     required String documentId,
//     required String startTime,
//     required String endTime,
//   }) async {
//     try {
//       await _client
//           .from('appointments')
//           .update({
//             'appointment_time_start': startTime,
//             'appointment_time_end': endTime,
//           })
//           .eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating appointment time: $e');
//       return false;
//     }
//   }

//   static Future<bool> updateAppointment({
//     required String documentId,
//     String? userFullname,
//     String? userPhone,
//     String? appointmentDateOnly,
//     String? appointmentTimeStart,
//     String? appointmentTimeEnd,
//     int? serviceDuration,
//     String? status,
//   }) async {
//     try {
//       final data = <String, dynamic>{};
//       if (userFullname != null) data['user_fullname'] = userFullname;
//       if (userPhone != null) data['user_phone'] = userPhone;
//       if (appointmentDateOnly != null)
//         data['appointment_date_only'] = appointmentDateOnly;
//       if (appointmentTimeStart != null)
//         data['appointment_time_start'] = appointmentTimeStart;
//       if (appointmentTimeEnd != null)
//         data['appointment_time_end'] = appointmentTimeEnd;
//       if (serviceDuration != null) data['service_duration'] = serviceDuration;
//       if (status != null) data['status'] = status;

//       await _client.from('appointments').update(data).eq('id', documentId);
//       return true;
//     } catch (e) {
//       print('❌ Error updating appointment: $e');
//       return false;
//     }
//   }

//   // ============================================================
//   // 🗑️ بخش api_bucket حذف شد
//   // ------------------------------------------------------------
//   // جدول `api_bucket` از این پروژه پاک شده است. مقادیر فضای ابری
//   // (accessKey / secretKey / bucket / region / endpoint / publicUrl)
//   // حالا از پاسخِ `fetchProfileBucket` در داشبورد گرفته شده و در
//   // `SharedPrefManager` ذخیره می‌شوند. هر بخشی که به آپلود عکس نیاز
//   // دارد این مقادیر را از `SharedPrefManager` می‌خواند.
//   // ============================================================

//   // ============================================================
//   // 🖼️ آپلود فایل در Supabase Storage (ریشه باکت images)
//   // ============================================================
//   static const String _storageBucket = 'images';

//   static Future<Map<String, dynamic>?> uploadProfileImage({
//     required Uint8List bytes,
//     required String fileName,
//     required String mimeType,
//   }) async {
//     try {
//       // نام یکتا بدون پوشه
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
//       final path = '$timestamp-$safeName'; // ← فقط نام فایل، بدون folder

//       print(
//         '🚀 [UPLOAD] bucket=$_storageBucket  path=$path  size=${bytes.length}',
//       );

//       await _client.storage
//           .from(_storageBucket)
//           .uploadBinary(
//             path,
//             bytes,
//             fileOptions: FileOptions(contentType: mimeType, upsert: false),
//           );

//       final publicUrl = _client.storage.from(_storageBucket).getPublicUrl(path);

//       print('✅ [UPLOAD] success: $publicUrl');

//       return {'fileId': path, 'fileUrl': publicUrl, 'path': path};
//     } on StorageException catch (e) {
//       print(
//         '❌ [UPLOAD] StorageException: ${e.message} | status=${e.statusCode}',
//       );
//       return null;
//     } catch (e) {
//       print('❌ [UPLOAD] error: $e');
//       return null;
//     }
//   }

//   static Future<bool> deleteProfileImage(String fileIdOrUrl) async {
//     try {
//       final path = extractFileIdFromUrl(fileIdOrUrl) ?? fileIdOrUrl;
//       await _client.storage.from(_storageBucket).remove([path]);
//       print('✅ File deleted: $path');
//       return true;
//     } catch (e) {
//       print('❌ Error deleting file: $e');
//       return false;
//     }
//   }

//   /// استخراج path از URL عمومی Supabase Storage
//   /// مثال:
//   /// https://xxx.supabase.co/storage/v1/object/public/images/profile_images/123-a.png
//   /// → profile_images/123-a.png
//   static String? extractFileIdFromUrl(String imageUrl) {
//     try {
//       final uri = Uri.parse(imageUrl);

//       // مسیرهای استاندارد Supabase Storage
//       const publicPrefix = '/storage/v1/object/public/';
//       const signPrefix = '/storage/v1/object/sign/';

//       if (uri.path.contains(publicPrefix)) {
//         final after = uri.path.split(publicPrefix).last;
//         // after = "images/profile_images/123-a.png"
//         final parts = after.split('/');
//         if (parts.length > 1) {
//           // حذف نام باکت و برگرداندن بقیه مسیر
//           return parts.sublist(1).join('/');
//         }
//       }

//       if (uri.path.contains(signPrefix)) {
//         final after = uri.path.split(signPrefix).last;
//         final parts = after.split('/');
//         if (parts.length > 1) {
//           return parts.sublist(1).join('/');
//         }
//       }

//       // اگر path خام داده شده بود
//       return uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
//     } catch (e) {
//       print('❌ extractFileIdFromUrl error: $e');
//       return null;
//     }
//   }

//   /// (اختیاری) گرفتن URL امضا شده برای فایل‌های private
//   static Future<String?> getFileViewUrl({
//     required String bucketId,
//     required String fileId,
//   }) async {
//     try {
//       return await _client.storage
//           .from(bucketId)
//           .createSignedUrl(fileId, 60 * 60); // ۱ ساعت
//     } catch (e) {
//       print('❌ getFileViewUrl error: $e');
//       return null;
//     }
//   }

//   // ============================================================
//   // 💾 ذخیره جلسه کاربر
//   // ============================================================
//   static Future<void> saveUserSession({
//     required String userId,
//     required String email,
//     required String fullName,
//     required String phone,
//     required String pathUrl,
//     required String documentId,
//     String brandName = '',
//     String logoUrl = '',
//     String bio = '',
//     String domainUrl = '',
//     String font = 'vazir',
//     List<String> pageType = const [],
//     int visit = 0,
//     bool changeLogoColor = false,
//     bool saveContact = false,
//     bool viewPhoneNumber = false,
//     String expireDate = '',
//     String createdAt = '',
//   }) async {
//     await SharedPrefManager.saveUserSession(
//       userId: userId,
//       email: email,
//       fullName: fullName,
//       phone: phone,
//       pathUrl: pathUrl,
//       documentId: documentId,
//       brandName: brandName,
//       logoUrl: logoUrl,
//       bio: bio,
//       domainUrl: domainUrl,
//       font: font,
//       pageType: pageType,
//       visit: visit,
//       changeLogoColor: changeLogoColor,
//       saveContact: saveContact,
//       viewPhoneNumber: viewPhoneNumber,
//       expireDate: expireDate,
//       createdAt: createdAt,
//     );
//   }

//   static Future<void> clearAllSession() async {
//     await SharedPrefManager.clearAll();
//   }

//   static List<String> _convertToStringList(dynamic value) {
//     if (value == null) return [];
//     if (value is List<String>) return value;
//     if (value is List<dynamic>) {
//       return value.map((e) => e.toString()).toList();
//     }
//     if (value is String) {
//       return value
//           .split(',')
//           .map((e) => e.trim())
//           .where((e) => e.isNotEmpty)
//           .toList();
//     }
//     return [];
//   }
// }
