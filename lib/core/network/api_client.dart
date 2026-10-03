import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:storage_client/storage_client.dart' show FileOptions;
import 'package:supabase_flutter/supabase_flutter.dart'
    show
        SupabaseClient,
        Supabase,
        AuthResponse,
        FunctionException,
        PostgrestException,
        StorageException;

import 'api_config.dart';
import 'exceptions.dart';

/// 🔐 خطای احراز هویتِ داخلیِ این لایه (پیام فارسی).
class AppAuthException extends AuthException {
  const AppAuthException(String message) : super(message: message);
}

/// 🌐 لایهٔ ارتباط با شبکه — پوششِ یکپارچه روی Supabase Client.
///
/// این کلاس تنها جایی است که از `Supabase.instance.client` استفاده
/// می‌کند. تمام دیتاسورس‌های آنلاین از طریق همین کلاس با دیتابیس،
/// Storage و Edge Function‌ها حرف می‌زنند تا:
///
/// 1. خطاها به‌صورت یکپارچه به `AppException` تبدیل شوند.
/// 2. تغییر کلاینت (مثلاً به یک کلاینت تست) فقط در یک جا ممکن باشد.
/// 3. کدهای تکراری try/catch حذف شوند.
@lazySingleton
class NetworkClient {
  NetworkClient();

  SupabaseClient get _client => Supabase.instance.client;

  // ============================================================
  // 🔐 احراز هویت
  // ============================================================

  /// لاگین با ایمیل و رمز عبور.
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw AppAuthException(e.message);
    } catch (e) {
      throw const NetworkException(message: 'خطا در ارتباط با سرور');
    }
  }

  /// خروج از حساب.
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw const NetworkException(message: 'خطا در خروج از حساب');
    }
  }

  /// شناسهٔ کاربرِ فعلی (در صورت ورود).
  String? get currentUserId => _client.auth.currentUser?.id;

  // ============================================================
  // 🗄️ پایگاه‌داده (Postgres via Supabase)
  // ============================================================

  /// خواندن ردیف‌های یک جدول.
  ///
  /// [columns] ستون‌های مورد نیاز، [filter] فیلترهای `eq`،
  /// [orderColumn] و [ascending] برای مرتب‌سازی، و [range] برای
  /// صفحه‌بندی (pagination).
  Future<List<Map<String, dynamic>>> query({
    required String table,
    String columns = '*',
    Map<String, dynamic> filter = const {},
    String? orderColumn,
    bool ascending = true,
    (int, int)? range,
  }) async {
    try {
      var query = _client.from(table).select(columns);

      filter.forEach((column, value) {
        query = query.eq(column, value);
      });

      final response = await (orderColumn == null
          ? (range == null ? query : query.range(range.$1, range.$2))
          : (range == null
                ? query.order(orderColumn, ascending: ascending)
                : query
                      .order(orderColumn, ascending: ascending)
                      .range(range.$1, range.$2)));

      return List<Map<String, dynamic>>.from(response as List);
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkException(message: 'خطا در خواندن اطلاعات');
    }
  }

  /// درج یک ردیف و بازگرداندن ردیفِ ایجاد شده.
  Future<Map<String, dynamic>> insert({
    required String table,
    required Map<String, dynamic> values,
  }) async {
    try {
      return await _client.from(table).insert(values).select().single();
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkException(message: 'خطا در ثبت اطلاعات');
    }
  }

  /// به‌روزرسانی ردیف‌هایی که با [filter] مطابقت دارند.
  Future<void> update({
    required String table,
    required Map<String, dynamic> values,
    required Map<String, dynamic> filter,
  }) async {
    try {
      var query = _client.from(table).update(values);
      filter.forEach((column, value) {
        query = query.eq(column, value);
      });
      await query;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkException(message: 'خطا در به‌روزرسانی اطلاعات');
    }
  }

  /// حذف ردیف‌هایی که با [filter] مطابقت دارند.
  Future<void> delete({
    required String table,
    required Map<String, dynamic> filter,
  }) async {
    try {
      var query = _client.from(table).delete();
      filter.forEach((column, value) {
        query = query.eq(column, value);
      });
      await query;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkException(message: 'خطا در حذف اطلاعات');
    }
  }

  /// شمارش ردیف‌های یک جدول.
  Future<int> count({
    required String table,
    String columns = 'id',
    Map<String, dynamic> filter = const {},
  }) async {
    try {
      var query = _client.from(table).select(columns);
      filter.forEach((column, value) {
        query = query.eq(column, value);
      });
      final response = await query;
      return (response as List).length;
    } on PostgrestException catch (e) {
      throw _mapPostgrestException(e);
    } catch (e) {
      throw const NetworkException(message: 'خطا در شمارش اطلاعات');
    }
  }

  // ============================================================
  // ☁️ Supabase Storage
  // ============================================================

  /// آپلود فایل باینری در باکت پیش‌فرض و بازگرداندن URL عمومی.
  Future<({String path, String publicUrl})> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final path = '$timestamp-$safeName';

      await _client.storage
          .from(ApiConfig.storageBucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: mimeType, upsert: false),
          );

      final publicUrl = _client.storage
          .from(ApiConfig.storageBucket)
          .getPublicUrl(path);

      return (path: path, publicUrl: publicUrl);
    } on StorageException catch (e) {
      throw ServerException(
        message: e.message,
        code: e.statusCode?.toString(),
        details: e,
      );
    } catch (e) {
      throw const NetworkException(message: 'خطا در آپلود فایل');
    }
  }

  /// حذف یک یا چند فایل از باکت پیش‌فرض.
  Future<void> deleteFiles({required List<String> paths}) async {
    try {
      await _client.storage.from(ApiConfig.storageBucket).remove(paths);
    } on StorageException catch (e) {
      throw ServerException(
        message: e.message,
        code: e.statusCode?.toString(),
        details: e,
      );
    } catch (e) {
      throw const NetworkException(message: 'خطا در حذف فایل');
    }
  }

  /// ساخت URL امضا شده برای فایل‌های private.
  Future<String> createSignedUrl({
    required String bucketId,
    required String fileId,
    int expiresInSeconds = 60 * 60,
  }) async {
    try {
      return await _client.storage
          .from(bucketId)
          .createSignedUrl(fileId, expiresInSeconds);
    } on StorageException catch (e) {
      throw ServerException(message: e.message, code: e.statusCode?.toString());
    } catch (e) {
      throw const NetworkException(message: 'خطا در ساخت لینک فایل');
    }
  }

  // ============================================================
  // ⚡ Edge Functions
  // ============================================================

  /// فراخوانی یک Edge Function.
  Future<Map<String, dynamic>> invokeFunction({
    required String functionName,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _client.functions.invoke(functionName, body: body);
      return _parseBody(response.data);
    } on FunctionException catch (e) {
      // 🚨 کدهای غیر 2xx از سمت Supabase به‌صورت FunctionException می‌آیند
      final parsed = _parseBodyOrNull(e.details);
      throw ServerException(
        message: (parsed?['error']?.toString().isNotEmpty ?? false)
            ? parsed!['error'].toString()
            : 'خطا در سرور (کد ${e.status})',
        code: e.status.toString(),
        details: e.details,
      );
    } catch (e) {
      throw const NetworkException(message: 'خطا در ارتباط با سرور');
    }
  }

  /// 📨 درخواست POST به یک Edge Function خارجی (پروژهٔ دیگر).
  ///
  /// برای `get-profile-bucket` استفاده می‌شود که در یک پروژهٔ Supabase
  /// دیگر قرار دارد و کلاینتِ ما مستقیماً به آن دسترسی ندارد.
  Future<Map<String, dynamic>> postToExternalFunction({
    required String url,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: <String, String>{'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ServerException(
          message: 'خطا در سرور (کد ${response.statusCode})',
          code: response.statusCode.toString(),
          details: response.body,
        );
      }

      return _parseBody(jsonDecode(response.body));
    } on ServerException {
      rethrow;
    } on FormatException catch (e) {
      throw BadResponseException(message: 'پاسخ سرور نامعتبر است', details: e);
    } catch (e) {
      throw const NetworkException(message: 'خطا در ارتباط با سرور');
    }
  }

  // ============================================================
  // 🛠 ابزارهای داخلی
  // ============================================================

  /// تبدیل بدنهٔ پاسخ به `Map<String, dynamic>` (در صورت نامعتبری پرتاب می‌کند).
  Map<String, dynamic> _parseBody(dynamic data) {
    final parsed = _parseBodyOrNull(data);
    if (parsed == null) {
      throw const BadResponseException(message: 'پاسخ سرور نامعتبر است');
    }
    return parsed;
  }

  /// تبدیل بدنهٔ پاسخ به `Map<String, dynamic>` (در صورت نامعتبری null).
  Map<String, dynamic>? _parseBodyOrNull(dynamic data) {
    if (data is Map<String, dynamic>) return data;

    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {}
    }

    return null;
  }

  /// نگاشت خطاهای Postgrest به `AppException`.
  AppException _mapPostgrestException(PostgrestException e) {
    // 401 / 403 → احراز هویت یا دسترسی
    if (e.code == '401' || e.code == '403') {
      return ForbiddenException(
        message: 'دسترسی غیرمجاز',
        code: e.code,
        details: e,
      );
    }

    // 404 → پیدا نشد
    if (e.code == '404' || e.code == 'PGRST116') {
      return NotFoundException(
        message: 'اطلاعات مورد نظر پیدا نشد',
        code: e.code,
        details: e,
      );
    }

    return ServerException(message: e.message, code: e.code, details: e);
  }
}
