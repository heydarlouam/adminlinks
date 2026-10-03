import 'dart:convert';
import 'dart:typed_data';

import 'package:adminlinks/core/models/arvan_config_model.dart';
import 'package:adminlinks/core/network/exceptions.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

/// ☁️ دیتاسورسِ آنلاینِ آپلود فایل به فضای ابری Arvan.
///
/// این دیتاسورس از تنظیمات ذخیره‌شده در حافظهٔ محلی (ArvanConfig) استفاده
/// می‌کند و فایل‌ها را مستقیماً به API آروان می‌فرستد. این لایه از
/// `NetworkClient` استفاده نمی‌کند چون مقصد آن Supabase نیست.
abstract class ArvanRemoteDataSource {
  /// آپلود فایل به باکت Arvan و بازگرداندن URL عمومی.
  Future<String> uploadFile({
    required ArvanConfigModel config,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });
}

/// ☁️ پیاده‌سازیِ دیتاسورسِ آنلاینِ آپلود فایل به فضای ابری Arvan.
@LazySingleton(as: ArvanRemoteDataSource)
class ArvanRemoteDataSourceImpl implements ArvanRemoteDataSource {
  ArvanRemoteDataSourceImpl();

  @override
  Future<String> uploadFile({
    required ArvanConfigModel config,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    if (!config.isValid) {
      throw const BadRequestException(
        message: 'تنظیمات فضای ابری آروان نامعتبر است',
      );
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final objectName = '$timestamp-$safeName';

    final uri = Uri.parse('${config.endpoint}/$objectName');
    final request = http.MultipartRequest('PUT', uri)
      ..headers.addAll({
        'Authorization': config.accessKey,
        'Content-Type': mimeType,
      })
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: objectName),
      );

    final response = await request.send();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = await response.stream.bytesToString();
      throw ServerException(
        message: 'خطا در آپلود فایل (کد ${response.statusCode})',
        code: response.statusCode.toString(),
        details: body,
      );
    }

    final publicUrl = '${config.publicBaseUrl}/$objectName';
    return publicUrl;
  }

  /// تبدیل لیست بایت به رشته برای لاگ‌گیری.
  String _bytesToString(Uint8List bytes) {
    return utf8.decode(bytes, allowMalformed: true);
  }
}
