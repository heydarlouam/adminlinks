import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:typed_data';

import 'package:adminlinks/utils/heic_auto_converter.dart';

/// پل ارتباطی بین Dart و ماژول Image Compressor در جاوااسکریپت.
///
/// تمام فراخوانی‌ها از طریق window.* در `web/image_compressor.js` انجام
/// می‌شود. این کلاس فقط در وب کار می‌کند.
class ImageCompressorBridge {
  /// آیا ماژول جاوااسکریپت بارگذاری شده است؟
  static bool get isReady {
    try {
      final test = js.context.callMethod('testImageCompressor');
      return test != null && test.toString().contains('ready');
    } catch (_) {
      return false;
    }
  }

  /// کم‌کردن حجم عکس با progress callback.
  ///
  /// [onProgress] هر بار با (درصد، متن مرحله) صدا زده می‌شود.
  ///
  /// 🍏 اگر فایل ورودی HEIC/HEIF (عکس آیفون) باشد، قبل از کم‌کردن حجم،
  ///    خودکار به JPG تبدیل می‌شود (چون Canvas مرورگر نمی‌تواند HEIC
  ///    را بخواند).
  static Future<CompressedImageResult> compress({
    required html.File file,
    int maxWidth = 1280,
    int maxHeight = 1280,
    double quality = 0.8,
    String format = 'image/jpeg',
    void Function(int percent, String stage)? onProgress,
  }) async {
    // 🍏 تبدیل خودکار HEIC → JPG قبل از پردازش
    file = await _normalizeHeic(file, onProgress);

    final jsCode = '''
      (function(file, options, onProgress) {
        return window.compressImageFile(file, options, onProgress);
      })
    ''';

    final jsFunction = js.context.callMethod('eval', [jsCode]);

    // progress callback -> Dart
    final progressCallback = (num percent, String stage) {
      onProgress?.call(percent.toInt(), stage);
    };

    final options = js.JsObject.jsify({
      'maxWidth': maxWidth,
      'maxHeight': maxHeight,
      'quality': quality,
      'format': format,
    });

    final jsPromise = jsFunction.callMethod('call', [
      js.context,
      file,
      options,
      progressCallback,
    ]);

    final completer = Completer<CompressedImageResult>();

    jsPromise.callMethod('then', [
      (result) {
        try {
          final r = result as js.JsObject;
          completer.complete(
            CompressedImageResult(
              outputName: r['outputName'] as String,
              originalSizeText: r['originalSizeText'] as String,
              compressedSizeText: r['compressedSizeText'] as String,
              savedPercent: (r['savedPercent'] as num).toDouble(),
              width: (r['width'] as num).toInt(),
              height: (r['height'] as num).toInt(),
              originalWidth: (r['originalWidth'] as num).toInt(),
              originalHeight: (r['originalHeight'] as num).toInt(),
              format: r['format'] as String,
              quality: (r['quality'] as num).toDouble(),
              previewUrl: r['previewUrl'] as String,
              dataUrl: r['dataUrl'] as String,
              blobRef: r['blob'],
            ),
          );
        } catch (e) {
          completer.completeError('Parse error: $e');
        }
      },
      (error) {
        completer.completeError(error.toString());
      },
    ]);

    return completer.future;
  }

  /// دانلود Blob با نام دلخواه
  static void downloadBlob(dynamic blobRef, String filename) {
    final jsCode = '''
      (function(blob, filename) {
        window.downloadBlob(blob, filename);
      })
    ''';
    final fn = js.context.callMethod('eval', [jsCode]);
    fn.callMethod('call', [js.context, blobRef, filename]);
  }

  // ============================================================
  // 🍏 HEIC → JPG
  // ============================================================

  /// اگر فایل ورودی HEIC/HEIF باشد، آن را می‌خواند، به JPG تبدیل می‌کند
  /// و یک [html.File] جدید برمی‌گرداند. در غیر این صورت همان فایل
  /// دست‌نخورده برمی‌گردد.
  static Future<html.File> _normalizeHeic(
    html.File file,
    void Function(int percent, String stage)? onProgress,
  ) async {
    try {
      // خواندن بایت‌های فایل
      final bytes = await _readFileBytes(file);
      if (bytes == null) return file;

      // تشخیص HEIC
      if (!HeicAutoConverter.isHeic(
        fileName: file.name,
        mimeType: file.type,
        bytes: bytes,
      )) {
        return file;
      }

      onProgress?.call(5, 'در حال تبدیل HEIC به JPG...');

      // تبدیل به JPG
      final prepared = await HeicAutoConverter.prepare(
        bytes,
        fileName: file.name,
        mimeType: file.type,
      );

      if (!prepared.wasConverted) return file;

      onProgress?.call(15, 'HEIC به JPG تبدیل شد');

      // ساخت Blob/File جدید از بایت‌های JPG
      final blob = html.Blob([prepared.bytes], 'image/jpeg');
      return html.File([blob], prepared.fileName, {'type': 'image/jpeg'});
    } catch (e) {
      print('⚠️ HEIC normalization failed: $e');
      rethrow;
    }
  }

  /// خواندن بایت‌های یک [html.File] به‌صورت غیرهمزمان.
  static Future<Uint8List?> _readFileBytes(html.File file) async {
    final reader = html.FileReader();
    final completer = Completer<Uint8List?>();

    reader.onLoadEnd.listen((_) {
      try {
        final result = reader.result;
        if (result is Uint8List) {
          completer.complete(result);
        } else if (result is String) {
          completer.complete(Uint8List.fromList(result.codeUnits));
        } else {
          completer.complete(null);
        }
      } catch (e) {
        completer.complete(null);
      }
    });

    reader.onError.listen((_) => completer.complete(null));

    reader.readAsArrayBuffer(file);

    return completer.future;
  }

  // ============================================================
  // 📦 حالت دسته‌ای (Batch) — خروجی ZIP
  // ============================================================

  /// کم‌کردن حجم چند عکس به‌صورت یکی‌یکی و بسته‌بندی همه در یک ZIP.
  ///
  /// هر فایل تنظیمات خودش را دارد (فرمت/کیفیت/ابعاد) که از [entries]
  /// خوانده می‌شود. [onFileChanged] هر بار که وضعیت یک فایل تغییر می‌کند
  /// (پیشرفت، تکمیل یا خطا) با شمارهٔ فایل صدا زده می‌شود.
  /// [onProgress] با (درصد کلی، متن مرحله) صدا زده می‌شود.
  static Future<BatchCompressResult> compressBatch({
    required List<BatchFileEntry> entries,
    void Function(int percent, String stage)? onProgress,
    void Function(int index)? onFileChanged,
  }) async {
    if (entries.isEmpty) {
      throw ArgumentError('لیست فایل‌ها خالی است');
    }

    final results = <CompressedImageResult>[];
    final failedFiles = <String>[];
    final total = entries.length;

    for (var i = 0; i < total; i++) {
      final entry = entries[i];
      final index = i + 1;

      entry
        ..percent = 0
        ..error = null;
      onFileChanged?.call(i);

      onProgress?.call(
        ((i / total) * 100).round(),
        'در حال پردازش فایل $index از $total',
      );

      try {
        final result = await compress(
          file: entry.file,
          maxWidth: entry.maxWidth,
          maxHeight: entry.maxHeight,
          quality: entry.quality,
          format: entry.format,
          onProgress: (percent, stage) {
            entry.percent = percent;
            // درصد داخلی فایل فعلی را به درصد کلی تبدیل می‌کنیم
            final overall = (((i + (percent / 100)) / total) * 100).round();
            onProgress?.call(
              overall.clamp(0, 100),
              'فایل $index از $total — $stage',
            );
            onFileChanged?.call(i);
          },
        );
        entry
          ..percent = 100
          ..result = result;
        results.add(result);
      } catch (e) {
        print('⚠️ Failed to compress ${entry.file.name}: $e');
        entry.error = e.toString();
        failedFiles.add(entry.file.name);
      }

      onFileChanged?.call(i);
    }

    if (results.isEmpty) {
      throw Exception('هیچ فایلی با موفقیت فشرده نشد');
    }

    // ساخت ZIP از همهٔ نتایج
    onProgress?.call(95, 'در حال ساخت فایل ZIP...');

    final zipBlob = _buildZip(results);

    onProgress?.call(100, 'تکمیل شد');

    return BatchCompressResult(
      results: results,
      zipBlobRef: zipBlob,
      zipFileName: _persianTimestampZipName(),
      failedFiles: failedFiles,
    );
  }

  /// ساخت ZIP از نتایج فشرده‌سازی با استفاده از `window.buildZip`.
  static dynamic _buildZip(List<CompressedImageResult> results) {
    final jsCode = '''
      (function(files) {
        var out = [];
        for (var i = 0; i < files.length; i++) {
          out.push({ name: files[i].name, data: files[i].data });
        }
        return window.buildZip(out);
      })
    ''';
    final fn = js.context.callMethod('eval', [jsCode]);

    final jsFiles = results.map((r) {
      return js.JsObject.jsify({'name': r.outputName, 'data': r.dataUrl});
    }).toList();

    return fn.callMethod('call', [js.context, jsFiles]);
  }

  /// ساخت نام فایل ZIP با تایم‌استمپ فارسی: `۲۰۲۵-۰۵-۱۲-۲۱:۲۳:۱۲.zip`
  static String _persianTimestampZipName() {
    final now = DateTime.now();
    final gregorian =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
    return '${_toPersianDigits(gregorian)}.zip';
  }

  /// تبدیل ارقام انگلیسی به فارسی.
  static String _toPersianDigits(String input) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var output = input;
    for (var i = 0; i < english.length; i++) {
      output = output.replaceAll(english[i], persian[i]);
    }
    return output;
  }
}

/// نتیجه‌ی فشرده‌سازی عکس.
class CompressedImageResult {
  final String outputName;
  final String originalSizeText;
  final String compressedSizeText;
  final double savedPercent;
  final int width;
  final int height;
  final int originalWidth;
  final int originalHeight;
  final String format;
  final double quality;

  /// آدرس موقت پیش‌نمایش خروجی (blob:) — فقط در همان جلسه‌ی مرورگر معتبر است.
  final String previewUrl;

  /// داده‌ی خروجی به‌صورت data URL.
  final String dataUrl;

  /// مرجع Blob جاوااسکریپتی برای دانلود.
  final dynamic blobRef;

  CompressedImageResult({
    required this.outputName,
    required this.originalSizeText,
    required this.compressedSizeText,
    required this.savedPercent,
    required this.width,
    required this.height,
    required this.originalWidth,
    required this.originalHeight,
    required this.format,
    required this.quality,
    required this.previewUrl,
    required this.dataUrl,
    required this.blobRef,
  });

  /// دانلود فایل خروجی با نام پیش‌فرض
  void download() {
    ImageCompressorBridge.downloadBlob(blobRef, outputName);
  }
}

/// نتیجه‌ی فشرده‌سازی دسته‌ای چند عکس.
class BatchCompressResult {
  /// نتایج تک‌تک فایل‌های فشرده‌شده.
  final List<CompressedImageResult> results;

  /// مرجع Blob جاوااسکریپتی فایل ZIP نهایی.
  final dynamic zipBlobRef;

  /// نام فایل ZIP (تایم‌استمپ فارسی).
  final String zipFileName;

  /// نام فایل‌هایی که با خطا مواجه شدند.
  final List<String> failedFiles;

  BatchCompressResult({
    required this.results,
    required this.zipBlobRef,
    required this.zipFileName,
    required this.failedFiles,
  });

  /// تعداد کل فایل‌های پردازش‌شده.
  int get totalCount => results.length + failedFiles.length;

  /// تعداد فایل‌های موفق.
  int get successCount => results.length;

  /// آیا همهٔ فایل‌ها موفق بوده‌اند؟
  bool get allSucceeded => failedFiles.isEmpty;

  /// حجم کل فایل‌های فشرده‌شده (تقریبی — از روی dataUrl).
  int get totalCompressedBytes =>
      results.fold<int>(0, (sum, r) => sum + (r.dataUrl.length));

  /// دانلود فایل ZIP نهایی.
  void downloadZip() {
    ImageCompressorBridge.downloadBlob(zipBlobRef, zipFileName);
  }
}

/// یک فایل در حالت دسته‌ای به‌همراه تنظیمات اختصاصیِ همان فایل.
///
/// هر فایل می‌تواند فرمت/کیفیت/ابعادِ خودش را داشته باشد. وضعیتِ
/// پردازش (درصد، نتیجه، خطا) هم روی همین شیء ذخیره می‌شود تا UI
/// بتواند زیر هر فایل، خروجیِ همان فایل را نشان دهد.
class BatchFileEntry {
  BatchFileEntry({
    required this.file,
    required this.previewUrl,
    this.format = 'image/jpeg',
    this.quality = 0.8,
    this.maxWidth = 1280,
    this.maxHeight = 1280,
  });

  /// فایل اصلی انتخاب‌شده توسط کاربر.
  final html.File file;

  /// پیش‌نمایشِ فایل اصلی (data URL).
  final String previewUrl;

  /// فرمت خروجیِ این فایل.
  String format;

  /// کیفیت خروجیِ این فایل (0.1..1.0).
  double quality;

  /// حداکثر عرض خروجیِ این فایل.
  int maxWidth;

  /// حداکثر ارتفاع خروجیِ این فایل.
  int maxHeight;

  /// درصد پیشرفت پردازشِ این فایل (0..100).
  int percent = 0;

  /// نتیجهٔ فشرده‌سازی این فایل (پس از تکمیل).
  CompressedImageResult? result;

  /// پیام خطای این فایل (در صورت شکست).
  String? error;

  /// نام فایل.
  String get name => file.name;

  /// آیا این فایل با موفقیت تمام شده است؟
  bool get isDone => result != null;

  /// آیا این فایل خطا داده است؟
  bool get hasError => error != null;

  /// آیا این فایل اکنون در حال پردازش است؟
  bool get isProcessing => !isDone && !hasError && percent > 0;

  /// حجم اصلی فایل به بایت.
  int get originalSize => file.size;
}
