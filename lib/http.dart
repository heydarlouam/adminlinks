
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';



const String kBaseUrl = 'https://api.fikaro.ir/tmlinks/v1';

class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);
  final int statusCode;
  final String code;
  final String message;
  @override
  String toString() => 'ApiException($statusCode $code): $message';
}

class Page<T> {
  Page(this.data, this.limit, this.nextCursor);
  final List<T> data;
  final int limit;
  final String? nextCursor;
  bool get hasMore => nextCursor != null;
}

DateTime? parseDate(Object? v) {
  if (v is! String || v.isEmpty) return null;
  return DateTime.tryParse(v);
}

String? formatDate(DateTime? v) => v?.toUtc().toIso8601String();

class Transport {
  Transport({http.Client? inner}) : _http = inner ?? http.Client();

  final http.Client _http;

  Future<String?> get accessToken async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fikaro_access');
  }

  Future<void> saveTokens(Map<String, dynamic> body) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fikaro_access', body['access_token'] as String);
    await prefs.setString('fikaro_refresh', body['refresh_token'] as String);
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fikaro_access');
    await prefs.remove('fikaro_refresh');
  }

  Future<dynamic> public(String method, String path, {Object? body}) async {
    final res = await _send(method, path, body: body, token: null);
    return _decode(res);
  }

  Future<dynamic> authed(String method, String path,
      {Object? body, Map<String, String>? query}) async {
    var res = await _send(method, path, body: body, query: query, token: await accessToken);
    if (res.statusCode == 401 && await _refresh()) {
      res = await _send(method, path, body: body, query: query, token: await accessToken);
    }
    return _decode(res);
  }

  Future<bool> _refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final rt = prefs.getString('fikaro_refresh');
    if (rt == null) return false;
    final res = await _send('POST', '/auth/refresh', body: {'refresh_token': rt}, token: null);
    if (res.statusCode != 200) {
      await clearTokens();
      return false;
    }
    await saveTokens(jsonDecode(res.body) as Map<String, dynamic>);
    return true;
  }

  Future<http.Response> _send(String method, String path,
      {Object? body, Map<String, String>? query, String? token}) {
    final uri = Uri.parse('$kBaseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    final payload = body == null ? null : jsonEncode(body);
    switch (method) {
      case 'POST':
        return _http.post(uri, headers: headers, body: payload);
      case 'PATCH':
        return _http.patch(uri, headers: headers, body: payload);
      case 'DELETE':
        return _http.delete(uri, headers: headers);
      default:
        return _http.get(uri, headers: headers);
    }
  }

  dynamic _decode(http.Response res) {
    if (res.statusCode == 204 || res.body.isEmpty) return null;
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      final m = decoded is Map<String, dynamic> ? decoded : const <String, dynamic>{};
      throw ApiException(
        res.statusCode,
        (m['code'] as String?) ?? 'unknown',
        (m['detail'] as String?) ?? 'خطای ناشناخته از سرور',
      );
    }
    return decoded;
  }
}

// const String kBaseUrl = 'https://api.fikaro.ir/tmlinks/v1';
//
// class ApiException implements Exception {
//   ApiException(this.statusCode, this.code, this.message);
//   final int statusCode;
//   final String code;
//   final String message;
//   @override
//   String toString() => 'ApiException($statusCode $code): $message';
// }
//
// class Page<T> {
//   Page(this.data, this.limit, this.nextCursor);
//   final List<T> data;
//   final int limit;
//   final String? nextCursor;
//   bool get hasMore => nextCursor != null;
// }
//
// DateTime? parseDate(Object? v) {
//   if (v is! String || v.isEmpty) return null;
//   return DateTime.tryParse(v);
// }
//
// String? formatDate(DateTime? v) => v?.toUtc().toIso8601String();
//
// class Transport {
//   Transport({http.Client? inner}) : _http = inner ?? http.Client();
//
//   final http.Client _http;
//
//   Future<String?> get accessToken async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('fikaro_access');
//   }
//
//   Future<void> saveTokens(Map<String, dynamic> body) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('fikaro_access', body['access_token'] as String);
//     await prefs.setString('fikaro_refresh', body['refresh_token'] as String);
//   }
//
//   Future<void> clearTokens() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('fikaro_access');
//     await prefs.remove('fikaro_refresh');
//   }
//
//   Future<dynamic> public(String method, String path, {Object? body}) async {
//     final res = await _send(method, path, body: body, token: null);
//     return _decode(res);
//   }
//
//   Future<dynamic> authed(String method, String path,
//       {Object? body, Map<String, String>? query}) async {
//     var res = await _send(method, path, body: body, query: query, token: await accessToken);
//     if (res.statusCode == 401 && await _refresh()) {
//       res = await _send(method, path, body: body, query: query, token: await accessToken);
//     }
//     return _decode(res);
//   }
//
//   Future<bool> _refresh() async {
//     final prefs = await SharedPreferences.getInstance();
//     final rt = prefs.getString('fikaro_refresh');
//     if (rt == null) return false;
//     final res = await _send('POST', '/auth/refresh', body: {'refresh_token': rt}, token: null);
//     if (res.statusCode != 200) {
//       await clearTokens();
//       return false;
//     }
//     await saveTokens(jsonDecode(res.body) as Map<String, dynamic>);
//     return true;
//   }
//
//   Future<http.Response> _send(String method, String path,
//       {Object? body, Map<String, String>? query, String? token}) {
//     final uri = Uri.parse('$kBaseUrl$path').replace(queryParameters: query);
//     final headers = <String, String>{
//       if (body != null) 'Content-Type': 'application/json',
//       if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
//     };
//     final payload = body == null ? null : jsonEncode(body);
//     switch (method) {
//       case 'POST':
//         return _http.post(uri, headers: headers, body: payload);
//       case 'PATCH':
//         return _http.patch(uri, headers: headers, body: payload);
//       case 'DELETE':
//         return _http.delete(uri, headers: headers);
//       default:
//         return _http.get(uri, headers: headers);
//     }
//   }
//
//   dynamic _decode(http.Response res) {
//     if (res.statusCode == 204 || res.body.isEmpty) return null;
//     final decoded = jsonDecode(res.body);
//     if (res.statusCode >= 400) {
//       final m = decoded is Map<String, dynamic> ? decoded : const <String, dynamic>{};
//       throw ApiException(res.statusCode, (m['code'] as String?) ?? 'unknown', (m['detail'] as String?) ?? 'خطای ناشناخته از سرور');
//     }
//     return decoded;
//   }
// }

/// خطای برگشتی از API. فیکارو خطاها را به شکل problem+json می‌فرستد و
/// [message] همان جملهٔ فارسی است که می‌توانید مستقیم به کاربر نشان دهید.
// class ApiException implements Exception {
//   ApiException(this.statusCode, this.code, this.message);
//   final int statusCode;
//   final String code;
//   final String message;
//   @override
//   String toString() => 'ApiException($statusCode $code): $message';
// }

/// یک صفحه از یک فهرست. صفحه‌بندی cursor-محور است: [nextCursor] را به
/// درخواست بعدی بدهید، و null بودنش یعنی صفحهٔ آخر.
// class Page<T> {
//   Page(this.data, this.limit, this.nextCursor);
//   final List<T> data;
//   final int limit;
//   final String? nextCursor;
//   bool get hasMore => nextCursor != null;
// }
//
// /// تاریخ‌ها ممکن است «۲۰۲۶-۰۱-۰۲» باشند یا RFC3339 کامل — API هر دو را
// /// می‌پذیرد، پس کلاینت هم باید هر دو را بخواند.
// DateTime? parseDate(Object? v) {
//   if (v is! String || v.isEmpty) return null;
//   return DateTime.tryParse(v);
// }
//
// String? formatDate(DateTime? v) => v?.toUtc().toIso8601String();
//
// /// لایهٔ انتقال: توکن را می‌چسباند، در ۴۰۱ یک‌بار تمدید می‌کند، و خطاها را
// /// به [ApiException] تبدیل می‌کند.
// class Transport {
//   Transport({http.Client? inner}) : _http = inner ?? http.Client();
//
//   final http.Client _http;
//   final _store = const FlutterSecureStorage();
//
//   Future<String?> get accessToken => _store.read(key: 'fikaro_access');
//
//   Future<void> saveTokens(Map<String, dynamic> body) async {
//     await _store.write(key: 'fikaro_access', value: body['access_token'] as String);
//     await _store.write(key: 'fikaro_refresh', value: body['refresh_token'] as String);
//   }
//
//   Future<void> clearTokens() async {
//     await _store.delete(key: 'fikaro_access');
//     await _store.delete(key: 'fikaro_refresh');
//   }
//
//   /// یک درخواست بدون احراز هویت — برای ورود و ثبت‌نام.
//   Future<dynamic> public(String method, String path, {Object? body}) async {
//     final res = await _send(method, path, body: body, token: null);
//     return _decode(res);
//   }
//
//   /// درخواست با توکن. اگر سرور بگوید توکن منقضی شده، یک‌بار تمدید و تکرار
//   /// می‌شود؛ ۴۰۱ دوم یعنی نشست واقعاً تمام است.
//   Future<dynamic> authed(String method, String path,
//       {Object? body, Map<String, String>? query}) async {
//     var res = await _send(method, path, body: body, query: query, token: await accessToken);
//     if (res.statusCode == 401 && await _refresh()) {
//       res = await _send(method, path, body: body, query: query, token: await accessToken);
//     }
//     return _decode(res);
//   }
//
//   Future<bool> _refresh() async {
//     final rt = await _store.read(key: 'fikaro_refresh');
//     if (rt == null) return false;
//     final res = await _send('POST', '/auth/refresh',
//         body: {'refresh_token': rt}, token: null);
//     if (res.statusCode != 200) {
//       // با خروج یا تغییر رمز در جای دیگر باطل شده.
//       await clearTokens();
//       return false;
//     }
//     await saveTokens(jsonDecode(res.body) as Map<String, dynamic>);
//     return true;
//   }
//
//   Future<http.Response> _send(String method, String path,
//       {Object? body, Map<String, String>? query, String? token}) {
//     final uri = Uri.parse('$kBaseUrl$path').replace(queryParameters: query);
//     final headers = <String, String>{
//       if (body != null) 'Content-Type': 'application/json',
//       if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
//     };
//     final payload = body == null ? null : jsonEncode(body);
//     switch (method) {
//       case 'POST':
//         return _http.post(uri, headers: headers, body: payload);
//       case 'PATCH':
//         return _http.patch(uri, headers: headers, body: payload);
//       case 'DELETE':
//         return _http.delete(uri, headers: headers);
//       default:
//         return _http.get(uri, headers: headers);
//     }
//   }
//
//   dynamic _decode(http.Response res) {
//     if (res.statusCode == 204 || res.body.isEmpty) return null;
//     final decoded = jsonDecode(res.body);
//     if (res.statusCode >= 400) {
//       final m = decoded is Map<String, dynamic> ? decoded : const <String, dynamic>{};
//       throw ApiException(
//         res.statusCode,
//         (m['code'] as String?) ?? 'unknown',
//         (m['detail'] as String?) ?? 'خطای ناشناخته از سرور',
//       );
//     }
//     return decoded;
//   }
// }
