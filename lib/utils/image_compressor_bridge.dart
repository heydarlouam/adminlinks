import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;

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
  static Future<CompressedImageResult> compress({
    required html.File file,
    int maxWidth = 1280,
    int maxHeight = 1280,
    double quality = 0.8,
    String format = 'image/jpeg',
    void Function(int percent, String stage)? onProgress,
  }) async {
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
