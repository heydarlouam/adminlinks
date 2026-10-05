// ============================================================
// 🍏 سیستم تبدیل خودکار HEIC/HEIF (عکس‌های آیفون) به JPG
// ============================================================
// این کلاس کاملاً مستقل است و هیچ وابستگی‌ای به UI ندارد.
// هر کلاسی که عکسی را از کاربر می‌گیرد (آپلودرها، کم‌کنندهٔ حجم و ...)
// می‌تواند قبل از پردازشِ عکس، این متد را صدا بزند تا اگر عکس از نوع
// HEIC/HEIF بود، خودکار به JPG تبدیل شود.
//
// کاربرد:
//
// ```dart
// final prepared = await HeicAutoConverter.prepare(bytes, fileName: file.name);
// // prepared.bytes      → بایت‌های آماده‌شده (JPG اگر HEIC بود)
// // prepared.fileName   → نام جدید (xxx.jpg)
// // prepared.mimeType   → image/jpeg
// ```

import 'dart:typed_data';

import 'package:heic_to_png_jpg/heic_to_png_jpg.dart';

/// نتیجهٔ آماده‌سازیِ عکس توسط [HeicAutoConverter].
class PreparedImage {
  const PreparedImage({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
    required this.wasConverted,
  });

  /// بایت‌های نهایی عکس (اگر HEIC بوده به JPG تبدیل شده است).
  final Uint8List bytes;

  /// نام نهایی فایل (اگر HEIC بوده پسوند آن .jpg شده است).
  final String fileName;

  /// MIME type نهایی (اگر HEIC بوده `image/jpeg` است).
  final String mimeType;

  /// آیا تبدیل HEIC → JPG انجام شد؟
  final bool wasConverted;

  /// اندازهٔ نهایی فایل به بایت.
  int get size => bytes.length;
}

/// 🍏 تبدیل خودکار عکس‌های HEIC/HEIF آیفون به JPG.
///
/// مرتب‌سازیِ تشخیص: پسوند فایل → MIME type → magic bytes.
class HeicAutoConverter {
  HeicAutoConverter._();

  /// تشخیص اینکه آیا فایلِ داده‌شده HEIC/HEIF است یا خیر.
  static bool isHeic({
    required String fileName,
    String mimeType = '',
    Uint8List? bytes,
  }) {
    // ۱. بررسی پسوند فایل
    final extension = fileName.split('.').last.toLowerCase();
    if (extension == 'heic' || extension == 'heif') {
      return true;
    }

    // ۲. بررسی MIME type
    final mime = mimeType.toLowerCase();
    if (mime == 'image/heic' || mime == 'image/heif') {
      return true;
    }

    // ۳. بررسی magic bytes با HeicConverter.isHeic (بهترین روش)
    if (bytes != null && bytes.isNotEmpty) {
      try {
        if (HeicConverter.isHeic(bytes)) {
          return true;
        }
      } catch (e) {
        // اگر خطایی رخ داد، نادیده بگیر
        print('⚠️ HeicConverter.isHeic check failed: $e');
      }
    }

    return false;
  }

  /// تبدیل بایت‌های HEIC به JPG.
  ///
  /// [quality] کیفیت خروجی JPG است (۰ تا ۱۰۰).
  static Future<Uint8List> convertToJpg(
    Uint8List heicBytes, {
    int quality = 100,
  }) async {
    try {
      final jpgBytes = await HeicConverter.convertToJPG(
        heicData: heicBytes,
        quality: quality,
      );
      return jpgBytes;
    } catch (e) {
      print('❌ HEIC conversion failed: $e');
      throw HeicConversionException('تبدیل HEIC به JPG ناموفق بود: $e');
    }
  }

  /// 🎯 متد اصلی: عکس را بررسی می‌کند و در صورت نیاز به JPG تبدیل می‌کند.
  ///
  /// اگر عکس HEIC/HEIF نباشد، همان ورودی دست‌نخورده برمی‌گردد.
  /// اگر HEIC باشد، به JPG تبدیل شده و نام/MIME آن به‌روز می‌شود.
  static Future<PreparedImage> prepare(
    Uint8List bytes, {
    String fileName = 'image',
    String mimeType = '',
    int quality = 100,
  }) async {
    // تشخیص HEIC
    if (!isHeic(fileName: fileName, mimeType: mimeType, bytes: bytes)) {
      return PreparedImage(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
        wasConverted: false,
      );
    }

    print('🔄 HeicAutoConverter: converting HEIC → JPG...');

    try {
      final jpgBytes = await convertToJpg(bytes, quality: quality);

      // تغییر نام فایل: xxx.heic / xxx.heif → xxx.jpg
      String newFileName = fileName;
      newFileName = newFileName.replaceAll(
        RegExp(r'\.heic$', caseSensitive: false),
        '.jpg',
      );
      newFileName = newFileName.replaceAll(
        RegExp(r'\.heif$', caseSensitive: false),
        '.jpg',
      );

      // اگر پسوندی نداشت، .jpg اضافه کن
      if (!newFileName.toLowerCase().endsWith('.jpg') &&
          !newFileName.toLowerCase().endsWith('.jpeg')) {
        newFileName = '$newFileName.jpg';
      }

      print(
        '✅ HeicAutoConverter: converted '
        '${bytes.length}B → ${jpgBytes.length}B',
      );

      return PreparedImage(
        bytes: jpgBytes,
        fileName: newFileName,
        mimeType: 'image/jpeg',
        wasConverted: true,
      );
    } catch (e) {
      // در صورت شکست، خطا را به بیرون پاس می‌دهیم تا کلاس مصرف‌کننده
      // تصمیم بگیرد (مثلاً اسنackbar نشان دهد).
      rethrow;
    }
  }
}

/// خطای تبدیل HEIC به JPG.
class HeicConversionException implements Exception {
  const HeicConversionException(this.message);

  final String message;

  @override
  String toString() => message;
}
