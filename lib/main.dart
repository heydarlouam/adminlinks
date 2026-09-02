import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;
import 'dart:js' as js;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:heic_to_png_jpg/heic_to_png_jpg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:appwrite/appwrite.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ImagePickerWithUpload extends StatefulWidget {
  final String? initialImageUrl;
  final Function(String) onImageUploaded;
  final Function()? onImageDeleted;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final IconData? placeHolderIcon;
  final String? uploadFolder;

  const ImagePickerWithUpload({
    super.key,
    this.initialImageUrl,
    required this.onImageUploaded,
    this.onImageDeleted,
    this.width,
    this.height,
    this.fit,
    this.placeHolderIcon,
    this.uploadFolder = 'uploads',
  });

  @override
  State<ImagePickerWithUpload> createState() => _ImagePickerWithUploadState();
}

class _ImagePickerWithUploadState extends State<ImagePickerWithUpload> {
  String? _currentImageUrl;
  bool _isUploading = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    print('🔄 ImagePickerWithUpload: initState called');
    print('   📍 initialImageUrl: ${widget.initialImageUrl}');
    _currentImageUrl = widget.initialImageUrl;
  }

  // ============================================================
  // دریافت اطلاعات از SharedPreferences
  // ============================================================
  Future<Map<String, String>> _getArvanConfig() async {
    print('📂 _getArvanConfig: Starting...');
    try {
      final config = {
        'accessKey': SharedPrefManager.arvanAccessKey,
        'secretKey': SharedPrefManager.arvanSecretKey,
        'bucket': SharedPrefManager.arvanBucket,
        'region': SharedPrefManager.arvanRegion,
        'endpoint': SharedPrefManager.arvanEndpoint,
        'serverUrl': 'https://arvan-upload.tmapp.ir',
        'publicBaseUrl': SharedPrefManager.arvanPublicBaseUrl,
        'profileId': SharedPrefManager.arvanProfileId,
      };

      print('📂 Config loaded:');
      print(
        '   🔑 accessKey: ${config['accessKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
      );
      print(
        '   🔐 secretKey: ${config['secretKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
      );
      print('   📦 bucket: ${config['bucket']}');

      return config;
    } catch (e) {
      print('❌ _getArvanConfig: Error - $e');
      rethrow;
    }
  }

  // ============================================================
  // تشخیص فایل HEIC
  // ============================================================
  bool _isHeicFile(String fileName, String mimeType, Uint8List bytes) {
    // ۱. بررسی پسوند فایل
    final extension = fileName.split('.').last.toLowerCase();
    if (extension == 'heic' || extension == 'heif') {
      print('🔍 Detected HEIC by file extension: .$extension');
      return true;
    }

    // ۲. بررسی MIME type
    if (mimeType.toLowerCase() == 'image/heic' ||
        mimeType.toLowerCase() == 'image/heif') {
      print('🔍 Detected HEIC by MIME type: $mimeType');
      return true;
    }

    // ۳. بررسی magic bytes با HeicConverter.isHeic (بهترین روش)
    try {
      if (HeicConverter.isHeic(bytes)) {
        print('🔍 Detected HEIC by magic bytes (HeicConverter)');
        return true;
      }
    } catch (e) {
      // اگر خطایی رخ داد، نادیده بگیر
      print('⚠️ HeicConverter.isHeic check failed: $e');
    }

    return false;
  }

  // ============================================================
  // تبدیل HEIC به JPG با heic_to_png_jpg
  // ============================================================
  Future<Uint8List> _convertHeicToJpg(Uint8List heicBytes) async {
    print('🔄 _convertHeicToJpg: Starting HEIC to JPG conversion...');

    try {
      // تبدیل HEIC به JPG با کیفیت ۹۰
      final jpgBytes = await HeicConverter.convertToJPG(
        heicData: heicBytes,
        quality: 100,
      );

      print('✅ HEIC converted successfully!');
      print('   📊 Original size: ${heicBytes.length} bytes');
      print('   📊 New size: ${jpgBytes.length} bytes');

      return jpgBytes;
    } catch (e) {
      print('❌ HEIC conversion failed: $e');
      throw Exception('تبدیل HEIC به JPG ناموفق بود: $e');
    }
  }

  // ============================================================
  // انتخاب و آپلود عکس - با dart:html + تبدیل HEIC
  // ============================================================
  Future<void> _pickAndUploadImage() async {
    print('🖱️ _pickAndUploadImage: User clicked on image picker');
    print('   📍 Current image URL: $_currentImageUrl');

    try {
      // ============================================================
      // ۱. انتخاب فایل با dart:html
      // 🆕 FIX: اضافه کردن input به DOM برای رفع مشکل iOS Safari
      //    (بدون این کار، انتخاب عکس از گالری در سافاری موبایل کار نمی‌کرد)
      // ============================================================
      print('📁 STEP 1: Opening HTML File Input...');

      final input = html.FileUploadInputElement()..accept = 'image/*';
      input.style.display = 'none';
      html.document.body!.append(input);
      input.click();

      html.File? file;
      try {
        await input.onChange.first;
        final selectedFiles = input.files;

        if (selectedFiles == null || selectedFiles.isEmpty) {
          print('❌ User cancelled file selection');
          return;
        }
        file = selectedFiles.first;
      } finally {
        input.remove();
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      Uint8List bytes = Uint8List.fromList(reader.result as List<int>);
      String fileName = file.name;
      String mimeType = file.type.isNotEmpty
          ? file.type
          : _getMimeType(fileName);

      print('✅ File selected:');
      print('   📄 File name: $fileName');
      print('   📊 Size: ${bytes.length} bytes');
      print('   🏷️ Mime type: $mimeType');

      // ============================================================
      // 🆕 تبدیل HEIC به JPG اگر نیاز باشد
      // ============================================================
      if (_isHeicFile(fileName, mimeType, bytes)) {
        print('🔄 STEP 1.5: Converting HEIC to JPG using heic_to_png_jpg...');

        try {
          // تبدیل HEIC به JPG
          bytes = await _convertHeicToJpg(bytes);

          // تغییر نام فایل و MIME type
          fileName = fileName.replaceAll(
            RegExp(r'\.heic$', caseSensitive: false),
            '.jpg',
          );
          fileName = fileName.replaceAll(
            RegExp(r'\.heif$', caseSensitive: false),
            '.jpg',
          );
          mimeType = 'image/jpeg';

          print('✅ File converted successfully!');
          print('   📄 New file name: $fileName');
          print('   🏷️ New mime type: $mimeType');
        } catch (e) {
          print('❌ HEIC conversion failed: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '❌ ${e.toString().replaceFirst('Exception: ', '')}',
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 4),
              ),
            );
          }
          return;
        }
      } else {
        print('✅ File is not HEIC, skipping conversion');
      }

      if (bytes.isEmpty) {
        print('❌ ERROR: File bytes is empty!');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در خواندن فایل'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) {
        setState(() {
          _isUploading = true;
        });
        print('🔄 setState: _isUploading = true');
      }

      // ============================================================
      // ۲. دریافت تنظیمات Arvan
      // ============================================================
      print('📂 STEP 2: Getting Arvan config...');
      final config = await _getArvanConfig();

      // ============================================================
      // ۳. بررسی تنظیمات Arvan
      // ============================================================
      print('🔍 STEP 3: Validating Arvan config...');
      if (config['accessKey']!.isEmpty || config['secretKey']!.isEmpty) {
        print('❌ ERROR: Arvan config is incomplete!');
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '⚠️ لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید',
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }
      print('✅ Arvan config is valid');

      // ============================================================
      // ۴. آپلود به Arvan
      // ============================================================
      print('📤 STEP 4: Uploading to Arvan...');
      final resultUpload = await _uploadToArvan(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
        config: config,
      );

      if (resultUpload != null) {
        print('✅ Upload successful!');
        print('   🌐 Public URL: ${resultUpload['publicUrl']}');

        if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
          print('🗑️ Deleting old image: $_currentImageUrl');
          await _deleteOldImage(_currentImageUrl!, config);
        }

        if (mounted) {
          setState(() {
            _currentImageUrl = resultUpload['publicUrl'];
            _isUploading = false;
          });
          print('🔄 setState: _currentImageUrl updated');
        }

        widget.onImageUploaded(resultUpload['publicUrl']);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ تصویر با موفقیت آپلود شد'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        print('❌ Upload failed - resultUpload is null');
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در آپلود تصویر'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌❌❌ CRITICAL ERROR in _pickAndUploadImage:');
      print('   Error: $e');
      print('   StackTrace: $stackTrace');

      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ خطا: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  // ============================================================
  // آپلود به Arvan Storage
  // ============================================================
  Future<Map<String, dynamic>?> _uploadToArvan({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required Map<String, String> config,
  }) async {
    print('📤 _uploadToArvan: Starting upload process');
    print('   📄 File: $fileName');
    print('   📊 Size: ${bytes.length} bytes');

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final finalFileName = '$timestamp-$safeFileName';

      print('📤 Getting upload URL...');
      final response = await dio.post(
        '${config['serverUrl']}/api/get-upload-url',
        data: {
          'fileName': finalFileName,
          'mimeType': mimeType,
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'publicBaseUrl': config['publicBaseUrl'],
        },
      );

      if (response.statusCode != 200 || response.data['ok'] != true) {
        print('❌ Error getting upload URL: ${response.data}');
        return null;
      }

      final uploadUrl = response.data['data']['uploadUrl'];
      final publicUrl = response.data['data']['publicUrl'];

      print('📤 Uploading file to Arvan...');
      final uploadDio = Dio(
        BaseOptions(
          headers: {'Content-Type': mimeType, 'x-amz-acl': 'public-read'},
          responseType: ResponseType.plain,
          connectTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
          validateStatus: (status) => status! < 500,
        ),
      );

      final uploadResponse = await uploadDio.put(uploadUrl, data: bytes);

      if (uploadResponse.statusCode == 200) {
        print('✅ Upload successful!');
        return {'publicUrl': publicUrl, 'key': response.data['data']['key']};
      }
      print('❌ Upload failed with status: ${uploadResponse.statusCode}');
      return null;
    } catch (e) {
      print('❌ Upload error: $e');
      return null;
    }
  }

  // ============================================================
  // حذف عکس قدیمی
  // ============================================================
  Future<void> _deleteOldImage(
    String imageUrl,
    Map<String, String> config,
  ) async {
    print('🗑️ _deleteOldImage: $imageUrl');
    try {
      final uri = Uri.parse(imageUrl);
      final path = uri.path;
      final key = path.startsWith('/') ? path.substring(1) : path;

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      await dio.delete(
        '${config['serverUrl']}/api/delete-file',
        data: {
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'objectKey': key,
        },
      );

      print('✅ Old image deleted: $key');
    } catch (e) {
      print('❌ Error deleting old image: $e');
    }
  }

  // ============================================================
  // حذف عکس فعلی
  // ============================================================
  Future<void> _deleteCurrentImage() async {
    if (_currentImageUrl == null || _currentImageUrl!.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تصویر'),
        content: const Text('آیا از حذف این تصویر مطمئن هستید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (mounted) {
      setState(() {
        _isDeleting = true;
      });
    }

    try {
      final config = await _getArvanConfig();
      await _deleteOldImage(_currentImageUrl!, config);

      if (mounted) {
        setState(() {
          _currentImageUrl = null;
          _isDeleting = false;
        });
      }

      widget.onImageUploaded('');
      if (widget.onImageDeleted != null) {
        widget.onImageDeleted!();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تصویر با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطا در حذف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ============================================================
  // تشخیص Mime Type
  // ============================================================
  String _getMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'svg':
        return 'image/svg+xml';
      case 'heic':
      case 'heif':
        return 'image/heic';
      default:
        return 'application/octet-stream';
    }
  }

  // ============================================================
  // Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final hasImage = _currentImageUrl != null && _currentImageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: _pickAndUploadImage,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.width ?? 120,
            height: widget.height ?? 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasImage ? Colors.green : Colors.grey.shade300,
                width: hasImage ? 3 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _currentImageUrl!,
                      width: widget.width,
                      height: widget.height,
                      fit: widget.fit ?? BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    ),
                  )
                : _buildPlaceholder(),
          ),
          if (_isUploading || _isDeleting)
            Container(
              width: widget.width ?? 120,
              height: widget.height ?? 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.black.withOpacity(0.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    _isUploading ? 'در حال آپلود...' : 'در حال حذف...',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          if (hasImage && !_isUploading && !_isDeleting)
            Positioned(
              top: 4,
              right: 4,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.red.shade100,
                child: IconButton(
                  icon: Icon(
                    Typicons.cancel_circled,
                    size: 16,
                    color: Colors.red.shade700,
                  ),
                  onPressed: _deleteCurrentImage,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          if (!_isUploading && !_isDeleting)
            Positioned(
              bottom: 4,
              right: 4,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.blue.shade600,
                child: Icon(Typicons.camera, size: 18, color: Colors.white),
              ),
            ),
          if (!hasImage && !_isUploading && !_isDeleting)
            Positioned(
              bottom: 8,
              child: Text(
                'برای انتخاب کلیک کنید',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // Placeholder
  // ============================================================
  Widget _buildPlaceholder() {
    return Container(
      width: widget.width ?? 120,
      height: widget.height ?? 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
      ),
      child: Icon(
        widget.placeHolderIcon ?? Typicons.picture,
        size: 50,
        color: Colors.grey.shade400,
      ),
    );
  }
}

// class ImagePickerWithUpload extends StatefulWidget {
//   final String? initialImageUrl;
//   final Function(String) onImageUploaded;
//   final Function()? onImageDeleted;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final IconData? placeHolderIcon;
//   final String? uploadFolder;
//
//   const ImagePickerWithUpload({
//     super.key,
//     this.initialImageUrl,
//     required this.onImageUploaded,
//     this.onImageDeleted,
//     this.width,
//     this.height,
//     this.fit,
//     this.placeHolderIcon,
//     this.uploadFolder = 'uploads',
//   });
//
//   @override
//   State<ImagePickerWithUpload> createState() => _ImagePickerWithUploadState();
// }
//
// class _ImagePickerWithUploadState extends State<ImagePickerWithUpload> {
//   String? _currentImageUrl;
//   bool _isUploading = false;
//   bool _isDeleting = false;
//
//   @override
//   void initState() {
//     super.initState();
//     print('🔄 ImagePickerWithUpload: initState called');
//     print('   📍 initialImageUrl: ${widget.initialImageUrl}');
//     _currentImageUrl = widget.initialImageUrl;
//   }
//
//   // ============================================================
//   // دریافت اطلاعات از SharedPreferences
//   // ============================================================
//   Future<Map<String, String>> _getArvanConfig() async {
//     print('📂 _getArvanConfig: Starting...');
//     try {
//       final config = {
//         'accessKey': SharedPrefManager.arvanAccessKey,
//         'secretKey': SharedPrefManager.arvanSecretKey,
//         'bucket': SharedPrefManager.arvanBucket,
//         'region': SharedPrefManager.arvanRegion,
//         'endpoint': SharedPrefManager.arvanEndpoint,
//         'serverUrl': 'https://arvan-upload.tmapp.ir',
//         'publicBaseUrl': SharedPrefManager.arvanPublicBaseUrl,
//         'profileId': SharedPrefManager.arvanProfileId,
//       };
//
//       print('📂 Config loaded:');
//       print(
//         '   🔑 accessKey: ${config['accessKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
//       );
//       print(
//         '   🔐 secretKey: ${config['secretKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
//       );
//       print('   📦 bucket: ${config['bucket']}');
//
//       return config;
//     } catch (e) {
//       print('❌ _getArvanConfig: Error - $e');
//       rethrow;
//     }
//   }
//
//   // ============================================================
//   // تشخیص فایل HEIC
//   // ============================================================
//   bool _isHeicFile(String fileName, String mimeType, Uint8List bytes) {
//     // ۱. بررسی پسوند فایل
//     final extension = fileName.split('.').last.toLowerCase();
//     if (extension == 'heic' || extension == 'heif') {
//       print('🔍 Detected HEIC by file extension: .$extension');
//       return true;
//     }
//
//     // ۲. بررسی MIME type
//     if (mimeType.toLowerCase() == 'image/heic' ||
//         mimeType.toLowerCase() == 'image/heif') {
//       print('🔍 Detected HEIC by MIME type: $mimeType');
//       return true;
//     }
//
//     // ۳. بررسی magic bytes با HeicConverter.isHeic (بهترین روش)
//     try {
//       if (HeicConverter.isHeic(bytes)) {
//         print('🔍 Detected HEIC by magic bytes (HeicConverter)');
//         return true;
//       }
//     } catch (e) {
//       // اگر خطایی رخ داد، نادیده بگیر
//       print('⚠️ HeicConverter.isHeic check failed: $e');
//     }
//
//     return false;
//   }
//
//   // ============================================================
//   // تبدیل HEIC به JPG با heic_to_png_jpg
//   // ============================================================
//   Future<Uint8List> _convertHeicToJpg(Uint8List heicBytes) async {
//     print('🔄 _convertHeicToJpg: Starting HEIC to JPG conversion...');
//
//     try {
//       // تبدیل HEIC به JPG با کیفیت ۹۰
//       final jpgBytes = await HeicConverter.convertToJPG(
//         heicData: heicBytes,
//         quality: 90,
//       );
//
//       print('✅ HEIC converted successfully!');
//       print('   📊 Original size: ${heicBytes.length} bytes');
//       print('   📊 New size: ${jpgBytes.length} bytes');
//
//       return jpgBytes;
//     } catch (e) {
//       print('❌ HEIC conversion failed: $e');
//       throw Exception('تبدیل HEIC به JPG ناموفق بود: $e');
//     }
//   }
//
//   // ============================================================
//   // انتخاب و آپلود عکس - با dart:html + تبدیل HEIC
//   // ============================================================
//   Future<void> _pickAndUploadImage() async {
//     print('🖱️ _pickAndUploadImage: User clicked on image picker');
//     print('   📍 Current image URL: $_currentImageUrl');
//
//     try {
//       // ============================================================
//       // ۱. انتخاب فایل با dart:html
//       // ============================================================
//       print('📁 STEP 1: Opening HTML File Input...');
//
//       final input = html.FileUploadInputElement()..accept = 'image/*';
//       input.click();
//
//       await input.onChange.first;
//       final files = input.files;
//
//       if (files == null || files.isEmpty) {
//         print('❌ User cancelled file selection');
//         return;
//       }
//
//       final file = files.first;
//       final reader = html.FileReader();
//       reader.readAsArrayBuffer(file);
//       await reader.onLoad.first;
//
//       Uint8List bytes = Uint8List.fromList(reader.result as List<int>);
//       String fileName = file.name;
//       String mimeType = file.type.isNotEmpty
//           ? file.type
//           : _getMimeType(fileName);
//
//       print('✅ File selected:');
//       print('   📄 File name: $fileName');
//       print('   📊 Size: ${bytes.length} bytes');
//       print('   🏷️ Mime type: $mimeType');
//
//       // ============================================================
//       // 🆕 تبدیل HEIC به JPG اگر نیاز باشد
//       // ============================================================
//       if (_isHeicFile(fileName, mimeType, bytes)) {
//         print('🔄 STEP 1.5: Converting HEIC to JPG using heic_to_png_jpg...');
//
//         try {
//           // تبدیل HEIC به JPG
//           bytes = await _convertHeicToJpg(bytes);
//
//           // تغییر نام فایل و MIME type
//           fileName = fileName.replaceAll(RegExp(r'\.heic$', caseSensitive: false), '.jpg');
//           fileName = fileName.replaceAll(RegExp(r'\.heif$', caseSensitive: false), '.jpg');
//           mimeType = 'image/jpeg';
//
//           print('✅ File converted successfully!');
//           print('   📄 New file name: $fileName');
//           print('   🏷️ New mime type: $mimeType');
//
//         } catch (e) {
//           print('❌ HEIC conversion failed: $e');
//           if (mounted) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text('❌ ${e.toString().replaceFirst('Exception: ', '')}'),
//                 backgroundColor: Colors.red,
//                 duration: const Duration(seconds: 4),
//               ),
//             );
//           }
//           return;
//         }
//       } else {
//         print('✅ File is not HEIC, skipping conversion');
//       }
//
//       if (bytes.isEmpty) {
//         print('❌ ERROR: File bytes is empty!');
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('❌ خطا در خواندن فایل'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//         return;
//       }
//
//       if (mounted) {
//         setState(() {
//           _isUploading = true;
//         });
//         print('🔄 setState: _isUploading = true');
//       }
//
//       // ============================================================
//       // ۲. دریافت تنظیمات Arvan
//       // ============================================================
//       print('📂 STEP 2: Getting Arvan config...');
//       final config = await _getArvanConfig();
//
//       // ============================================================
//       // ۳. بررسی تنظیمات Arvan
//       // ============================================================
//       print('🔍 STEP 3: Validating Arvan config...');
//       if (config['accessKey']!.isEmpty || config['secretKey']!.isEmpty) {
//         print('❌ ERROR: Arvan config is incomplete!');
//         if (mounted) {
//           setState(() {
//             _isUploading = false;
//           });
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text(
//                 '⚠️ لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید',
//               ),
//               backgroundColor: Colors.orange,
//               duration: Duration(seconds: 4),
//             ),
//           );
//         }
//         return;
//       }
//       print('✅ Arvan config is valid');
//
//       // ============================================================
//       // ۴. آپلود به Arvan
//       // ============================================================
//       print('📤 STEP 4: Uploading to Arvan...');
//       final resultUpload = await _uploadToArvan(
//         bytes: bytes,
//         fileName: fileName,
//         mimeType: mimeType,
//         config: config,
//       );
//
//       if (resultUpload != null) {
//         print('✅ Upload successful!');
//         print('   🌐 Public URL: ${resultUpload['publicUrl']}');
//
//         if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
//           print('🗑️ Deleting old image: $_currentImageUrl');
//           await _deleteOldImage(_currentImageUrl!, config);
//         }
//
//         if (mounted) {
//           setState(() {
//             _currentImageUrl = resultUpload['publicUrl'];
//             _isUploading = false;
//           });
//           print('🔄 setState: _currentImageUrl updated');
//         }
//
//         widget.onImageUploaded(resultUpload['publicUrl']);
//
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('✅ تصویر با موفقیت آپلود شد'),
//               backgroundColor: Colors.green,
//             ),
//           );
//         }
//       } else {
//         print('❌ Upload failed - resultUpload is null');
//         if (mounted) {
//           setState(() {
//             _isUploading = false;
//           });
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('❌ خطا در آپلود تصویر'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     } catch (e, stackTrace) {
//       print('❌❌❌ CRITICAL ERROR in _pickAndUploadImage:');
//       print('   Error: $e');
//       print('   StackTrace: $stackTrace');
//
//       if (mounted) {
//         setState(() {
//           _isUploading = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               '❌ خطا: ${e.toString().replaceFirst('Exception: ', '')}',
//             ),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 5),
//           ),
//         );
//       }
//     }
//   }
//
//   // ============================================================
//   // آپلود به Arvan Storage
//   // ============================================================
//   Future<Map<String, dynamic>?> _uploadToArvan({
//     required Uint8List bytes,
//     required String fileName,
//     required String mimeType,
//     required Map<String, String> config,
//   }) async {
//     print('📤 _uploadToArvan: Starting upload process');
//     print('   📄 File: $fileName');
//     print('   📊 Size: ${bytes.length} bytes');
//
//     try {
//       final dio = Dio(
//         BaseOptions(
//           connectTimeout: const Duration(seconds: 60),
//           receiveTimeout: const Duration(seconds: 60),
//         ),
//       );
//
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
//       final finalFileName = '$timestamp-$safeFileName';
//
//       print('📤 Getting upload URL...');
//       final response = await dio.post(
//         '${config['serverUrl']}/api/get-upload-url',
//         data: {
//           'fileName': finalFileName,
//           'mimeType': mimeType,
//           'accessKey': config['accessKey'],
//           'secretKey': config['secretKey'],
//           'bucket': config['bucket'],
//           'region': config['region'],
//           'endpoint': config['endpoint'],
//           'publicBaseUrl': config['publicBaseUrl'],
//         },
//       );
//
//       if (response.statusCode != 200 || response.data['ok'] != true) {
//         print('❌ Error getting upload URL: ${response.data}');
//         return null;
//       }
//
//       final uploadUrl = response.data['data']['uploadUrl'];
//       final publicUrl = response.data['data']['publicUrl'];
//
//       print('📤 Uploading file to Arvan...');
//       final uploadDio = Dio(
//         BaseOptions(
//           headers: {'Content-Type': mimeType, 'x-amz-acl': 'public-read'},
//           responseType: ResponseType.plain,
//           connectTimeout: const Duration(minutes: 5),
//           receiveTimeout: const Duration(minutes: 5),
//           validateStatus: (status) => status! < 500,
//         ),
//       );
//
//       final uploadResponse = await uploadDio.put(uploadUrl, data: bytes);
//
//       if (uploadResponse.statusCode == 200) {
//         print('✅ Upload successful!');
//         return {'publicUrl': publicUrl, 'key': response.data['data']['key']};
//       }
//       print('❌ Upload failed with status: ${uploadResponse.statusCode}');
//       return null;
//     } catch (e) {
//       print('❌ Upload error: $e');
//       return null;
//     }
//   }
//
//   // ============================================================
//   // حذف عکس قدیمی
//   // ============================================================
//   Future<void> _deleteOldImage(
//       String imageUrl,
//       Map<String, String> config,
//       ) async {
//     print('🗑️ _deleteOldImage: $imageUrl');
//     try {
//       final uri = Uri.parse(imageUrl);
//       final path = uri.path;
//       final key = path.startsWith('/') ? path.substring(1) : path;
//
//       final dio = Dio(
//         BaseOptions(
//           connectTimeout: const Duration(seconds: 30),
//           receiveTimeout: const Duration(seconds: 30),
//         ),
//       );
//
//       await dio.delete(
//         '${config['serverUrl']}/api/delete-file',
//         data: {
//           'accessKey': config['accessKey'],
//           'secretKey': config['secretKey'],
//           'bucket': config['bucket'],
//           'region': config['region'],
//           'endpoint': config['endpoint'],
//           'objectKey': key,
//         },
//       );
//
//       print('✅ Old image deleted: $key');
//     } catch (e) {
//       print('❌ Error deleting old image: $e');
//     }
//   }
//
//   // ============================================================
//   // حذف عکس فعلی
//   // ============================================================
//   Future<void> _deleteCurrentImage() async {
//     if (_currentImageUrl == null || _currentImageUrl!.isEmpty) return;
//
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('حذف تصویر'),
//         content: const Text('آیا از حذف این تصویر مطمئن هستید؟'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('لغو'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(foregroundColor: Colors.red),
//             child: const Text('حذف'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     if (mounted) {
//       setState(() {
//         _isDeleting = true;
//       });
//     }
//
//     try {
//       final config = await _getArvanConfig();
//       await _deleteOldImage(_currentImageUrl!, config);
//
//       if (mounted) {
//         setState(() {
//           _currentImageUrl = null;
//           _isDeleting = false;
//         });
//       }
//
//       widget.onImageUploaded('');
//       if (widget.onImageDeleted != null) {
//         widget.onImageDeleted!();
//       }
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ تصویر با موفقیت حذف شد'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isDeleting = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('❌ خطا در حذف: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
//
//   // ============================================================
//   // تشخیص Mime Type
//   // ============================================================
//   String _getMimeType(String fileName) {
//     final extension = fileName.split('.').last.toLowerCase();
//     switch (extension) {
//       case 'jpg':
//       case 'jpeg':
//         return 'image/jpeg';
//       case 'png':
//         return 'image/png';
//       case 'gif':
//         return 'image/gif';
//       case 'webp':
//         return 'image/webp';
//       case 'svg':
//         return 'image/svg+xml';
//       case 'heic':
//       case 'heif':
//         return 'image/heic';
//       default:
//         return 'application/octet-stream';
//     }
//   }
//
//   // ============================================================
//   // Build
//   // ============================================================
//   @override
//   Widget build(BuildContext context) {
//     final hasImage = _currentImageUrl != null && _currentImageUrl!.isNotEmpty;
//
//     return GestureDetector(
//       onTap: _pickAndUploadImage,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Container(
//             width: widget.width ?? 120,
//             height: widget.height ?? 120,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: hasImage ? Colors.green : Colors.grey.shade300,
//                 width: hasImage ? 3 : 1,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   spreadRadius: 2,
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: hasImage
//                 ? ClipRRect(
//               borderRadius: BorderRadius.circular(12),
//               child: Image.network(
//                 _currentImageUrl!,
//                 width: widget.width,
//                 height: widget.height,
//                 fit: widget.fit ?? BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) {
//                   return _buildPlaceholder();
//                 },
//               ),
//             )
//                 : _buildPlaceholder(),
//           ),
//           if (_isUploading || _isDeleting)
//             Container(
//               width: widget.width ?? 120,
//               height: widget.height ?? 120,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(12),
//                 color: Colors.black.withOpacity(0.5),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const CircularProgressIndicator(color: Colors.white),
//                   const SizedBox(height: 8),
//                   Text(
//                     _isUploading ? 'در حال آپلود...' : 'در حال حذف...',
//                     style: const TextStyle(color: Colors.white, fontSize: 12),
//                   ),
//                 ],
//               ),
//             ),
//           if (hasImage && !_isUploading && !_isDeleting)
//             Positioned(
//               top: 4,
//               right: 4,
//               child: CircleAvatar(
//                 radius: 16,
//                 backgroundColor: Colors.red.shade100,
//                 child: IconButton(
//                   icon: Icon(
//                     Typicons.cancel_circled,
//                     size: 16,
//                     color: Colors.red.shade700,
//                   ),
//                   onPressed: _deleteCurrentImage,
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                 ),
//               ),
//             ),
//           if (!_isUploading && !_isDeleting)
//             Positioned(
//               bottom: 4,
//               right: 4,
//               child: CircleAvatar(
//                 radius: 18,
//                 backgroundColor: Colors.blue.shade600,
//                 child: Icon(Typicons.camera, size: 18, color: Colors.white),
//               ),
//             ),
//           if (!hasImage && !_isUploading && !_isDeleting)
//             Positioned(
//               bottom: 8,
//               child: Text(
//                 'برای انتخاب کلیک کنید',
//                 style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // Placeholder
//   // ============================================================
//   Widget _buildPlaceholder() {
//     return Container(
//       width: widget.width ?? 120,
//       height: widget.height ?? 120,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.grey.shade100,
//       ),
//       child: Icon(
//         widget.placeHolderIcon ?? Typicons.picture,
//         size: 50,
//         color: Colors.grey.shade400,
//       ),
//     );
//   }
// }



class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const CustomAppBar({
    super.key,
    required this.title,
    this.backgroundColor,
    this.foregroundColor,
    this.actions,
    this.showBackButton = true,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(color: foregroundColor ?? Colors.white),
      ),
      backgroundColor: backgroundColor ?? Colors.blue.shade700,
      foregroundColor: foregroundColor ?? Colors.white,
      actions: actions,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Typicons.left_open),
              onPressed: onBackPressed ?? () => Navigator.pop(context),
              tooltip: 'بازگشت',
            )
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class SharedPrefManager {
  static SharedPreferences? _prefs;

  // ============================================================
  // مقداردهی اولیه
  // ============================================================
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get instance {
    if (_prefs == null) {
      throw Exception('SharedPrefManager not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ============================================================
  // کلیدها
  // ============================================================
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserFullName = 'user_full_name';
  static const String keyUserBrandName = 'user_brand_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserPathUrl = 'user_path_url';
  static const String keyUserLogoUrl = 'user_logo_url';
  static const String keyUserBio = 'user_bio';
  static const String keyUserDomainUrl = 'user_domain_url';
  static const String keyUserFont = 'user_font';
  static const String keyUserPageType = 'user_page_type';
  static const String keyUserVisit = 'user_visit';
  static const String keyUserChangeLogoColor = 'user_change_logo_color';
  static const String keyUserSaveContact = 'user_save_contact';
  static const String keyUserViewPhoneNumber = 'user_view_phone_number';
  static const String keyUserExpireDate = 'user_expire_date';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyDocumentId = 'document_id';

  // کلیدهای Arvan
  static const String keyArvanAccessKey = 'arvan_access_key';
  static const String keyArvanSecretKey = 'arvan_secret_key';
  static const String keyArvanBucket = 'arvan_bucket';
  static const String keyArvanRegion = 'arvan_region';
  static const String keyArvanEndpoint = 'arvan_endpoint';
  static const String keyArvanPublicBaseUrl = 'arvan_public_base_url';
  static const String keyArvanProfileId = 'arvan_profile_id';
// در بخش کلیدها اضافه کنید:
  static const String keyArvanApiKeyPanel = 'arvan_api_key_panel';

// در بخش Getters Arvan اضافه کنید:
  static String get arvanApiKeyPanel =>
      instance.getString(keyArvanApiKeyPanel) ?? '';

  // ============================================================
  // ذخیره اطلاعات کاربر
  // ============================================================
  static Future<void> saveUserSession({
    required String userId,
    required String email,
    required String fullName,
    required String phone,
    required String pathUrl,
    required String documentId,
    String brandName = '',
    String logoUrl = '',
    String bio = '',
    String domainUrl = '',
    String font = 'vazir',
    List<String> pageType = const [],
    int visit = 0,
    bool changeLogoColor = false,
    bool saveContact = false,
    bool viewPhoneNumber = false,
    String expireDate = '',
  }) async {
    final prefs = instance;
    await prefs.setString(keyUserId, userId);
    await prefs.setString(keyUserEmail, email);
    await prefs.setString(keyUserFullName, fullName);
    await prefs.setString(keyUserBrandName, brandName);
    await prefs.setString(keyUserPhone, phone);
    await prefs.setString(keyUserPathUrl, pathUrl);
    await prefs.setString(keyUserLogoUrl, logoUrl);
    await prefs.setString(keyUserBio, bio);
    await prefs.setString(keyUserDomainUrl, domainUrl);
    await prefs.setString(keyUserFont, font);
    await prefs.setStringList(keyUserPageType, pageType);
    await prefs.setInt(keyUserVisit, visit);
    await prefs.setBool(keyUserChangeLogoColor, changeLogoColor);
    await prefs.setBool(keyUserSaveContact, saveContact);
    await prefs.setBool(keyUserViewPhoneNumber, viewPhoneNumber);
    await prefs.setString(keyUserExpireDate, expireDate);
    await prefs.setString(keyDocumentId, documentId);
    await prefs.setBool(keyIsLoggedIn, true);
  }

  // ============================================================
  // پاک کردن تمام اطلاعات (خروج از حساب)
  // ============================================================
  static Future<void> clearAll() async {
    final prefs = instance;
    await prefs.remove(keyUserId);
    await prefs.remove(keyUserEmail);
    await prefs.remove(keyUserFullName);
    await prefs.remove(keyUserBrandName);
    await prefs.remove(keyUserPhone);
    await prefs.remove(keyUserPathUrl);
    await prefs.remove(keyUserLogoUrl);
    await prefs.remove(keyUserBio);
    await prefs.remove(keyUserDomainUrl);
    await prefs.remove(keyUserFont);
    await prefs.remove(keyUserPageType);
    await prefs.remove(keyUserVisit);
    await prefs.remove(keyUserChangeLogoColor);
    await prefs.remove(keyUserSaveContact);
    await prefs.remove(keyUserViewPhoneNumber);
    await prefs.remove(keyUserExpireDate);
    await prefs.remove(keyDocumentId);
    await prefs.remove(keyIsLoggedIn);
    await prefs.remove(keyArvanAccessKey);
    await prefs.remove(keyArvanSecretKey);
    await prefs.remove(keyArvanBucket);
    await prefs.remove(keyArvanRegion);
    await prefs.remove(keyArvanEndpoint);
    await prefs.remove(keyArvanPublicBaseUrl);
    await prefs.remove(keyArvanProfileId);
  }

  // ============================================================
  // Getters
  // ============================================================
  static String get userId => instance.getString(keyUserId) ?? '';

  static String get userEmail => instance.getString(keyUserEmail) ?? '';

  static String get userFullName => instance.getString(keyUserFullName) ?? '';

  static String get userBrandName => instance.getString(keyUserBrandName) ?? '';

  static String get userPhone => instance.getString(keyUserPhone) ?? '';

  static String get userPathUrl => instance.getString(keyUserPathUrl) ?? '';

  static String get userLogoUrl => instance.getString(keyUserLogoUrl) ?? '';

  static String get userBio => instance.getString(keyUserBio) ?? '';

  static String get userDomainUrl => instance.getString(keyUserDomainUrl) ?? '';

  static String get userFont => instance.getString(keyUserFont) ?? 'vazir';

  static List<String> get userPageType =>
      instance.getStringList(keyUserPageType) ?? [];

  static int get userVisit => instance.getInt(keyUserVisit) ?? 0;

  static bool get userChangeLogoColor =>
      instance.getBool(keyUserChangeLogoColor) ?? false;

  static bool get userSaveContact =>
      instance.getBool(keyUserSaveContact) ?? false;

  static bool get userViewPhoneNumber =>
      instance.getBool(keyUserViewPhoneNumber) ?? false;

  static String get userExpireDate =>
      instance.getString(keyUserExpireDate) ?? '';

  static String get documentId => instance.getString(keyDocumentId) ?? '';

  static bool get isLoggedIn => instance.getBool(keyIsLoggedIn) ?? false;

  // ============================================================
  // Getters Arvan
  // ============================================================
  static String get arvanAccessKey =>
      instance.getString(keyArvanAccessKey) ?? '';

  static String get arvanSecretKey =>
      instance.getString(keyArvanSecretKey) ?? '';

  static String get arvanBucket => instance.getString(keyArvanBucket) ?? '';

  static String get arvanRegion => instance.getString(keyArvanRegion) ?? '';

  static String get arvanEndpoint => instance.getString(keyArvanEndpoint) ?? '';

  static String get arvanPublicBaseUrl =>
      instance.getString(keyArvanPublicBaseUrl) ?? '';

  static String get arvanProfileId =>
      instance.getString(keyArvanProfileId) ?? '';

  // ============================================================
  // Setters Arvan
  // ============================================================
  static Future<void> saveArvanConfig({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String endpoint,
    required String publicBaseUrl,
    required String profileId,
    String apiKeyPanel = '', // 🆕 اضافه شد
  }) async {
    final prefs = instance;
    await prefs.setString(keyArvanAccessKey, accessKey);
    await prefs.setString(keyArvanSecretKey, secretKey);
    await prefs.setString(keyArvanBucket, bucket);
    await prefs.setString(keyArvanRegion, region);
    await prefs.setString(keyArvanEndpoint, endpoint);
    await prefs.setString(keyArvanPublicBaseUrl, publicBaseUrl);
    await prefs.setString(keyArvanProfileId, profileId);
    await prefs.setString(keyArvanApiKeyPanel, apiKeyPanel); // 🆕 اضافه شد
  }

  static Future<void> clearArvanConfig() async {
    final prefs = instance;
    await prefs.remove(keyArvanAccessKey);
    await prefs.remove(keyArvanSecretKey);
    await prefs.remove(keyArvanBucket);
    await prefs.remove(keyArvanRegion);
    await prefs.remove(keyArvanEndpoint);
    await prefs.remove(keyArvanPublicBaseUrl);
    await prefs.remove(keyArvanProfileId);
    await prefs.remove(keyArvanApiKeyPanel); // 🆕 اضافه شد
  }
}

enum TicketStatus {
  pending, // در انتظار بررسی
  approved, // تأیید شده
  rejected, // رد شده
  active, // فعال شده
}

class AppwriteService {
  static const String endpoint = 'https://p.tmapp.ir/v1';
  static const String projectId = '6a33c3ab002a69762b8d';
  static const String databaseId = '6a33c3d8002c94b1221a';
  static const String collectionProfilesId = 'profiles';

  static final Storage storage = Storage(client);

  static SharedPreferences? _prefs;

  // ============================================================
  // مقداردهی اولیه
  // ============================================================
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('AppwriteService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // در AppwriteService اضافه کنید:
  // ============================================================
  // به‌روزرسانی وضعیت تیکت
  // ============================================================
  // ============================================================
  // به‌روزرسانی وضعیت تیکت
  // ============================================================
  static Future<bool> updateTicketStatus({
    required String documentId,
    required String status,
  }) async {
    try {
      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        documentId: documentId,
        data: {'status': status},
      );
      return true;
    } catch (e) {
      print('❌ Error updating ticket status: $e');
      return false;
    }
  }

  // ============================================================
  // متدهای مدیریت تیکت با استیت‌گذاری کامل
  // ============================================================
  // ============================================================
  // متدهای مدیریت تیکت با استیت‌گذاری کامل (در AppwriteService)
  // ============================================================
  // ============================================================
  // به‌روزرسانی وضعیت تیکت و page_type کاربر (برای ادمین)
  // ============================================================
  static Future<bool> approveTicketAndUpdateUser({
    required String ticketId,
    required String profileId,
    required String requestedType,
  }) async {
    try {
      // ۱. به‌روزرسانی وضعیت تیکت به approved
      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        documentId: ticketId,
        data: {'status': 'approved'},
      );

      // ۲. دریافت اطلاعات کاربر
      final user = await findUserByPathUrl(SharedPrefManager.userPathUrl);

      if (user == null) {
        print('❌ User not found');
        return false;
      }

      // ۳. به‌روزرسانی page_type کاربر
      final currentPageTypes = user['page_type'] as List? ?? [];

      // ✅ تبدیل به List<String>
      final List<String> currentPageTypesString = currentPageTypes
          .map((e) => e.toString())
          .toList();

      if (!currentPageTypesString.contains(requestedType)) {
        final newPageTypes = List<String>.from(currentPageTypesString)
          ..add(requestedType);

        await databases.updateDocument(
          databaseId: databaseId,
          collectionId: collectionProfilesId,
          documentId: profileId,
          data: {'page_type': newPageTypes},
        );

        // ۴. به‌روزرسانی SharedPreferences
        await SharedPrefManager.saveUserSession(
          userId: user['id'] ?? '',
          email: user['phone'] ?? '',
          fullName: user['fullname'] ?? '',
          phone: user['phone'] ?? '',
          pathUrl: user['path_url'] ?? '',
          documentId: user['document_id'] ?? '',
          brandName: user['brand_name'] ?? '',
          logoUrl: user['logo_url'] ?? '',
          bio: user['bio'] ?? '',
          domainUrl: user['domain_url'] ?? '',
          font: user['fonts']?.isNotEmpty == true
              ? user['fonts'][0].toString()
              : 'vazir',
          pageType: newPageTypes,
          visit: user['visit'] ?? 0,
          changeLogoColor: user['change_logo_color'] ?? false,
          saveContact: user['save_contact'] ?? false,
          viewPhoneNumber: user['view_phone_number'] ?? false,
          expireDate: user['expire_date'] ?? '',
        );
      }

      // ۵. به‌روزرسانی استیت محلی
      setTicketState(profileId, requestedType, 'active');

      print('✅ Ticket approved and user updated for: $requestedType');
      return true;
    } catch (e) {
      print('❌ Error approving ticket: $e');
      return false;
    }
  }

  // ============================================================
  // متد برای رد کردن تیکت
  // ============================================================
  static Future<bool> rejectTicket({
    required String ticketId,
    required String profileId,
    required String requestedType,
  }) async {
    try {
      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        documentId: ticketId,
        data: {'status': 'rejected'},
      );

      setTicketState(profileId, requestedType, 'rejected');
      return true;
    } catch (e) {
      print('❌ Error rejecting ticket: $e');
      return false;
    }
  }

  // استیت تیکت در حافظه (برای جلوگیری از ثبت تکراری در همان جلسه)
  static Map<String, String> _ticketStates = {};

  // دریافت وضعیت تیکت برای یک نوع خاص
  static String getTicketState(String profileId, String requestedType) {
    final key = '$profileId:$requestedType';
    return _ticketStates[key] ?? 'idle';
  }

  // تنظیم وضعیت تیکت
  static void setTicketState(
    String profileId,
    String requestedType,
    String state,
  ) {
    final key = '$profileId:$requestedType';
    _ticketStates[key] = state;
    print('📌 Ticket state updated: $key -> $state');
  }

  // دریافت وضعیت تیکت از دیتابیس با جزئیات کامل
  static Future<Map<String, dynamic>?> getTicketStatus(
    String profileId,
    String requestedType,
  ) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        queries: [
          Query.equal('profile_id', profileId),
          Query.equal('requested_type', requestedType),
          Query.limit(1),
        ],
      );

      if (response.documents.isNotEmpty) {
        final doc = response.documents.first;
        final status = doc.data['status']?.toString() ?? 'pending';

        setTicketState(profileId, requestedType, status);

        return {
          'id': doc.$id,
          'status': status,
          'createdAt': doc.data['\$createdAt']?.toString() ?? '',
          'updatedAt': doc.data['\$updatedAt']?.toString() ?? '',
          'message': doc.data['message']?.toString() ?? '',
          'fullname': doc.data['fullname']?.toString() ?? '',
          'phone': doc.data['phone']?.toString() ?? '',
          'path_url': doc.data['path_url']?.toString() ?? '',
        };
      }
      return null;
    } catch (e) {
      print('❌ Error getting ticket status: $e');
      return null;
    }
  }

  // بارگذاری همه تیکت‌های کاربر و به‌روزرسانی استیت‌ها
  static Future<void> loadAndSyncTicketStates(String profileId) async {
    try {
      final tickets = await getTickets(profileId);
      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        final status = ticket['status']?.toString() ?? 'pending';
        setTicketState(profileId, type, status);
      }
    } catch (e) {
      print('❌ Error syncing ticket states: $e');
    }
  }

  // متد بهبود یافته برای ثبت تیکت با استیت‌گذاری کامل
  static Future<Map<String, dynamic>?> createTicketWithState({
    required String profileId,
    required String fullname,
    required String phone,
    required String pathUrl,
    required String requestedType,
    required String message,
  }) async {
    try {
      // ۱. بررسی استیت محلی
      final localState = getTicketState(profileId, requestedType);
      if (localState == 'pending') {
        print('⏳ Ticket already pending locally for $requestedType');
        return null;
      }

      // ۲. بررسی تیکت تکراری در دیتابیس
      final existingTicket = await getTicketStatus(profileId, requestedType);
      if (existingTicket != null) {
        final status = existingTicket['status'] ?? 'pending';
        setTicketState(profileId, requestedType, status);

        if (status == 'pending' || status == 'active') {
          print('⏳ Ticket already exists with status: $status');
          return existingTicket;
        }

        if (status == 'approved' || status == 'active') {
          print('❌ Ticket already $status, cannot create new one');
          return null;
        }
      }

      // ۳. ایجاد تیکت جدید
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'fullname': fullname,
          'phone': phone,
          'path_url': pathUrl,
          'requested_type': requestedType,
          'status': 'pending',
          'message': message,
        },
      );

      // ۴. به‌روزرسانی استیت محلی
      setTicketState(profileId, requestedType, 'pending');

      // ۵. تبدیل داده
      final data = response.data as Map;
      final Map<String, dynamic> convertedData = {};
      data.forEach((key, value) {
        convertedData[key.toString()] = value;
      });

      return {
        'id': response.$id,
        'profile_id': convertedData['profile_id']?.toString() ?? '',
        'fullname': convertedData['fullname']?.toString() ?? '',
        'phone': convertedData['phone']?.toString() ?? '',
        'path_url': convertedData['path_url']?.toString() ?? '',
        'requested_type': convertedData['requested_type']?.toString() ?? '',
        'status': convertedData['status']?.toString() ?? 'pending',
        'message': convertedData['message']?.toString() ?? '',
        'createdAt': convertedData['\$createdAt']?.toString() ?? '',
        'updatedAt': convertedData['\$updatedAt']?.toString() ?? '',
      };
    } catch (e) {
      print('❌ Error creating ticket with state: $e');
      return null;
    }
  }

  // ============================================================
  // Getters - استفاده از SharedPrefManager
  // ============================================================
  static String get userId => SharedPrefManager.userId;

  static String get userEmail => SharedPrefManager.userEmail;

  static String get userFullName => SharedPrefManager.userFullName;

  static String get userBrandName => SharedPrefManager.userBrandName;

  static String get userPhone => SharedPrefManager.userPhone;

  static String get userPathUrl => SharedPrefManager.userPathUrl;

  static String get userLogoUrl => SharedPrefManager.userLogoUrl;

  static String get userBio => SharedPrefManager.userBio;

  static String get userDomainUrl => SharedPrefManager.userDomainUrl;

  static String get userFont => SharedPrefManager.userFont;

  static List<String> get userPageType => SharedPrefManager.userPageType;

  static int get userVisit => SharedPrefManager.userVisit;

  static bool get userChangeLogoColor => SharedPrefManager.userChangeLogoColor;

  static bool get userSaveContact => SharedPrefManager.userSaveContact;

  static bool get userViewPhoneNumber => SharedPrefManager.userViewPhoneNumber;

  static String get userExpireDate => SharedPrefManager.userExpireDate;

  static String get documentId => SharedPrefManager.documentId;

  static bool get isLoggedIn => SharedPrefManager.isLoggedIn;

  // ============================================================
  // ذخیره جلسه کاربر
  // ============================================================
  static Future<void> saveUserSession({
    required String userId,
    required String email,
    required String fullName,
    required String phone,
    required String pathUrl,
    required String documentId,
    String brandName = '',
    String logoUrl = '',
    String bio = '',
    String domainUrl = '',
    String font = 'vazir',
    List<String> pageType = const [],
    int visit = 0,
    bool changeLogoColor = false,
    bool saveContact = false,
    bool viewPhoneNumber = false,
    String expireDate = '',
  }) async {
    await SharedPrefManager.saveUserSession(
      userId: userId,
      email: email,
      fullName: fullName,
      phone: phone,
      pathUrl: pathUrl,
      documentId: documentId,
      brandName: brandName,
      logoUrl: logoUrl,
      bio: bio,
      domainUrl: domainUrl,
      font: font,
      pageType: pageType,
      visit: visit,
      changeLogoColor: changeLogoColor,
      saveContact: saveContact,
      viewPhoneNumber: viewPhoneNumber,
      expireDate: expireDate,
    );
  }

  // ============================================================
  // پاک کردن جلسه
  // ============================================================
  static Future<void> clearSession() async {
    await SharedPrefManager.clearAll();
  }

  // ============================================================
  // ادامه کدهای قبلی AppwriteService (بدون تغییر)
  // ============================================================
  // ... بقیه متدها مثل uploadProfileImage, createUser, updateUser و ...

  static Future<Map<String, dynamic>?> uploadProfileImage({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      print('📤 Uploading profile image via Dio...');

      final String fileId = ID.unique();
      final String bucketId = '6a4c76940026d5fb7535';

      // ✅ ساخت FormData
      final formData = FormData.fromMap({
        'fileId': fileId,
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType.parse(mimeType), // ✅ MediaType
        ),
      });

      final dio = Dio();

      // ✅ ارسال درخواست به Appwrite API
      final response = await dio.post(
        'https://p.tmapp.ir/v1/storage/buckets/$bucketId/files',
        data: formData,
        options: Options(
          headers: {
            'X-Appwrite-Project': projectId,
            'X-Appwrite-Response-Format': '1.0.0',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      print('📊 Response status: ${response.statusCode}');

      if (response.statusCode == 201) {
        final data = response.data;
        // ✅ از $id استفاده کن
        final String returnedFileId =
            data['\$id'] ?? fileId; // ← اینجا اصلاح شد

        // ✅ ساخت لینک مستقیم
        final String fileUrl =
            'https://p.tmapp.ir/v1/storage/buckets/$bucketId/files/$returnedFileId/view?project=$projectId';

        print('✅ File uploaded successfully');
        print('   📄 File ID: $returnedFileId');
        print('   🔗 File URL: $fileUrl');

        return {'fileId': returnedFileId, 'fileUrl': fileUrl};
      } else {
        print('❌ Upload failed: ${response.statusCode}');
        print('   Response: ${response.data}');
        return null;
      }
    } catch (e) {
      print('❌ Error uploading profile image: $e');
      return null;
    }
  }

  static Future<bool> deleteProfileImage(String fileId) async {
    try {
      print('🗑️ Deleting profile image: $fileId');

      await storage.deleteFile(
        bucketId: '6a4c76940026d5fb7535',
        fileId: fileId,
      );

      print('✅ Profile image deleted successfully');
      return true;
    } catch (e) {
      print('❌ Error deleting profile image: $e');
      return false;
    }
  }

  static String? extractFileIdFromUrl(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);
      final segments = uri.pathSegments;

      for (int i = 0; i < segments.length; i++) {
        if (segments[i] == 'files' && i + 1 < segments.length) {
          return segments[i + 1];
        }
      }
      return null;
    } catch (e) {
      print('❌ Error extracting fileId: $e');
      return null;
    }
  }

  static Future<String?> getFileViewUrl({
    required String bucketId,
    required String fileId,
  }) async {
    try {
      // این متد خود فایل رو برمیگردونه، نه لینک
      // پس خودمون لینک میسازیم
      return '$endpoint/storage/buckets/$bucketId/files/$fileId/view?project=$projectId';
    } catch (e) {
      print('❌ Error getting file view URL: $e');
      return null;
    }
  }

  // ============================================================
  // ۴. بررسی تکراری بودن path_url
  // ============================================================
  static Future<bool> checkPathUrlExists(String pathUrl) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionProfilesId,
        queries: [Query.equal('path_url', pathUrl), Query.limit(1)],
      );
      return response.documents.isNotEmpty;
    } catch (e) {
      print('❌ Error checking path_url: $e');
      return false;
    }
  }

  // ============================================================
  // ۵. ایجاد کاربر با path_url دلخواه
  // ============================================================
  static Future<Map<String, dynamic>?> createUser({
    required String fullname,
    required String phone,
    required String pass,
    required String pathUrl,
  }) async {
    try {
      // ✅ بررسی تکراری بودن path_url
      final exists = await checkPathUrlExists(pathUrl);
      if (exists) {
        print('❌ path_url already exists: $pathUrl');
        return null;
      }

      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionProfilesId,
        documentId: ID.unique(),
        data: {
          'fullname': fullname,
          'brand_name': '',
          'bio': '',
          'phone': phone,
          'logo_url': '',
          'path_url': pathUrl,
          'domain_url': '',
          'expire_date': '',
          'visit': 0,
          'page_type': [],
          'fonts': ['vazir'],
          'pass': pass,
          'change_logo_color': false,
          'save_contact': false,
          'view_phone_number': false,
        },
      );

      return {
        'id': response.$id,
        'fullname': response.data['fullname'] ?? '',
        'brand_name': response.data['brand_name'] ?? '',
        'bio': response.data['bio'] ?? '',
        'phone': response.data['phone'] ?? '',
        'logo_url': response.data['logo_url'] ?? '',
        'path_url': response.data['path_url'] ?? '',
        'domain_url': response.data['domain_url'] ?? '',
        'expire_date': response.data['expire_date'] ?? '',
        'visit': response.data['visit'] ?? 0,
        'page_type': _convertToStringList(response.data['page_type']),
        'fonts': _convertToStringList(response.data['fonts']),
        'pass': response.data['pass'] ?? '',
        'change_logo_color': response.data['change_logo_color'] ?? false,
        'save_contact': response.data['save_contact'] ?? false,
        'view_phone_number': response.data['view_phone_number'] ?? false,
        'document_id': response.$id,
      };
    } catch (e) {
      print('❌ Error creating user: $e');
      return null;
    }
  }

  // ============================================================
  // ۶. دریافت کاربر با path_url
  // ============================================================
  static Future<Map<String, dynamic>?> findUserByPathUrl(String pathUrl) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionProfilesId,
        queries: [Query.equal('path_url', pathUrl), Query.limit(1)],
      );

      if (response.documents.isNotEmpty) {
        final doc = response.documents.first;
        return {
          'id': doc.$id,
          'fullname': doc.data['fullname'] ?? '',
          'brand_name': doc.data['brand_name'] ?? '',
          'bio': doc.data['bio'] ?? '',
          'phone': doc.data['phone'] ?? '',
          'logo_url': doc.data['logo_url'] ?? '',
          'path_url': doc.data['path_url'] ?? '',
          'domain_url': doc.data['domain_url'] ?? '',
          'expire_date': doc.data['expire_date'] ?? '',
          'visit': doc.data['visit'] ?? 0,
          'page_type': _convertToStringList(doc.data['page_type']),
          'fonts': _convertToStringList(doc.data['fonts']),
          'pass': doc.data['pass'] ?? '',
          'change_logo_color': doc.data['change_logo_color'] ?? false,
          'save_contact': doc.data['save_contact'] ?? false,
          'view_phone_number': doc.data['view_phone_number'] ?? false,
          'document_id': doc.$id,
        };
      }
      return null;
    } catch (e) {
      print('❌ Error finding user: $e');
      return null;
    }
  }

  // ============================================================
  // ۷. به‌روزرسانی کامل اطلاعات کاربر
  // ============================================================
  static Future<bool> updateUser({
    required String documentId,
    required String fullname,
    required String brandName,
    required String phone,
    required String pathUrl,
    String? bio,
    String? logoUrl,
    String? domainUrl,
    String? font,
    List<String>? pageType,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? expireDate,
  }) async {
    try {
      final data = <String, dynamic>{
        'fullname': fullname,
        'brand_name': brandName,
        'phone': phone,
        'path_url': pathUrl,
      };

      if (bio != null) data['bio'] = bio;
      if (logoUrl != null) data['logo_url'] = logoUrl;
      if (domainUrl != null) data['domain_url'] = domainUrl;
      if (font != null) data['fonts'] = [font];
      if (pageType != null) data['page_type'] = pageType;
      if (changeLogoColor != null) data['change_logo_color'] = changeLogoColor;
      if (saveContact != null) data['save_contact'] = saveContact;
      if (viewPhoneNumber != null) data['view_phone_number'] = viewPhoneNumber;
      if (expireDate != null) data['expire_date'] = expireDate;

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionProfilesId,
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('❌ Error updating user: $e');
      return false;
    }
  }

  // ============================================================
  // ۸. به‌روزرسانی فقط logo_url
  // ============================================================
  static Future<bool> updateUserLogo({
    required String documentId,
    required String logoUrl,
  }) async {
    try {
      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionProfilesId,
        documentId: documentId,
        data: {'logo_url': logoUrl},
      );
      return true;
    } catch (e) {
      print('❌ Error updating user logo: $e');
      return false;
    }
  }

  // ============================================================
  // ۱۱. متدهای کمکی
  // ============================================================
  static List<String> _convertToStringList(dynamic value) {
    if (value == null) return [];
    if (value is List<String>) return value;
    if (value is List<dynamic>) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  // ============================================================
  // ۱۲. دریافت api_bucket و ذخیره در SharedPreferences
  // ============================================================
  static Future<Map<String, dynamic>?> loadAndSaveApiBucket(
    String profileId,
  ) async {
    try {
      final apiBucket = await getApiBucketByProfileId(profileId);

      if (apiBucket != null) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('arvan_access_key', apiBucket['accessKey'] ?? '');
        await prefs.setString('arvan_secret_key', apiBucket['secretKey'] ?? '');
        await prefs.setString('arvan_bucket', apiBucket['bucket'] ?? '');
        await prefs.setString('arvan_region', apiBucket['region'] ?? '');
        await prefs.setString('arvan_endpoint', apiBucket['endpoint'] ?? '');
        await prefs.setString(
          'arvan_public_base_url',
          apiBucket['publicUrl'] ?? '',
        );
        await prefs.setString(
          'arvan_profile_id',
          apiBucket['profile_id'] ?? '',
        );

        print('✅ ApiBucket loaded and saved to SharedPreferences');
        return apiBucket;
      }

      print('⚠️ No api_bucket found for profile_id: $profileId');
      return null;
    } catch (e) {
      print('❌ Error loading api_bucket: $e');
      return null;
    }
  }

  // ============================================================
  // ۱۳. دریافت api_bucket از دیتابیس
  // ============================================================
  static Future<Map<String, dynamic>?> getApiBucketByProfileId(
    String profileId,
  ) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionApiBucketId,
        queries: [Query.equal('profile_id', profileId), Query.limit(1)],
      );

      if (response.documents.isNotEmpty) {
        final doc = response.documents.first;
        return {
          'id': doc.$id,
          'accessKey': doc.data['accessKey'] ?? '',
          'secretKey': doc.data['secretKey'] ?? '',
          'bucket': doc.data['bucket'] ?? '',
          'region': doc.data['region'] ?? '',
          'endpoint': doc.data['endpoint'] ?? '',
          'profile_id': doc.data['profile_id'] ?? '',
          'publicUrl': doc.data['publicUrl'] ?? '',
          'apikeypanel': doc.data['apikeypanel'] ?? '', // 🆕 اضافه شد
        };
      }
      return null;
    } catch (e) {
      print('❌ Error getting api_bucket: $e');
      return null;
    }
  }

  // ✅ اصلاح Client برای Web
  static final Client client = Client()
      .setEndpoint(endpoint)
      .setProject(projectId)
      .setSelfSigned(status: true) // ✅ مهم برای Web
      ; // ✅ افزایش تایم‌اوت

  static final Account account = Account(client);
  static final Databases databases = Databases(client);

  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserFullName = 'user_full_name';
  static const String keyUserBrandName = 'user_brand_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserPathUrl = 'user_path_url';
  static const String keyUserLogoUrl = 'user_logo_url';
  static const String keyUserBio = 'user_bio';
  static const String keyUserDomainUrl = 'user_domain_url';
  static const String keyUserFont = 'user_font';
  static const String keyUserPageType = 'user_page_type';
  static const String keyUserVisit = 'user_visit';
  static const String keyUserChangeLogoColor = 'user_change_logo_color';
  static const String keyUserSaveContact = 'user_save_contact';
  static const String keyUserViewPhoneNumber = 'user_view_phone_number';
  static const String keyUserExpireDate = 'user_expire_date';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyDocumentId = 'document_id';

  static const String collectionApiBucketId = 'api_bucket';

  // در AppwriteService - متد createApiBucket را اصلاح کنید
  static Future<Map<String, dynamic>?> createApiBucket({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String endpoint,
    required String profileId,
    String? publicUrl,
    String? apiKeyPanel, // 🆕 اضافه شد
  }) async {
    try {
      // ✅ استفاده از AppwriteService.userId به جای this.userId
      print('📝 Creating api_bucket for profileId: $profileId');

      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionApiBucketId,
        documentId: ID.unique(),
        data: {
          'accessKey': accessKey,
          'secretKey': secretKey,
          'bucket': bucket,
          'region': region,
          'endpoint': endpoint,
          'profile_id': profileId,
          'publicUrl': publicUrl ?? '',
          'apikeypanel': apiKeyPanel ?? '', // 🆕 اضافه شد

        },
      );

      print('✅ api_bucket created successfully');
      return {
        'id': response.$id,
        'accessKey': response.data['accessKey'] ?? '',
        'secretKey': response.data['secretKey'] ?? '',
        'bucket': response.data['bucket'] ?? '',
        'region': response.data['region'] ?? '',
        'endpoint': response.data['endpoint'] ?? '',
        'profile_id': response.data['profile_id'] ?? '',
        'publicUrl': response.data['publicUrl'] ?? '',
        'apikeypanel': response.data['apiKeyPanel'] ?? '', // 🆕 اضافه شد
      };
    } catch (e) {
      print('❌ Error creating api_bucket: $e');
      if (e is AppwriteException) {
        print('   Code: ${e.code}');
        print('   Message: ${e.message}');
      }
      return null;
    }
  }

  // ============================================================
  // ۳. به‌روزرسانی api_bucket
  // ============================================================
  static Future<bool> updateApiBucket({
    required String documentId,
    String? accessKey,
    String? secretKey,
    String? bucket,
    String? region,
    String? endpoint,
    String? publicUrl,
    String? apiKeyPanel, // 🆕 اضافه شد
  }) async {
    try {
      final data = <String, dynamic>{};

      if (accessKey != null) data['accessKey'] = accessKey;
      if (secretKey != null) data['secretKey'] = secretKey;
      if (bucket != null) data['bucket'] = bucket;
      if (region != null) data['region'] = region;
      if (endpoint != null) data['endpoint'] = endpoint;
      if (publicUrl != null) data['publicUrl'] = publicUrl;
      if (apiKeyPanel != null) data['apikeypanel'] = apiKeyPanel; // 🆕 اضافه شد

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionApiBucketId,
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('Error updating api_bucket: $e');
      return false;
    }
  }

  // ============================================================
  // ۴. حذف api_bucket
  // ============================================================
  static Future<bool> deleteApiBucket(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionApiBucketId,
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('Error deleting api_bucket: $e');
      return false;
    }
  }

  // ============================================================
  // ۶. بررسی وجود api_bucket برای کاربر
  // ============================================================
  static Future<bool> hasApiBucket(String profileId) async {
    try {
      final apiBucket = await getApiBucketByProfileId(profileId);
      return apiBucket != null;
    } catch (e) {
      print('Error checking api_bucket: $e');
      return false;
    }
  }

  static const String collectionCategoriesLinkId = 'categories_link';
  static const String collectionProfileLinksId = 'profile_links';

  // دریافت لیست دسته‌بندی‌ها با فیلتر type
  static Future<List<Map<String, dynamic>>> getCategoriesByType(
    String type,
  ) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionCategoriesLinkId,
        queries: [Query.equal('type', type), Query.limit(100)],
      );

      return response.documents.map((doc) {
        return {
          'id': doc.$id,
          'type': doc.data['type'] ?? '',
          'name_fa': doc.data['name_fa'] ?? '',
          'icon_url': doc.data['icon_url'] ?? '',
          'createdAt': doc.data['\$createdAt'] ?? '',
          'updatedAt': doc.data['\$updatedAt'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }

  // دریافت لیست لینک‌های کاربر با profile_id
  static Future<List<Map<String, dynamic>>> getProfileLinks(
    String profileId,
  ) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionProfileLinksId,
        queries: [Query.equal('profile_id', profileId), Query.limit(100)],
      );

      return response.documents.map((doc) {
        return {
          'id': doc.$id,
          'profile_id': doc.data['profile_id'] ?? '',
          'icon_url': doc.data['icon_url'] ?? '',
          'name_fa': doc.data['name_fa'] ?? '',
          'link_url': doc.data['link_url'] ?? '',
          'type': doc.data['type'] ?? '',
          'visit': doc.data['visit'] ?? 0,
          'createdAt': doc.data['\$createdAt'] ?? '',
          'updatedAt': doc.data['\$updatedAt'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting profile links: $e');
      return [];
    }
  }

  // ایجاد لینک جدید برای کاربر
  static Future<Map<String, dynamic>?> createProfileLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) async {
    try {
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionProfileLinksId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'icon_url': iconUrl,
          'name_fa': nameFa,
          'link_url': linkUrl,
          'type': type,
          'visit': 0,
        },
      );

      return {
        'id': response.$id,
        'profile_id': response.data['profile_id'] ?? '',
        'icon_url': response.data['icon_url'] ?? '',
        'name_fa': response.data['name_fa'] ?? '',
        'link_url': response.data['link_url'] ?? '',
        'type': response.data['type'] ?? '',
        'visit': response.data['visit'] ?? 0,
        'createdAt': response.data['\$createdAt'] ?? '',
        'updatedAt': response.data['\$updatedAt'] ?? '',
      };
    } catch (e) {
      print('Error creating profile link: $e');
      return null;
    }
  }

  // به‌روزرسانی لینک با لینک آدرس
  // در فایل AppwriteService
  static Future<bool> updateProfileLink({
    required String documentId,
    required String nameFa,
    required String linkUrl,
    String? iconUrl, // اضافه کردن پارامتر اختیاری
  }) async {
    try {
      final data = {'name_fa': nameFa, 'link_url': linkUrl};

      // اگر آیکون جدید ارسال شده باشد، آن را اضافه کن
      if (iconUrl != null) {
        data['icon_url'] = iconUrl;
      }

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionProfileLinksId,
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('Error updating profile link: $e');
      return false;
    }
  }

  // حذف لینک
  static Future<bool> deleteProfileLink(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionProfileLinksId,
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('Error deleting profile link: $e');
      return false;
    }
  }

  // ============================================================
  // متدهای کارت‌های بانکی
  // ============================================================

  static const String collectionBankCardsId = 'bank_cards';

  // دریافت لیست کارت‌های بانکی کاربر
  static Future<List<Map<String, dynamic>>> getBankCards(
    String profileId,
  ) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionBankCardsId,
        queries: [Query.equal('profile_id', profileId), Query.limit(100)],
      );

      return response.documents.map((doc) {
        return {
          'id': doc.$id,
          'profile_id': doc.data['profile_id'] ?? '',
          'card_number': doc.data['card_number'] ?? '',
          'shaba_number': doc.data['shaba_number'] ?? '',
          'icon_url': doc.data['icon_url'] ?? '',
          'name_fa': doc.data['name_fa'] ?? '',
          'fullname': doc.data['fullname'] ?? '',
          'createdAt': doc.data['\$createdAt'] ?? '',
          'updatedAt': doc.data['\$updatedAt'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting bank cards: $e');
      return [];
    }
  }

  // ایجاد کارت بانکی جدید
  static Future<Map<String, dynamic>?> createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) async {
    try {
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionBankCardsId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'card_number': cardNumber,
          'shaba_number': shabaNumber,
          'icon_url': iconUrl,
          'name_fa': nameFa,
          'fullname': fullname,
        },
      );

      return {
        'id': response.$id,
        'profile_id': response.data['profile_id'] ?? '',
        'card_number': response.data['card_number'] ?? '',
        'shaba_number': response.data['shaba_number'] ?? '',
        'icon_url': response.data['icon_url'] ?? '',
        'name_fa': response.data['name_fa'] ?? '',
        'fullname': response.data['fullname'] ?? '',
        'createdAt': response.data['\$createdAt'] ?? '',
        'updatedAt': response.data['\$updatedAt'] ?? '',
      };
    } catch (e) {
      print('Error creating bank card: $e');
      return null;
    }
  }

  // به‌روزرسانی کارت بانکی
  static Future<bool> updateBankCard({
    required String documentId,
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  }) async {
    try {
      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionBankCardsId,
        documentId: documentId,
        data: {
          'card_number': cardNumber,
          'shaba_number': shabaNumber,
          'fullname': fullname,
        },
      );
      return true;
    } catch (e) {
      print('Error updating bank card: $e');
      return false;
    }
  }

  // حذف کارت بانکی
  static Future<bool> deleteBankCard(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionBankCardsId,
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('Error deleting bank card: $e');
      return false;
    }
  }

  static const String collectionWorkingHoursId = 'working_hours';

  // دریافت ساعات کاری کاربر
  static Future<List<Map<String, dynamic>>> getWorkingHours(
    String profileId,
  ) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionWorkingHoursId,
        queries: [Query.equal('profile_id', profileId), Query.limit(100)],
      );

      return response.documents.map((doc) {
        return {
          'id': doc.$id,
          'profile_id': doc.data['profile_id'] ?? '',
          'day_of_week': doc.data['day_of_week'] ?? '',
          'start_time': doc.data['start_time'] ?? '',
          'end_time': doc.data['end_time'] ?? '',
          'is_active': doc.data['is_active'] ?? false,
          // از دیتابیس integer می‌آید
          'lunch_break': doc.data['lunch_break'] ?? '',
          'break_duration': doc.data['break_duration'] ?? 0,
          'slot_duration': doc.data['slot_duration'] ?? 0,
          'slot_gap': doc.data['slot_gap'] ?? 0,
          'break_after_slots': doc.data['break_after_slots'] ?? 0,
          'createdAt': doc.data['\$createdAt'] ?? '',
          'updatedAt': doc.data['\$updatedAt'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting working hours: $e');
      return [];
    }
  }

  // ایجاد ساعات کاری
  static Future<Map<String, dynamic>?> createWorkingHour({
    required String profileId,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    bool isActive = true,
    String lunchBreak = '',
    int breakDuration = 0,
    int slotDuration = 0,
    int slotGap = 0,
    int breakAfterSlots = 0,
  }) async {
    try {
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionWorkingHoursId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'day_of_week': dayOfWeek,
          'start_time': startTime,
          'end_time': endTime,
          'is_active': isActive ? 1 : 0, // ✅ bool → integer
          'lunch_break': lunchBreak,
          'break_duration': breakDuration,
          'slot_duration': slotDuration,
          'slot_gap': slotGap,
          'break_after_slots': breakAfterSlots,
        },
      );

      return {
        'id': response.$id,
        'profile_id': response.data['profile_id'] ?? '',
        'day_of_week': response.data['day_of_week'] ?? '',
        'start_time': response.data['start_time'] ?? '',
        'end_time': response.data['end_time'] ?? '',
        'is_active': response.data['is_active'] ?? false,
        'lunch_break': response.data['lunch_break'] ?? '',
        'break_duration': response.data['break_duration'] ?? 0,
        'slot_duration': response.data['slot_duration'] ?? 0,
        'slot_gap': response.data['slot_gap'] ?? 0,
        'break_after_slots': response.data['break_after_slots'] ?? 0,
        'createdAt': response.data['\$createdAt'] ?? '',
        'updatedAt': response.data['\$updatedAt'] ?? '',
      };
    } catch (e) {
      print('Error creating working hour: $e');
      return null;
    }
  }

  // به‌روزرسانی ساعات کاری
  static Future<bool> updateWorkingHour({
    required String documentId,
    required String startTime,
    required String endTime,
    bool? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  }) async {
    try {
      final data = <String, dynamic>{
        'start_time': startTime,
        'end_time': endTime,
      };

      // ✅ bool → integer
      if (isActive != null) data['is_active'] = isActive ? 1 : 0;
      if (lunchBreak != null) data['lunch_break'] = lunchBreak;
      if (breakDuration != null) data['break_duration'] = breakDuration;
      if (slotDuration != null) data['slot_duration'] = slotDuration;
      if (slotGap != null) data['slot_gap'] = slotGap;
      if (breakAfterSlots != null) data['break_after_slots'] = breakAfterSlots;

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionWorkingHoursId,
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('Error updating working hour: $e');
      return false;
    }
  }

  // حذف ساعات کاری
  static Future<bool> deleteWorkingHour(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionWorkingHoursId,
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('Error deleting working hour: $e');
      return false;
    }
  }

  // ============================================================
  // متدهای profile_categories و category_items
  // ============================================================

  static const String collectionProfileCategoriesId = 'profile_categories';
  static const String collectionCategoryItemsId = 'category_items';

  // ============================================================
  // ۱. متدهای profile_categories
  // ============================================================

  // دریافت دسته‌بندی‌های کاربر بر اساس type
  static Future<List<Map<String, dynamic>>> getProfileCategories({
    required String profileId,
    String? type, // 'menu' یا 'portfolio'
  }) async {
    try {
      final queries = [Query.equal('profile_id', profileId), Query.limit(100)];

      if (type != null) {
        queries.add(Query.equal('type', type));
      }

      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionProfileCategoriesId,
        queries: queries,
      );

      return response.documents.map((doc) {
        return {
          'id': doc.$id,
          'profile_id': doc.data['profile_id'] ?? '',
          'name_fa': doc.data['name_fa'] ?? '',
          'type': doc.data['type'] ?? '',
          'is_active': doc.data['is_active'] ?? false,
          'createdAt': doc.data['\$createdAt'] ?? '',
          'updatedAt': doc.data['\$updatedAt'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting profile categories: $e');
      return [];
    }
  }

  // ایجاد دسته‌بندی جدید
  static Future<Map<String, dynamic>?> createProfileCategory({
    required String profileId,
    required String nameFa,
    required String type,
    bool isActive = true,
  }) async {
    try {
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionProfileCategoriesId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'name_fa': nameFa,
          'type': type,
          'is_active': isActive,
        },
      );

      return {
        'id': response.$id,
        'profile_id': response.data['profile_id'] ?? '',
        'name_fa': response.data['name_fa'] ?? '',
        'type': response.data['type'] ?? '',
        'is_active': response.data['is_active'] ?? false,
        'createdAt': response.data['\$createdAt'] ?? '',
        'updatedAt': response.data['\$updatedAt'] ?? '',
      };
    } catch (e) {
      print('Error creating profile category: $e');
      return null;
    }
  }

  // به‌روزرسانی دسته‌بندی
  static Future<bool> updateProfileCategory({
    required String documentId,
    required String nameFa,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{'name_fa': nameFa};
      if (isActive != null) data['is_active'] = isActive;

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionProfileCategoriesId,
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('Error updating profile category: $e');
      return false;
    }
  }

  // حذف دسته‌بندی
  static Future<bool> deleteProfileCategory(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionProfileCategoriesId,
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('Error deleting profile category: $e');
      return false;
    }
  }

  // ============================================================
  // ۲. متدهای category_items
  // ============================================================

  // دریافت آیتم‌های یک دسته‌بندی
  static Future<List<Map<String, dynamic>>> getCategoryItems({
    required String profileCategoryId,
  }) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionCategoryItemsId,
        queries: [
          Query.equal('profile_category_id', profileCategoryId),
          Query.limit(100),
        ],
      );

      return response.documents.map((doc) {
        return {
          'id': doc.$id,
          'profile_category_id': doc.data['profile_category_id'] ?? '',
          'title': doc.data['title'] ?? '',
          'description': doc.data['description'] ?? '',
          'image_url': doc.data['image_url'] ?? '',
          'price': doc.data['price'] ?? '',
          'click_url': doc.data['click_url'] ?? '',
          'is_active': doc.data['is_active'] ?? false,
          'createdAt': doc.data['\$createdAt'] ?? '',
          'updatedAt': doc.data['\$updatedAt'] ?? '',
        };
      }).toList();
    } catch (e) {
      print('Error getting category items: $e');
      return [];
    }
  }

  // ایجاد آیتم جدید
  static Future<Map<String, dynamic>?> createCategoryItem({
    required String profileCategoryId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool isActive = true,
  }) async {
    try {
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionCategoryItemsId,
        documentId: ID.unique(),
        data: {
          'profile_category_id': profileCategoryId,
          'title': title,
          'description': description ?? '',
          'image_url': imageUrl ?? '',
          'price': price ?? '',
          'click_url': clickUrl ?? '',
          'is_active': isActive,
        },
      );

      return {
        'id': response.$id,
        'profile_category_id': response.data['profile_category_id'] ?? '',
        'title': response.data['title'] ?? '',
        'description': response.data['description'] ?? '',
        'image_url': response.data['image_url'] ?? '',
        'price': response.data['price'] ?? '',
        'click_url': response.data['click_url'] ?? '',
        'is_active': response.data['is_active'] ?? false,
        'createdAt': response.data['\$createdAt'] ?? '',
        'updatedAt': response.data['\$updatedAt'] ?? '',
      };
    } catch (e) {
      print('Error creating category item: $e');
      return null;
    }
  }

  // به‌روزرسانی آیتم
  static Future<bool> updateCategoryItem({
    required String documentId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  }) async {
    try {
      final data = <String, dynamic>{'title': title};
      if (description != null) data['description'] = description;
      if (imageUrl != null) data['image_url'] = imageUrl;
      if (price != null) data['price'] = price;
      if (clickUrl != null) data['click_url'] = clickUrl;
      if (isActive != null) data['is_active'] = isActive;

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: collectionCategoryItemsId,
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('Error updating category item: $e');
      return false;
    }
  }

  // حذف آیتم
  static Future<bool> deleteCategoryItem(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: collectionCategoryItemsId,
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('Error deleting category item: $e');
      return false;
    }
  }

  // ============================================================
  // متدهای appointments (نوبت‌ها)
  // ============================================================

  // دریافت لیست نوبت‌ها با پیجینگ
  static Future<List<Map<String, dynamic>>> getAppointments({
    required String profileId,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: 'appointments',
        queries: [
          Query.equal('profile_id', profileId),
          Query.limit(limit),
          Query.offset(offset),
          Query.orderDesc('\$createdAt'), // ✅ این خط رو اضافه کن
        ],
      );

      final List<Map<String, dynamic>> result = [];

      for (final doc in response.documents) {
        try {
          result.add({
            'id': doc.$id,
            'profile_id': doc.data['profile_id']?.toString() ?? '',
            'user_fullname': doc.data['user_fullname']?.toString() ?? '',
            'user_phone': doc.data['user_phone']?.toString() ?? '',
            'appointment_date_only':
                doc.data['appointment_date_only']?.toString() ?? '',
            'appointment_time_start':
                doc.data['appointment_time_start']?.toString() ?? '',
            'appointment_time_end':
                doc.data['appointment_time_end']?.toString() ?? '',
            'service_duration':
                (doc.data['service_duration'] as num?)?.toInt() ?? 0,
            'status': doc.data['status']?.toString() ?? 'registered',
            'createdAt': doc.data['\$createdAt']?.toString() ?? '',
            'updatedAt': doc.data['\$updatedAt']?.toString() ?? '',
          });
        } catch (e) {
          print('❌ Error parsing document ${doc.$id}: $e');
          continue;
        }
      }

      return result;
    } catch (e) {
      print('❌ Error getting appointments: $e');
      return [];
    }
  }

  // دریافت تعداد کل نوبت‌ها
  static Future<int> getAppointmentsCount(String profileId) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: 'appointments',
        queries: [
          Query.equal('profile_id', profileId),
          Query.limit(1),
          Query.orderDesc('\$createdAt'), // ✅ این خط رو اضافه کن
        ],
      );
      return response.total;
    } catch (e) {
      print('❌ Error getting appointments count: $e');
      return 0;
    }
  }

  // حذف نوبت
  static Future<bool> deleteAppointment(String documentId) async {
    try {
      await databases.deleteDocument(
        databaseId: databaseId,
        collectionId: 'appointments',
        documentId: documentId,
      );
      return true;
    } catch (e) {
      print('❌ Error deleting appointment: $e');
      return false;
    }
  }

  // به‌روزرسانی زمان نوبت
  static Future<bool> updateAppointmentTime({
    required String documentId,
    required String startTime,
    required String endTime,
  }) async {
    try {
      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: 'appointments',
        documentId: documentId,
        data: {
          'appointment_time_start': startTime,
          'appointment_time_end': endTime,
        },
      );
      return true;
    } catch (e) {
      print('❌ Error updating appointment time: $e');
      return false;
    }
  }

  // به‌روزرسانی کامل نوبت
  static Future<bool> updateAppointment({
    required String documentId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (userFullname != null) data['user_fullname'] = userFullname;
      if (userPhone != null) data['user_phone'] = userPhone;
      if (appointmentDateOnly != null)
        data['appointment_date_only'] = appointmentDateOnly;
      if (appointmentTimeStart != null)
        data['appointment_time_start'] = appointmentTimeStart;
      if (appointmentTimeEnd != null)
        data['appointment_time_end'] = appointmentTimeEnd;
      if (serviceDuration != null) data['service_duration'] = serviceDuration;
      if (status != null) data['status'] = status;

      await databases.updateDocument(
        databaseId: databaseId,
        collectionId: 'appointments',
        documentId: documentId,
        data: data,
      );
      return true;
    } catch (e) {
      print('❌ Error updating appointment: $e');
      return false;
    }
  }

  // ایجاد نوبت جدید
  static Future<Map<String, dynamic>?> createAppointment({
    required String profileId,
    required String userFullname,
    required String userPhone,
    required String appointmentDateOnly,
    required String appointmentTimeStart,
    required String appointmentTimeEnd,
    int serviceDuration = 0,
    String status = 'registered',
  }) async {
    try {
      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: 'appointments',
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'user_fullname': userFullname,
          'user_phone': userPhone,
          'appointment_date_only': appointmentDateOnly,
          'appointment_time_start': appointmentTimeStart,
          'appointment_time_end': appointmentTimeEnd,
          'service_duration': serviceDuration,
          'status': status,
        },
      );

      return {
        'id': response.$id,
        'profile_id': response.data['profile_id']?.toString() ?? '',
        'user_fullname': response.data['user_fullname']?.toString() ?? '',
        'user_phone': response.data['user_phone']?.toString() ?? '',
        'appointment_date_only':
            response.data['appointment_date_only']?.toString() ?? '',
        'appointment_time_start':
            response.data['appointment_time_start']?.toString() ?? '',
        'appointment_time_end':
            response.data['appointment_time_end']?.toString() ?? '',
        'service_duration':
            (response.data['service_duration'] as num?)?.toInt() ?? 0,
        'status': response.data['status']?.toString() ?? 'registered',
        'createdAt': response.data['\$createdAt']?.toString() ?? '',
        'updatedAt': response.data['\$updatedAt']?.toString() ?? '',
      };
    } catch (e) {
      print('❌ Error creating appointment: $e');
      return null;
    }
  }

  // ============================================================
  // متدهای tickets
  // ============================================================

  static const String collectionTicketsId = 'tickets';

  // ایجاد تیکت جدید - نسخه نهایی
  static Future<Map<String, dynamic>?> createTicket({
    required String profileId,
    required String fullname,
    required String phone,
    required String pathUrl,
    required String requestedType,
    required String message,
  }) async {
    try {
      // ✅ بررسی تکراری بودن تیکت
      final existingTickets = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        queries: [
          Query.equal('profile_id', profileId),
          Query.equal('requested_type', requestedType),
          Query.equal('status', 'pending'),
          Query.limit(1),
        ],
      );

      if (existingTickets.documents.isNotEmpty) {
        print('❌ Ticket already exists for this type');
        return null;
      }

      final response = await databases.createDocument(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        documentId: ID.unique(),
        data: {
          'profile_id': profileId,
          'fullname': fullname,
          'phone': phone,
          'path_url': pathUrl,
          'requested_type': requestedType,
          'status': 'pending',
          'message': message,
        },
      );

      // ✅ تبدیل IdentityMap با JSON
      final data = response.data as Map;
      final Map<String, dynamic> convertedData = {};
      data.forEach((key, value) {
        convertedData[key.toString()] = value;
      });

      return {
        'id': response.$id,
        'profile_id': convertedData['profile_id']?.toString() ?? '',
        'fullname': convertedData['fullname']?.toString() ?? '',
        'phone': convertedData['phone']?.toString() ?? '',
        'path_url': convertedData['path_url']?.toString() ?? '',
        'requested_type': convertedData['requested_type']?.toString() ?? '',
        'status': convertedData['status']?.toString() ?? 'pending',
        'message': convertedData['message']?.toString() ?? '',
        'createdAt': convertedData['\$createdAt']?.toString() ?? '',
        'updatedAt': convertedData['\$updatedAt']?.toString() ?? '',
      };
    } catch (e) {
      print('❌ Error creating ticket: $e');
      return null;
    }
  }

  // دریافت لیست تیکت‌های کاربر
  static Future<List<Map<String, dynamic>>> getTickets(String profileId) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        queries: [
          Query.equal('profile_id', profileId),
          Query.orderDesc('\$createdAt'),
          Query.limit(100),
        ],
      );

      final List<Map<String, dynamic>> result = [];

      for (final doc in response.documents) {
        // ✅ تبدیل IdentityMap با JSON
        final data = doc.data as Map;
        final Map<String, dynamic> convertedData = {};
        data.forEach((key, value) {
          convertedData[key.toString()] = value;
        });

        result.add({
          'id': doc.$id,
          'profile_id': convertedData['profile_id']?.toString() ?? '',
          'fullname': convertedData['fullname']?.toString() ?? '',
          'phone': convertedData['phone']?.toString() ?? '',
          'path_url': convertedData['path_url']?.toString() ?? '',
          'requested_type': convertedData['requested_type']?.toString() ?? '',
          'status': convertedData['status']?.toString() ?? 'pending',
          'message': convertedData['message']?.toString() ?? '',
          'createdAt': convertedData['\$createdAt']?.toString() ?? '',
          'updatedAt': convertedData['\$updatedAt']?.toString() ?? '',
        });
      }

      return result;
    } catch (e) {
      print('❌ Error getting tickets: $e');
      return [];
    }
  }

  // // به‌روزرسانی وضعیت تیکت (فقط ادمین)
  // static Future<bool> updateTicketStatus({
  //   required String documentId,
  //   required String status,
  // }) async {
  //   try {
  //     await databases.updateDocument(
  //       databaseId: databaseId,
  //       collectionId: collectionTicketsId,
  //       documentId: documentId,
  //       data: {'status': status},
  //     );
  //     return true;
  //   } catch (e) {
  //     print('❌ Error updating ticket: $e');
  //     return false;
  //   }
  // }

  // بررسی اینکه کاربر قبلاً برای یک type خاص تیکت ثبت کرده
  static Future<bool> hasPendingTicket(String profileId, String type) async {
    try {
      final response = await databases.listDocuments(
        databaseId: databaseId,
        collectionId: collectionTicketsId,
        queries: [
          Query.equal('profile_id', profileId),
          Query.equal('requested_type', type),
          Query.equal('status', 'pending'),
          Query.limit(1),
        ],
      );
      return response.documents.isNotEmpty;
    } catch (e) {
      print('❌ Error checking pending ticket: $e');
      return false;
    }
  }
}

class ExpireDateHelper {
  static DateTime? parseShamsiToGregorian(String shamsiDate) {
    try {
      if (shamsiDate.isEmpty) return null;
      final parts = shamsiDate.split('-');
      if (parts.length != 3) return null;
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      final shamsi = Jalali(year, month, day);
      final gregorian = shamsi.toDateTime();
      return DateTime(
        gregorian.year,
        gregorian.month,
        gregorian.day,
        23,
        59,
        59,
      );
    } catch (e) {
      return null;
    }
  }

  static int getRemainingDays(String shamsiDate) {
    final expireDate = parseShamsiToGregorian(shamsiDate);
    if (expireDate == null) return -1;
    final now = DateTime.now();
    final difference = expireDate.difference(now);
    return difference.inDays;
  }

  static String getExpireStatus(String shamsiDate) {
    final days = getRemainingDays(shamsiDate);
    if (shamsiDate.isEmpty) return '⚠️ تاریخ انقضا ثبت نشده';
    if (days < 0) return '❌ منقضی شده (${days.abs()} روز گذشته)';
    if (days == 0) return '⚠️ امروز منقضی می‌شود';
    if (days <= 7) return '⚠️ ${days} روز تا انقضا (نزدیک به اتمام)';
    if (days <= 30) return '🟡 ${days} روز تا انقضا';
    return '✅ ${days} روز تا انقضا';
  }

  static Color getExpireColor(String shamsiDate) {
    final days = getRemainingDays(shamsiDate);
    if (shamsiDate.isEmpty) return Colors.grey;
    if (days < 0) return Colors.red;
    if (days <= 7) return Colors.orange;
    if (days <= 30) return Colors.amber;
    return Colors.green;
  }

  static String formatShamsiDate(String shamsiDate) {
    if (shamsiDate.isEmpty) return 'ثبت نشده';
    try {
      final parts = shamsiDate.split('-');
      if (parts.length != 3) return shamsiDate;
      return '${parts[0]}/${parts[1]}/${parts[2]}';
    } catch (e) {
      return shamsiDate;
    }
  }
}

// class ImagePickerWithUpload extends StatefulWidget {
//   final String? initialImageUrl;
//   final Function(String) onImageUploaded;
//   final Function()? onImageDeleted;
//   final double? width;
//   final double? height;
//   final BoxFit? fit;
//   final IconData? placeHolderIcon;
//   final String? uploadFolder;
//
//   const ImagePickerWithUpload({
//     super.key,
//     this.initialImageUrl,
//     required this.onImageUploaded,
//     this.onImageDeleted,
//     this.width,
//     this.height,
//     this.fit,
//     this.placeHolderIcon,
//     this.uploadFolder = 'uploads',
//   });
//
//   @override
//   State<ImagePickerWithUpload> createState() => _ImagePickerWithUploadState();
// }
//
// class _ImagePickerWithUploadState extends State<ImagePickerWithUpload> {
//   String? _currentImageUrl;
//   bool _isUploading = false;
//   bool _isDeleting = false;
//
//   @override
//   void initState() {
//     super.initState();
//     print('🔄 ImagePickerWithUpload: initState called');
//     print('   📍 initialImageUrl: ${widget.initialImageUrl}');
//     _currentImageUrl = widget.initialImageUrl;
//   }
//
//   // ============================================================
//   // دریافت اطلاعات از SharedPreferences
//   // ============================================================
//   Future<Map<String, String>> _getArvanConfig() async {
//     print('📂 _getArvanConfig: Starting...');
//     try {
//       final config = {
//         'accessKey': SharedPrefManager.arvanAccessKey,
//         'secretKey': SharedPrefManager.arvanSecretKey,
//         'bucket': SharedPrefManager.arvanBucket,
//         'region': SharedPrefManager.arvanRegion,
//         'endpoint': SharedPrefManager.arvanEndpoint,
//         'serverUrl': 'https://arvan-upload.tmapp.ir',
//         'publicBaseUrl': SharedPrefManager.arvanPublicBaseUrl,
//         'profileId': SharedPrefManager.arvanProfileId,
//       };
//
//       print('📂 Config loaded:');
//       print(
//         '   🔑 accessKey: ${config['accessKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
//       );
//       print(
//         '   🔐 secretKey: ${config['secretKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
//       );
//       print('   📦 bucket: ${config['bucket']}');
//
//       return config;
//     } catch (e) {
//       print('❌ _getArvanConfig: Error - $e');
//       rethrow;
//     }
//   }
//
//   // ============================================================
//   // انتخاب و آپلود عکس - با dart:html
//   // ============================================================
//   Future<void> _pickAndUploadImage() async {
//     print('🖱️ _pickAndUploadImage: User clicked on image picker');
//     print('   📍 Current image URL: $_currentImageUrl');
//
//     try {
//       // ============================================================
//       // ۱. انتخاب فایل با dart:html
//       // ============================================================
//       print('📁 STEP 1: Opening HTML File Input...');
//
//       final input = html.FileUploadInputElement()..accept = 'image/*';
//       input.click();
//
//       await input.onChange.first;
//       final files = input.files;
//
//       if (files == null || files.isEmpty) {
//         print('❌ User cancelled file selection');
//         return;
//       }
//
//       final file = files.first;
//       final reader = html.FileReader();
//       reader.readAsArrayBuffer(file);
//       await reader.onLoad.first;
//
//       final bytes = Uint8List.fromList(reader.result as List<int>);
//       final fileName = file.name;
//       final mimeType = file.type.isNotEmpty
//           ? file.type
//           : _getMimeType(fileName);
//
//       print('✅ File selected:');
//       print('   📄 File name: $fileName');
//       print('   📊 Size: ${bytes.length} bytes');
//       print('   🏷️ Mime type: $mimeType');
//
//       if (bytes.isEmpty) {
//         print('❌ ERROR: File bytes is empty!');
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('❌ خطا در خواندن فایل'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//         return;
//       }
//
//       if (mounted) {
//         setState(() {
//           _isUploading = true;
//         });
//         print('🔄 setState: _isUploading = true');
//       }
//
//       // ============================================================
//       // ۲. دریافت تنظیمات Arvan
//       // ============================================================
//       print('📂 STEP 2: Getting Arvan config...');
//       final config = await _getArvanConfig();
//
//       // ============================================================
//       // ۳. بررسی تنظیمات Arvan
//       // ============================================================
//       print('🔍 STEP 3: Validating Arvan config...');
//       if (config['accessKey']!.isEmpty || config['secretKey']!.isEmpty) {
//         print('❌ ERROR: Arvan config is incomplete!');
//         if (mounted) {
//           setState(() {
//             _isUploading = false;
//           });
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text(
//                 '⚠️ لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید',
//               ),
//               backgroundColor: Colors.orange,
//             ),
//           );
//         }
//         return;
//       }
//       print('✅ Arvan config is valid');
//
//       // ============================================================
//       // ۴. آپلود به Arvan
//       // ============================================================
//       print('📤 STEP 4: Uploading to Arvan...');
//       final resultUpload = await _uploadToArvan(
//         bytes: bytes,
//         fileName: fileName,
//         mimeType: mimeType,
//         config: config,
//       );
//
//       if (resultUpload != null) {
//         print('✅ Upload successful!');
//         print('   🌐 Public URL: ${resultUpload['publicUrl']}');
//
//         if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
//           print('🗑️ Deleting old image: $_currentImageUrl');
//           await _deleteOldImage(_currentImageUrl!, config);
//         }
//
//         if (mounted) {
//           setState(() {
//             _currentImageUrl = resultUpload['publicUrl'];
//             _isUploading = false;
//           });
//           print('🔄 setState: _currentImageUrl updated');
//         }
//
//         widget.onImageUploaded(resultUpload['publicUrl']);
//
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('✅ تصویر با موفقیت آپلود شد'),
//               backgroundColor: Colors.green,
//             ),
//           );
//         }
//       } else {
//         print('❌ Upload failed - resultUpload is null');
//         if (mounted) {
//           setState(() {
//             _isUploading = false;
//           });
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('❌ خطا در آپلود تصویر'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     } catch (e, stackTrace) {
//       print('❌❌❌ CRITICAL ERROR in _pickAndUploadImage:');
//       print('   Error: $e');
//       print('   StackTrace: $stackTrace');
//
//       if (mounted) {
//         setState(() {
//           _isUploading = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               '❌ خطا: ${e.toString().replaceFirst('Exception: ', '')}',
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
//
//   // ============================================================
//   // آپلود به Arvan Storage
//   // ============================================================
//   Future<Map<String, dynamic>?> _uploadToArvan({
//     required Uint8List bytes,
//     required String fileName,
//     required String mimeType,
//     required Map<String, String> config,
//   }) async {
//     print('📤 _uploadToArvan: Starting upload process');
//     print('   📄 File: $fileName');
//     print('   📊 Size: ${bytes.length} bytes');
//
//     try {
//       final dio = Dio(
//         BaseOptions(
//           connectTimeout: const Duration(seconds: 60),
//           receiveTimeout: const Duration(seconds: 60),
//         ),
//       );
//
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
//       final finalFileName = '$timestamp-$safeFileName';
//
//       print('📤 Getting upload URL...');
//       final response = await dio.post(
//         '${config['serverUrl']}/api/get-upload-url',
//         data: {
//           'fileName': finalFileName,
//           'mimeType': mimeType,
//           'accessKey': config['accessKey'],
//           'secretKey': config['secretKey'],
//           'bucket': config['bucket'],
//           'region': config['region'],
//           'endpoint': config['endpoint'],
//           'publicBaseUrl': config['publicBaseUrl'],
//         },
//       );
//
//       if (response.statusCode != 200 || response.data['ok'] != true) {
//         print('❌ Error getting upload URL: ${response.data}');
//         return null;
//       }
//
//       final uploadUrl = response.data['data']['uploadUrl'];
//       final publicUrl = response.data['data']['publicUrl'];
//
//       print('📤 Uploading file to Arvan...');
//       final uploadDio = Dio(
//         BaseOptions(
//           headers: {'Content-Type': mimeType, 'x-amz-acl': 'public-read'},
//           responseType: ResponseType.plain,
//           connectTimeout: const Duration(minutes: 5),
//           receiveTimeout: const Duration(minutes: 5),
//           validateStatus: (status) => status! < 500,
//         ),
//       );
//
//       final uploadResponse = await uploadDio.put(uploadUrl, data: bytes);
//
//       if (uploadResponse.statusCode == 200) {
//         print('✅ Upload successful!');
//         return {'publicUrl': publicUrl, 'key': response.data['data']['key']};
//       }
//       print('❌ Upload failed with status: ${uploadResponse.statusCode}');
//       return null;
//     } catch (e) {
//       print('❌ Upload error: $e');
//       return null;
//     }
//   }
//
//   // ============================================================
//   // حذف عکس قدیمی
//   // ============================================================
//   Future<void> _deleteOldImage(
//       String imageUrl,
//       Map<String, String> config,
//       ) async {
//     print('🗑️ _deleteOldImage: $imageUrl');
//     try {
//       final uri = Uri.parse(imageUrl);
//       final path = uri.path;
//       final key = path.startsWith('/') ? path.substring(1) : path;
//
//       final dio = Dio(
//         BaseOptions(
//           connectTimeout: const Duration(seconds: 30),
//           receiveTimeout: const Duration(seconds: 30),
//         ),
//       );
//
//       await dio.delete(
//         '${config['serverUrl']}/api/delete-file',
//         data: {
//           'accessKey': config['accessKey'],
//           'secretKey': config['secretKey'],
//           'bucket': config['bucket'],
//           'region': config['region'],
//           'endpoint': config['endpoint'],
//           'objectKey': key,
//         },
//       );
//
//       print('✅ Old image deleted: $key');
//     } catch (e) {
//       print('❌ Error deleting old image: $e');
//     }
//   }
//
//   // ============================================================
//   // حذف عکس فعلی
//   // ============================================================
//   Future<void> _deleteCurrentImage() async {
//     if (_currentImageUrl == null || _currentImageUrl!.isEmpty) return;
//
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('حذف تصویر'),
//         content: const Text('آیا از حذف این تصویر مطمئن هستید؟'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('لغو'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(foregroundColor: Colors.red),
//             child: const Text('حذف'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     if (mounted) {
//       setState(() {
//         _isDeleting = true;
//       });
//     }
//
//     try {
//       final config = await _getArvanConfig();
//       await _deleteOldImage(_currentImageUrl!, config);
//
//       if (mounted) {
//         setState(() {
//           _currentImageUrl = null;
//           _isDeleting = false;
//         });
//       }
//
//       widget.onImageUploaded('');
//       if (widget.onImageDeleted != null) {
//         widget.onImageDeleted!();
//       }
//
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('✅ تصویر با موفقیت حذف شد'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isDeleting = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('❌ خطا در حذف: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
//
//   // ============================================================
//   // تشخیص Mime Type
//   // ============================================================
//   String _getMimeType(String fileName) {
//     final extension = fileName.split('.').last.toLowerCase();
//     switch (extension) {
//       case 'jpg':
//       case 'jpeg':
//         return 'image/jpeg';
//       case 'png':
//         return 'image/png';
//       case 'gif':
//         return 'image/gif';
//       case 'webp':
//         return 'image/webp';
//       case 'svg':
//         return 'image/svg+xml';
//       default:
//         return 'application/octet-stream';
//     }
//   }
//
//   // ============================================================
//   // Build
//   // ============================================================
//   @override
//   Widget build(BuildContext context) {
//     final hasImage = _currentImageUrl != null && _currentImageUrl!.isNotEmpty;
//
//     return GestureDetector(
//       onTap: _pickAndUploadImage,
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           Container(
//             width: widget.width ?? 120,
//             height: widget.height ?? 120,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: hasImage ? Colors.green : Colors.grey.shade300,
//                 width: hasImage ? 3 : 1,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.grey.withOpacity(0.1),
//                   spreadRadius: 2,
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: hasImage
//                 ? ClipRRect(
//               borderRadius: BorderRadius.circular(12),
//               child: Image.network(
//                 _currentImageUrl!,
//                 width: widget.width,
//                 height: widget.height,
//                 fit: widget.fit ?? BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) {
//                   return _buildPlaceholder();
//                 },
//               ),
//             )
//                 : _buildPlaceholder(),
//           ),
//           if (_isUploading || _isDeleting)
//             Container(
//               width: widget.width ?? 120,
//               height: widget.height ?? 120,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(12),
//                 color: Colors.black.withOpacity(0.5),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const CircularProgressIndicator(color: Colors.white),
//                   const SizedBox(height: 8),
//                   Text(
//                     _isUploading ? 'در حال آپلود...' : 'در حال حذف...',
//                     style: const TextStyle(color: Colors.white, fontSize: 12),
//                   ),
//                 ],
//               ),
//             ),
//           if (hasImage && !_isUploading && !_isDeleting)
//             Positioned(
//               top: 4,
//               right: 4,
//               child: CircleAvatar(
//                 radius: 16,
//                 backgroundColor: Colors.red.shade100,
//                 child: IconButton(
//                   icon: Icon(
//                     Typicons.cancel_circled,
//                     size: 16,
//                     color: Colors.red.shade700,
//                   ),
//                   onPressed: _deleteCurrentImage,
//                   padding: EdgeInsets.zero,
//                   constraints: const BoxConstraints(),
//                 ),
//               ),
//             ),
//           if (!_isUploading && !_isDeleting)
//             Positioned(
//               bottom: 4,
//               right: 4,
//               child: CircleAvatar(
//                 radius: 18,
//                 backgroundColor: Colors.blue.shade600,
//                 child: Icon(Typicons.camera, size: 18, color: Colors.white),
//               ),
//             ),
//           if (!hasImage && !_isUploading && !_isDeleting)
//             Positioned(
//               bottom: 8,
//               child: Text(
//                 'برای انتخاب کلیک کنید',
//                 style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // Placeholder
//   // ============================================================
//   Widget _buildPlaceholder() {
//     return Container(
//       width: widget.width ?? 120,
//       height: widget.height ?? 120,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.grey.shade100,
//       ),
//       child: Icon(
//         widget.placeHolderIcon ?? Typicons.picture,
//         size: 50,
//         color: Colors.grey.shade400,
//       ),
//     );
//   }
// }

class ImagePickerWithUploadAppwrite extends StatefulWidget {
  final String? initialImageUrl;
  final Function(String) onImageUploaded;
  final Function()? onImageDeleted;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final IconData? placeHolderIcon;
  final String? uploadFolder;

  const ImagePickerWithUploadAppwrite({
    super.key,
    this.initialImageUrl,
    required this.onImageUploaded,
    this.onImageDeleted,
    this.width,
    this.height,
    this.fit,
    this.placeHolderIcon,
    this.uploadFolder = 'profile_images',
  });

  @override
  State<ImagePickerWithUploadAppwrite> createState() =>
      _ImagePickerWithUploadAppwriteState();
}

class _ImagePickerWithUploadAppwriteState
    extends State<ImagePickerWithUploadAppwrite> {
  String? _currentImageUrl;
  bool _isUploading = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _currentImageUrl = widget.initialImageUrl;
  }

  // ============================================================
  // انتخاب و آپلود عکس به Appwrite Storage
  // ============================================================
  Future<void> _pickAndUploadImage() async {
    try {
      // انتخاب فایل (فقط JPG و PNG)
      final input = html.FileUploadInputElement()
        ..accept = 'image/jpeg,image/png';
      input.click();

      await input.onChange.first;
      final files = input.files;

      if (files == null || files.isEmpty) return;

      final file = files.first;

      // بررسی فرمت
      final String fileType = file.type.toLowerCase();
      final String fileName = file.name.toLowerCase();

      final bool isValidFormat =
          fileType.contains('jpeg') ||
          fileType.contains('jpg') ||
          fileType.contains('png') ||
          fileName.endsWith('.jpg') ||
          fileName.endsWith('.jpeg') ||
          fileName.endsWith('.png');

      if (!isValidFormat) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ فقط فرمت‌های JPG و PNG پشتیبانی می‌شوند'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      final bytes = Uint8List.fromList(reader.result as List<int>);
      final String finalFileName = file.name;
      final String mimeType = file.type.isNotEmpty
          ? file.type
          : _getMimeType(finalFileName);

      if (bytes.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در خواندن فایل'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) {
        setState(() {
          _isUploading = true;
        });
      }

      // ✅ آپلود به Appwrite Storage
      final result = await AppwriteService.uploadProfileImage(
        bytes: bytes,
        fileName: finalFileName,
        mimeType: mimeType,
      );

      if (result != null) {
        // حذف عکس قدیمی
        if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
          final oldFileId = AppwriteService.extractFileIdFromUrl(
            _currentImageUrl!,
          );
          if (oldFileId != null) {
            await AppwriteService.deleteProfileImage(oldFileId);
          }
        }

        if (mounted) {
          setState(() {
            _currentImageUrl = result['fileUrl'];
            _isUploading = false;
          });
        }

        widget.onImageUploaded(result['fileUrl']);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ تصویر با موفقیت آپلود شد'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در آپلود تصویر'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ خطا: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ============================================================
  // حذف عکس
  // ============================================================
  Future<void> _deleteCurrentImage() async {
    if (_currentImageUrl == null || _currentImageUrl!.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تصویر'),
        content: const Text('آیا از حذف این تصویر مطمئن هستید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (mounted) {
      setState(() {
        _isDeleting = true;
      });
    }

    try {
      final fileId = AppwriteService.extractFileIdFromUrl(_currentImageUrl!);
      if (fileId != null) {
        await AppwriteService.deleteProfileImage(fileId);
      }

      if (mounted) {
        setState(() {
          _currentImageUrl = null;
          _isDeleting = false;
        });
      }

      widget.onImageUploaded('');
      if (widget.onImageDeleted != null) {
        widget.onImageDeleted!();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تصویر با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطا در حذف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'application/octet-stream';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _currentImageUrl != null && _currentImageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: _pickAndUploadImage,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.width ?? 120,
            height: widget.height ?? 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasImage ? Colors.green : Colors.grey.shade300,
                width: hasImage ? 3 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _currentImageUrl!,
                      width: widget.width,
                      height: widget.height,
                      fit: widget.fit ?? BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    ),
                  )
                : _buildPlaceholder(),
          ),
          if (_isUploading || _isDeleting)
            Container(
              width: widget.width ?? 120,
              height: widget.height ?? 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.black.withOpacity(0.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    _isUploading ? 'در حال آپلود...' : 'در حال حذف...',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          if (hasImage && !_isUploading && !_isDeleting)
            Positioned(
              top: 4,
              right: 4,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.red.shade100,
                child: IconButton(
                  icon: Icon(
                    Typicons.cancel_circled,
                    size: 20,
                    color: Colors.red.shade700,
                  ),
                  onPressed: _deleteCurrentImage,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          if (!_isUploading && !_isDeleting)
            Positioned(
              bottom: 4,
              right: 4,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.blue.shade600,
                child: Icon(Typicons.camera, size: 18, color: Colors.white),
              ),
            ),
          if (!hasImage && !_isUploading && !_isDeleting)
            Positioned(
              bottom: 8,
              child: Text(
                'برای انتخاب کلیک کنید',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: widget.width ?? 120,
      height: widget.height ?? 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
      ),
      child: Icon(
        widget.placeHolderIcon ?? Typicons.picture,
        size: 50,
        color: Colors.grey.shade400,
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['dummy'], '');
  });
  await SharedPrefManager.init(); // ✅ اول این اجرا بشه
  await AppwriteService.init();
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
      // ✅ بررسی وضعیت ورود و نمایش صفحه مناسب
      home:
          SharedPrefManager
              .isLoggedIn // ✅ استفاده از SharedPrefManager
          ? const MainScreen()
          : const AuthScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _checkAndLoadApiBucket();
  }

  Future<void> _checkAndLoadApiBucket() async {
    try {
      final userPageTypes = SharedPrefManager.userPageType;

      if (userPageTypes.contains('menu') ||
          userPageTypes.contains('portfolio')) {
        print('🔍 MainScreen: Checking api_bucket...');
        final apiBucket = await AppwriteService.loadAndSaveApiBucket(
          SharedPrefManager.userId,
        );
        if (apiBucket != null) {
          print('✅ MainScreen: api_bucket loaded');
        }
      }
    } catch (e) {
      print('❌ MainScreen: Error loading api_bucket: $e');
    }

    setState(() {
      _isInitialized = true;
    });
  }

  final List<Widget> _basePages = [
    const DashboardScreen(),
    const ProfileScreen(),
    const LinksScreen(),
  ];

  final Map<String, Widget> _typePageMap = {
    'menu': const MenuScreen(),
    'portfolio': const PortfolioScreen(),
    'reserve': const WorkingHoursScreen(),
  };

  final Map<String, BottomNavigationBarItem> _typeNavItemMap = {
    'menu': const BottomNavigationBarItem(
      icon: Icon(Typicons.menu),
      label: 'منو',
    ),
    'portfolio': const BottomNavigationBarItem(
      icon: Icon(Typicons.briefcase),
      label: 'نمونه کارها',
    ),
    'reserve': const BottomNavigationBarItem(
      icon: Icon(Typicons.clock),
      label: 'ساعات کاری',
    ),
  };

  List<Widget> get _allPages {
    final pages = List<Widget>.from(_basePages);
    final userPageTypes = SharedPrefManager.userPageType;

    for (final type in ['menu', 'portfolio', 'reserve']) {
      if (userPageTypes.contains(type) && _typePageMap.containsKey(type)) {
        pages.add(_typePageMap[type]!);
      }
    }
    return pages;
  }

  List<BottomNavigationBarItem> get _navItems {
    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(Typicons.box), label: 'داشبورد'),
      const BottomNavigationBarItem(
        icon: Icon(Typicons.user),
        label: 'پروفایل',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Typicons.link),
        label: 'لینک‌ها',
      ),
    ];

    final userPageTypes = SharedPrefManager.userPageType;

    for (final type in ['menu', 'portfolio', 'reserve']) {
      if (userPageTypes.contains(type) && _typeNavItemMap.containsKey(type)) {
        items.add(_typeNavItemMap[type]!);
      }
    }
    return items;
  }

  void changeTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = _allPages;
    final items = _navItems;

    if (_selectedIndex >= pages.length) {
      _selectedIndex = 0;
    }

    if (pages.length != items.length) {
      return Scaffold(
        body: pages[_selectedIndex.clamp(0, pages.length - 1)],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex.clamp(0, items.length - 1),
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue.shade700,
          unselectedItemColor: Colors.grey,
          items: items,
        ),
      );
    }

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue.shade700,
        unselectedItemColor: Colors.grey,
        items: items,
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLoading = false;
  bool _isLoginMode = true;
  bool _obscurePassword = true;
  bool _obscureLoginPassword = true;

  final TextEditingController _fullnameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _pathUrlController = TextEditingController();

  final TextEditingController _loginPathUrlController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _fullnameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pathUrlController.dispose();
    _loginPathUrlController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_fullnameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _pathUrlController.text.isEmpty) {
      _showSnackbar('خطا', 'لطفاً تمام فیلدها را پر کنید', isError: true);
      return;
    }

    final pathUrl = _pathUrlController.text.trim();
    final RegExp pathUrlRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!pathUrlRegex.hasMatch(pathUrl)) {
      _showSnackbar(
        'خطا',
        'path_url فقط می‌تواند شامل حروف انگلیسی، اعداد و زیرخط باشد',
        isError: true,
      );
      return;
    }

    if (pathUrl.length < 3) {
      _showSnackbar('خطا', 'path_url باید حداقل ۳ کاراکتر باشد', isError: true);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackbar('خطا', 'رمز عبور با تکرار آن مطابقت ندارد', isError: true);
      return;
    }

    if (_passwordController.text.length < 4) {
      _showSnackbar('خطا', 'رمز عبور باید حداقل ۴ کاراکتر باشد', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final bool exists = await AppwriteService.checkPathUrlExists(pathUrl);
      if (exists) {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', 'این path_url قبلاً ثبت شده است', isError: true);
        return;
      }

      final newUser = await AppwriteService.createUser(
        fullname: _fullnameController.text.trim(),
        phone: _phoneController.text.trim(),
        pass: _passwordController.text.trim(),
        pathUrl: pathUrl,
      );

      if (newUser != null) {
        await AppwriteService.saveUserSession(
          userId: newUser['id'] ?? '',
          email: _phoneController.text.trim(),
          fullName: _fullnameController.text.trim(),
          phone: _phoneController.text.trim(),
          pathUrl: newUser['path_url'] ?? '',
          documentId: newUser['document_id'] ?? '',
          pageType: ['profile'],
        );
        setState(() {
          _isLoading = false;
        });
        _clearControllers();
        _showSnackbar('موفقیت', 'ثبت‌نام با موفقیت انجام شد');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', 'ثبت‌نام ناموفق بود', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا در ثبت‌نام: $e', isError: true);
    }
  }

  Future<void> _login() async {
    if (_loginPathUrlController.text.isEmpty ||
        _loginPasswordController.text.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً path_url و رمز عبور را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = await AppwriteService.findUserByPathUrl(
        _loginPathUrlController.text.trim(),
      );

      if (user == null) {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', 'کاربر با این path_url یافت نشد', isError: true);
        return;
      }

      if (user['pass'] != _loginPasswordController.text.trim()) {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', 'رمز عبور اشتباه است', isError: true);
        return;
      }

      await AppwriteService.saveUserSession(
        userId: user['id'] ?? '',
        email: user['phone'] ?? '',
        fullName: user['fullname'] ?? '',
        phone: user['phone'] ?? '',
        pathUrl: user['path_url'] ?? '',
        documentId: user['document_id'] ?? '',
        brandName: user['brand_name'] ?? '',
        logoUrl: user['logo_url'] ?? '',
        bio: user['bio'] ?? '',
        domainUrl: user['domain_url'] ?? '',
        font: user['fonts']?.isNotEmpty == true ? user['fonts'][0] : 'vazir',
        pageType: user['page_type'] ?? [],
        visit: user['visit'] ?? 0,
        changeLogoColor: user['change_logo_color'] ?? false,
        saveContact: user['save_contact'] ?? false,
        viewPhoneNumber: user['view_phone_number'] ?? false,
        expireDate: user['expire_date'] ?? '',
      );

      final userPageTypes = SharedPrefManager.userPageType;
      if (userPageTypes.contains('menu') ||
          userPageTypes.contains('portfolio')) {
        await AppwriteService.loadAndSaveApiBucket(SharedPrefManager.userId);
      }

      setState(() {
        _isLoading = false;
      });
      _clearControllers();
      _showSnackbar('موفقیت', 'ورود با موفقیت انجام شد');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا در ورود: $e', isError: true);
    }
  }

  void _clearControllers() {
    _fullnameController.clear();
    _phoneController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    _pathUrlController.clear();
    _loginPathUrlController.clear();
    _loginPasswordController.clear();
  }

  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      _clearControllers();
    });
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleLoginPasswordVisibility() {
    setState(() {
      _obscureLoginPassword = !_obscureLoginPassword;
    });
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade700],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Typicons.link, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  _isLoginMode ? 'ورود به حساب کاربری' : 'ثبت‌نام کاربری',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isLoginMode
                      ? 'با path_url و رمز عبور وارد شوید'
                      : 'با اطلاعات خود ثبت‌نام کنید',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                if (_isLoginMode) ...[
                  TextFormField(
                    controller: _loginPathUrlController,
                    decoration: const InputDecoration(
                      labelText: 'path_url',
                      prefixIcon: Icon(Typicons.link, color: Colors.blue),
                      border: OutlineInputBorder(),
                      hintText: 'مثال: mypage',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _loginPasswordController,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور',
                      prefixIcon: Icon(Typicons.lock, color: Colors.blue),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureLoginPassword
                              ? Typicons.eye
                              : Typicons.eye_outline,
                        ),
                        onPressed: _toggleLoginPasswordVisibility,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscureLoginPassword,
                    textInputAction: TextInputAction.done,
                  ),
                ],

                if (!_isLoginMode) ...[
                  TextFormField(
                    controller: _pathUrlController,
                    decoration: const InputDecoration(
                      labelText: 'path_url *',
                      prefixIcon: Icon(Typicons.link, color: Colors.blue),
                      border: OutlineInputBorder(),
                      hintText: 'فقط حروف انگلیسی، اعداد و زیرخط',
                      helperText: 'آدرس صفحه شما: tmlinks.ir/your_path',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Typicons.info, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'این آدرس منحصربه‌فرد شماست و قابل تغییر نیست',
                            style: TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _fullnameController,
                    decoration: const InputDecoration(
                      labelText: 'نام کامل *',
                      prefixIcon: Icon(Typicons.user, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'شماره تماس *',
                      prefixIcon: Icon(Typicons.headphones, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور *',
                      prefixIcon: Icon(Typicons.lock, color: Colors.blue),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Typicons.eye
                              : Typicons.eye_outline,
                        ),
                        onPressed: _togglePasswordVisibility,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: InputDecoration(
                      labelText: 'تکرار رمز عبور *',
                      prefixIcon: Icon(Typicons.lock_open, color: Colors.blue),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Typicons.eye
                              : Typicons.eye_outline,
                        ),
                        onPressed: _togglePasswordVisibility,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'رمز عبور باید حداقل ۴ کاراکتر باشد',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : (_isLoginMode ? _login : _register),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          _isLoginMode ? 'ورود' : 'ثبت‌نام',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isLoginMode
                          ? 'حساب کاربری ندارید؟'
                          : 'قبلاً ثبت‌نام کرده‌اید؟',
                    ),
                    TextButton(
                      onPressed: _isLoading ? null : _toggleMode,
                      child: Text(_isLoginMode ? 'ثبت‌نام' : 'ورود'),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ============================================================
  // متغیرهای QR Code
  // ============================================================
  String _qrImageUrl = '';
  String _qrData = '';
  bool _isLoading = false;
  String? _qrErrorMessage;
  bool _decoderReady = false;

  // ============================================================
  // متغیرهای تیکت
  // ============================================================
  List<Map<String, dynamic>> _tickets = [];
  bool _isLoadingTickets = false;

  // ============================================================
  // متغیرهای استیت تیکت
  // ============================================================
  Map<String, String> _ticketStates =
      {}; // type -> status: idle, pending, approved, rejected, active
  Map<String, bool> _ticketLoading = {}; // type -> isLoading

  @override
  void initState() {
    super.initState();
    _checkDecoder();
    _loadTickets();
    _loadTicketStates();
  }

  // ============================================================
  // بارگذاری استیت‌های تیکت (با همگام‌سازی page_type)
  // ============================================================
  // ============================================================
  // بارگذاری استیت‌های تیکت (با همگام‌سازی page_type)
  // ============================================================
  // ============================================================
  // بارگذاری استیت‌های تیکت
  // ============================================================
  Future<void> _loadTicketStates() async {
    try {
      final profileId = SharedPrefManager.userId;

      final user = await AppwriteService.findUserByPathUrl(
        SharedPrefManager.userPathUrl,
      );

      final tickets = await AppwriteService.getTickets(profileId);

      final Map<String, String> newStates = {};

      // ✅ ابتدا استیت‌های تیکت‌ها را تنظیم کن
      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        String status = ticket['status']?.toString() ?? 'pending';

        // اگر تیکت approved است و کاربر آن را دارد، به active تبدیل کن
        if (status == 'approved' && user != null) {
          final pageTypesRaw = user['page_type'] as List? ?? [];
          final List<String> pageTypes = pageTypesRaw
              .map((e) => e.toString())
              .toList();

          if (pageTypes.contains(type)) {
            status = 'active';
            // استیت را در دیتابیس هم آپدیت کن
            await AppwriteService.updateTicketStatus(
              documentId: ticket['id'],
              status: 'active',
            );
          }
        }

        newStates[type] = status;
        AppwriteService.setTicketState(profileId, type, status);
      }

      // ✅ سپس استیت‌های فعال از page_type را تنظیم کن
      if (user != null) {
        final pageTypesRaw = user['page_type'] as List? ?? [];
        final List<String> pageTypes = pageTypesRaw
            .map((e) => e.toString())
            .toList();

        for (final type in pageTypes) {
          newStates[type] = 'active';
          AppwriteService.setTicketState(profileId, type, 'active');
        }
      }

      // ✅ تنظیم استیت برای انواع دیگر
      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          if (userTypes.contains(type)) {
            newStates[type] = 'active';
          } else {
            newStates[type] = 'idle';
          }
        }
      }

      setState(() {
        _tickets = tickets;
        _ticketStates = newStates;
        _ticketLoading = {};
        _isLoadingTickets = false;
      });

      print('📌 Ticket states loaded: $_ticketStates');
    } catch (e) {
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error loading ticket states: $e');
    }
  }

  // ============================================================
  // تست Decoder
  // ============================================================
  void _checkDecoder() {
    try {
      final test = js.context.callMethod('testQrDecoder');
      print('🧪 تست Decoder: $test');
      if (test != null && test.toString().contains('ready')) {
        setState(() {
          _decoderReady = true;
        });
      }
    } catch (e) {
      print('❌ Decoder در دسترس نیست: $e');
      setState(() {
        _decoderReady = false;
      });
    }
  }

  // ============================================================
  // بارگذاری تیکت‌ها
  // ============================================================
  Future<void> _loadTickets() async {
    setState(() {
      _isLoadingTickets = true;
    });

    try {
      final tickets = await AppwriteService.getTickets(
        SharedPrefManager.userId,
      );

      final Map<String, String> newStates = {};

      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        final status = ticket['status']?.toString() ?? 'pending';
        newStates[type] = status;
        AppwriteService.setTicketState(SharedPrefManager.userId, type, status);
      }

      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          if (userTypes.contains(type)) {
            newStates[type] = 'active';
          } else {
            newStates[type] = 'idle';
          }
        }
      }

      setState(() {
        _tickets = tickets;
        _ticketStates = newStates;
        _ticketLoading = {};
        _isLoadingTickets = false;
      });

      print('📌 Ticket states updated: $_ticketStates');
    } catch (e) {
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error loading tickets: $e');
    }
  }

  // ============================================================
  // متد ریفرش استیت‌ها
  // ============================================================
  // ============================================================
  // متد ریفرش استیت‌ها
  // ============================================================
  Future<void> _refreshTicketStates() async {
    setState(() {
      _isLoadingTickets = true;
    });

    try {
      final profileId = SharedPrefManager.userId;

      final tickets = await AppwriteService.getTickets(profileId);

      final user = await AppwriteService.findUserByPathUrl(
        SharedPrefManager.userPathUrl,
      );

      final Map<String, String> newStates = {};

      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        String status = ticket['status']?.toString() ?? 'pending';

        // ✅ اگر تیکت approved است و کاربر آن را دارد، به active تبدیل کن
        if (status == 'approved') {
          final pageTypesRaw = user?['page_type'] as List? ?? [];
          final List<String> pageTypes = pageTypesRaw
              .map((e) => e.toString())
              .toList();

          if (pageTypes.contains(type)) {
            status = 'active';
            // استیت را در دیتابیس هم آپدیت کن
            await AppwriteService.updateTicketStatus(
              documentId: ticket['id'],
              status: 'active',
            );
          }
        }

        newStates[type] = status;
        AppwriteService.setTicketState(profileId, type, status);
      }

      if (user != null) {
        final pageTypesRaw = user['page_type'] as List? ?? [];
        final List<String> pageTypes = pageTypesRaw
            .map((e) => e.toString())
            .toList();

        for (final type in pageTypes) {
          newStates[type] = 'active';
          AppwriteService.setTicketState(profileId, type, 'active');
        }
      }

      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          if (userTypes.contains(type)) {
            newStates[type] = 'active';
          } else {
            newStates[type] = 'idle';
          }
        }
      }

      setState(() {
        _tickets = tickets;
        _ticketStates = newStates;
        _ticketLoading = {};
        _isLoadingTickets = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ وضعیت درخواست‌ها به‌روزرسانی شد'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error refreshing ticket states: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در به‌روزرسانی: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // ثبت تیکت جدید (با نمایش متن تیکت در دیالوگ)
  // ============================================================
  // ============================================================
  // ثبت تیکت جدید یا به‌روزرسانی تیکت قبلی (برای rejected)
  // ============================================================
  Future<void> _createTicket(String requestedType) async {
    // ۱. بررسی استیت محلی
    final currentState = _ticketStates[requestedType] ?? 'idle';

    if (currentState == 'pending') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⏳ درخواست شما در حال بررسی است...'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (currentState == 'active' || currentState == 'approved') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ این بخش قبلاً فعال شده است'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // ۲. بررسی اینکه کاربر قبلاً این type را دارد
    final userTypes = SharedPrefManager.userPageType;
    if (userTypes.contains(requestedType)) {
      setState(() {
        _ticketStates[requestedType] = 'active';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ این بخش قبلاً فعال شده است'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // ۳. بررسی تیکت تکراری در دیتابیس
    final existingTicket = await AppwriteService.getTicketStatus(
      SharedPrefManager.userId,
      requestedType,
    );

    // ✅ اگر تیکت rejected وجود دارد، آن را به pending برگردان
    if (existingTicket != null && existingTicket['status'] == 'rejected') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ثبت مجدد درخواست'),
          content: const Text(
            'شما قبلاً برای این بخش درخواست ثبت کرده‌اید که رد شده است.\n'
            'آیا می‌خواهید دوباره درخواست دهید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('لغو'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
              ),
              child: const Text('ثبت مجدد'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // ✅ به‌روزرسانی تیکت قبلی به pending
      setState(() {
        _isLoadingTickets = true;
        _ticketLoading[requestedType] = true;
        _ticketStates[requestedType] = 'pending';
      });

      try {
        final success = await AppwriteService.updateTicketStatus(
          documentId: existingTicket['id'],
          status: 'pending',
        );

        if (success) {
          // ✅ به‌روزرسانی لیست تیکت‌ها
          setState(() {
            final index = _tickets.indexWhere(
              (t) => t['id'] == existingTicket['id'],
            );
            if (index != -1) {
              _tickets[index]['status'] = 'pending';
            }
            _ticketStates[requestedType] = 'pending';
            _ticketLoading[requestedType] = false;
            _isLoadingTickets = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ درخواست شما مجدداً ثبت شد و در حال بررسی است'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          setState(() {
            _ticketStates[requestedType] = 'rejected';
            _ticketLoading[requestedType] = false;
            _isLoadingTickets = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در ثبت مجدد درخواست'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        setState(() {
          _ticketStates[requestedType] = 'rejected';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
        );
      }
      return;
    }

    // ۴. اگر تیکت pending وجود دارد
    if (existingTicket != null && existingTicket['status'] == 'pending') {
      setState(() {
        _ticketStates[requestedType] = 'pending';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⏳ درخواست شما قبلاً ثبت شده و در حال بررسی است'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final typeLabels = {
      'basic': 'بیسیک (دسترسی کامل به لینک‌ها و کارت‌ها)',
      'reserve': 'رزرو (ساعات کاری و نوبت‌ها)',
      'portfolio': 'نمونه کارها',
      'menu': 'منو',
    };

    // ساخت متن تیکت
    final ticketMessage =
        '''
درخواست فعال‌سازی ${typeLabels[requestedType] ?? requestedType}

نام کامل: ${SharedPrefManager.userFullName}
شماره تماس: ${SharedPrefManager.userPhone}
آدرس صفحه: tmlinks.ir/${SharedPrefManager.userPathUrl}

من درخواست دارم بخش ${typeLabels[requestedType] ?? requestedType} برای من فعال شود.
''';

    // ۵. دیالوگ تأیید با نمایش کامل متن تیکت
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ثبت درخواست جدید'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'آیا از ثبت درخواست برای فعال‌سازی زیر مطمئن هستید؟',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                typeLabels[requestedType] ?? requestedType,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              '📝 متن درخواست شما:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                ticketMessage,
                style: const TextStyle(fontSize: 13, height: 1.6),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'پس از تأیید ادمین، این بخش برای شما فعال خواهد شد.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
            ),
            child: const Text('ثبت درخواست'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // ۶. ثبت تیکت جدید
    setState(() {
      _isLoadingTickets = true;
      _ticketLoading[requestedType] = true;
      _ticketStates[requestedType] = 'pending';
    });

    try {
      final newTicket = await AppwriteService.createTicketWithState(
        profileId: SharedPrefManager.userId,
        fullname: SharedPrefManager.userFullName,
        phone: SharedPrefManager.userPhone,
        pathUrl: SharedPrefManager.userPathUrl,
        requestedType: requestedType,
        message: ticketMessage,
      );

      if (newTicket != null) {
        setState(() {
          _tickets.insert(0, newTicket);
          _ticketStates[requestedType] = 'pending';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ درخواست شما با موفقیت ثبت شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _ticketStates[requestedType] = 'idle';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ثبت درخواست'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _ticketStates[requestedType] = 'idle';
        _ticketLoading[requestedType] = false;
        _isLoadingTickets = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ============================================================
  // انتخاب عکس QR Code
  // ============================================================
  Future<void> _pickQRImage() async {
    try {
      print('📁 شروع انتخاب عکس...');
      final input = html.FileUploadInputElement()..accept = 'image/*';
      input.click();

      await input.onChange.first;
      final files = input.files;

      if (files == null || files.isEmpty) {
        print('❌ هیچ فایلی انتخاب نشد');
        return;
      }

      final file = files.first;
      print('📄 نام فایل: ${file.name}');
      print('📏 حجم: ${file.size} bytes');

      setState(() {
        _isLoading = true;
        _qrErrorMessage = null;
        _qrData = '';
      });

      final urlReader = html.FileReader();
      urlReader.readAsDataUrl(file);
      await urlReader.onLoad.first;

      setState(() {
        _qrImageUrl = urlReader.result as String;
      });
      print('✅ عکس نمایش داده شد');

      await _scanQRCodeLocal(file);

      setState(() {
        _isLoading = false;
      });
      print('🏁 فرآیند کامل شد');
    } catch (e) {
      print('❌ خطا: $e');
      setState(() {
        _isLoading = false;
        _qrErrorMessage = 'خطا در خواندن عکس: $e';
      });
    }
  }

  // ============================================================
  // اسکن QR Code با ZXing (آفلاین)
  // ============================================================
  Future<void> _scanQRCodeLocal(html.File file) async {
    try {
      print('🔍 شروع اسکن QR Code با ZXing (آفلاین)...');

      final jsCode = '''
      (function(file) {
        return window.decodeQrFromFile(file);
      })
    ''';

      final jsFunction = js.context.callMethod('eval', [jsCode]);
      final jsPromise = jsFunction.callMethod('call', [js.context, file]);

      final completer = Completer<String>();

      jsPromise.callMethod('then', [
        (value) {
          print('📝 مقدار: $value');
          if (value != null && value.toString().isNotEmpty) {
            completer.complete(value.toString());
          } else {
            completer.completeError('QR Code شناسایی نشد');
          }
        },
        (error) {
          print('❌ خطا: $error');
          completer.completeError(error.toString());
        },
      ]);

      final result = await completer.future;
      print('✅ QR Code خوانده شد: $result');
      setState(() {
        _qrData = result;
        _qrErrorMessage = null;
      });
    } catch (e) {
      print('❌ خطا در اسکن QR Code: $e');
      setState(() {
        _qrData = '';
        _qrErrorMessage = 'QR Code پیدا نشد یا تصویر نامعتبر است';
      });
    }
  }

  // ============================================================
  // کپی QR Data
  // ============================================================
  void _copyQRData() {
    if (_qrData.isEmpty) return;

    html.window.navigator.clipboard
        ?.writeText(_qrData)
        .then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ اطلاعات QR کد کپی شد'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        })
        .catchError((e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ خطا در کپی: $e'),
              backgroundColor: Colors.red,
            ),
          );
        });
  }

  // ============================================================
  // حذف QR Code
  // ============================================================
  void _clearQRData() {
    setState(() {
      _qrImageUrl = '';
      _qrData = '';
      _qrErrorMessage = null;
    });
  }

  // ============================================================
  // ویجت QR Code
  // ============================================================
  Widget _buildQRCodeSection() {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Typicons.code, color: Colors.purple, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'اسکن QR Code',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _decoderReady
                        ? Colors.green.shade100
                        : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _decoderReady ? '✅ آماده' : '⚠️ در حال بارگذاری...',
                    style: TextStyle(
                      fontSize: 11,
                      color: _decoderReady
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_qrImageUrl.isNotEmpty || _qrData.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Typicons.cancel_circled,
                      color: Colors.red,
                    ),
                    onPressed: _clearQRData,
                    tooltip: 'حذف QR Code',
                  ),
              ],
            ),
            const SizedBox(height: 12),

            GestureDetector(
              onTap: _pickQRImage,
              child: Container(
                width: double.infinity,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _qrImageUrl.isNotEmpty
                        ? Colors.green
                        : Colors.grey.shade300,
                    width: _qrImageUrl.isNotEmpty ? 3 : 1,
                  ),
                ),
                child: _qrImageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              _qrImageUrl,
                              width: double.infinity,
                              height: 90,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildQRPlaceholder();
                              },
                            ),
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade700,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Typicons.camera,
                                  color: Colors.white,
                                  size: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : _buildQRPlaceholder(),
              ),
            ),

            const SizedBox(height: 12),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                ),
              ),

            if (_qrErrorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.warning, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _qrErrorMessage!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),

            if (_qrData.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Typicons.info_outline, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'اطلاعات QR Code:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _copyQRData,
                    icon: const Icon(Typicons.doc, size: 16),
                    label: const Text('کپی'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SelectableText(
                  _qrData,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],

            if (_qrImageUrl.isEmpty && !_isLoading && _qrData.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: Center(
                  child: Text(
                    'برای انتخاب عکس QR Code کلیک کنید',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Typicons.code, size: 30, color: Colors.grey.shade400),
        Text(
          'انتخاب عکس QR Code',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // ============================================================
  // ویجت بخش تیکت‌ها
  // ============================================================
  Widget _buildTicketsSection() {
    final allTypes = ['basic', 'reserve', 'portfolio', 'menu'];
    final userTypes = SharedPrefManager.userPageType;
    final availableTypes = allTypes
        .where((type) => !userTypes.contains(type))
        .toList();
    // در بخش statusLabels و statusColors اضافه کنید
    final statusLabels = {
      'idle': '📌 قابل ثبت',
      'pending': '⏳ در حال بررسی',
      'approved': '✅ تأیید شد', // یا '✅ فعال شد'
      'rejected': '❌ رد شد',
      'active': '✅ فعال شد',
    };

    final statusColors = {
      'idle': Colors.grey,
      'pending': Colors.orange,
      'approved': Colors.green, // به جای آبی، سبز
      'rejected': Colors.red,
      'active': Colors.green,
    };
    final typeLabels = {
      'basic': 'بیسیک (دسترسی کامل)',
      'reserve': 'رزرو (ساعات کاری)',
      'portfolio': 'نمونه کارها',
      'menu': 'منو',
    };

    final typeIcons = {
      'basic': Typicons.box,
      'reserve': Typicons.clock,
      'portfolio': Typicons.briefcase,
      'menu': Typicons.menu,
    };

    final typeColors = {
      'basic': Colors.green,
      'reserve': Colors.orange,
      'portfolio': Colors.purple,
      'menu': Colors.blue,
    };

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // هدر با دکمه ریفرش
            Row(
              children: [
                const Icon(Typicons.ticket, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'درخواست فعال‌سازی',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Typicons.arrows_cw, size: 20),
                  onPressed: _refreshTicketStates,
                  tooltip: 'بررسی وضعیت درخواست‌ها',
                ),
                if (_tickets.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_tickets.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // ============================================================
            // بخش اول: درخواست‌های قبلی
            // ============================================================
            if (_tickets.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade700,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'درخواست‌های شما',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              ..._tickets.map((ticket) {
                final requestedType =
                    ticket['requested_type']?.toString() ?? '';
                final status = ticket['status']?.toString() ?? 'pending';
                final message = ticket['message']?.toString() ?? 'بدون متن';
                final createdAt = ticket['createdAt']?.toString() ?? '';
                final typeLabel = typeLabels[requestedType] ?? requestedType;
                final typeIcon = typeIcons[requestedType] ?? Typicons.info;
                final typeColor = typeColors[requestedType] ?? Colors.grey;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: status == 'pending'
                        ? Colors.orange.shade50
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          statusColors[status]?.withOpacity(0.2) ??
                          Colors.grey.shade200,
                      width: status == 'pending' ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Row(
                            children: [
                              Icon(typeIcon, color: typeColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  typeLabel,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Text(
                                  message,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColors[status]?.withOpacity(
                                        0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      statusLabels[status] ?? status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: statusColors[status],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Typicons.clock,
                                    size: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    createdAt,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('بستن'),
                            ),
                          ],
                        ),
                      );
                    },
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: statusColors[status]?.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(typeIcon, size: 22, color: typeColor),
                    ),
                    title: Text(
                      typeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColors[status]?.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            statusLabels[status] ?? status,
                            style: TextStyle(
                              fontSize: 10,
                              color: statusColors[status],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Typicons.right_open,
                      size: 20,
                      color: Colors.grey,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],

            // ============================================================
            // بخش دوم: بخش‌های قابل درخواست
            // ============================================================
            if (availableTypes.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.orange.shade700,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'بخش‌های قابل درخواست',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              ...availableTypes.map((type) {
                final state = _ticketStates[type] ?? 'idle';
                final isLoading = _ticketLoading[type] ?? false;
                final isPending = state == 'pending';
                final isActive = state == 'active' || state == 'approved';
                final isRejected = state == 'rejected';

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isPending
                        ? Colors.orange.shade50
                        : isActive
                        ? Colors.green.shade50
                        : isRejected
                        ? Colors.red.shade50
                        : typeColors[type]?.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPending
                          ? Colors.orange.shade300
                          : isActive
                          ? Colors.green.shade300
                          : isRejected
                          ? Colors.red.shade300
                          : typeColors[type]?.withOpacity(0.2) ??
                                Colors.grey.shade200,
                      width: isPending || isActive || isRejected ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isPending
                            ? Colors.orange.shade100
                            : isActive
                            ? Colors.green.shade100
                            : isRejected
                            ? Colors.red.shade100
                            : typeColors[type]?.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.orange,
                              ),
                            )
                          : Icon(
                              typeIcons[type] ?? Typicons.info,
                              size: 22,
                              color: isPending
                                  ? Colors.orange
                                  : isActive
                                  ? Colors.green
                                  : isRejected
                                  ? Colors.red
                                  : typeColors[type],
                            ),
                    ),
                    title: Text(
                      typeLabels[type] ?? type,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: isPending
                        ? const Text(
                            '⏳ در انتظار تأیید ادمین',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange,
                            ),
                          )
                        : isActive
                        ? const Text(
                            '✅ فعال شده',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : isRejected
                        ? const Text(
                            '❌ رد شده - می‌توانید مجدد ثبت کنید',
                            style: TextStyle(fontSize: 12, color: Colors.red),
                          )
                        : const Text(
                            'برای ثبت درخواست کلیک کنید',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                    trailing: isPending
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'در انتظار',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : isActive
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'فعال ✅',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : isRejected
                        ? ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () => _createTicket(type),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'ثبت مجدد',
                              style: TextStyle(fontSize: 12),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () => _createTicket(type),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: typeColors[type],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 16,
                                    width: 16,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'ثبت درخواست',
                                    style: TextStyle(fontSize: 12),
                                  ),
                          ),
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],

            if (availableTypes.isEmpty && _tickets.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.check_outline, color: Colors.green),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '✅ همه بخش‌ها فعال هستند!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (_isLoadingTickets)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final expireStatus = ExpireDateHelper.getExpireStatus(
      SharedPrefManager.userExpireDate,
    );
    final expireColor = ExpireDateHelper.getExpireColor(
      SharedPrefManager.userExpireDate,
    );
    final formattedDate = ExpireDateHelper.formatShamsiDate(
      SharedPrefManager.userExpireDate,
    );
    final remainingDays = ExpireDateHelper.getRemainingDays(
      SharedPrefManager.userExpireDate,
    );

    final hasDomain = SharedPrefManager.userDomainUrl.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('داشبورد'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw),
            onPressed: _refreshTicketStates,
            tooltip: 'بررسی وضعیت درخواست‌ها',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Typicons.box, size: 80, color: Colors.blue),
                const SizedBox(height: 16),
                Text(
                  'خوش آمدید ${SharedPrefManager.userFullName}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // ✅ دکمه‌های عملیات
                // در _DashboardScreenState، بخش Wrap دکمه‌ها رو به این شکل تغییر بده:
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    // ✅ دکمه جدید: مدیریت سئو پروفایل
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SeoProfileScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Typicons.flow_parallel, size: 18),
                      label: const Text(
                        'سئو پروفایل',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                    // ❌ دکمه پروفایل حذف شد
                    // ❌ دکمه لینک‌ها حذف شد
                    if (hasDomain)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ApiBucketScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Typicons.cloud, size: 18),
                        label: const Text(
                          'Arvan',
                          style: TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                  ],
                ),
                // Wrap(
                //   spacing: 8,
                //   runSpacing: 8,
                //   alignment: WrapAlignment.center,
                //   children: [
                //     ElevatedButton.icon(
                //       onPressed: () {
                //         final mainScreen = context
                //             .findAncestorStateOfType<_MainScreenState>();
                //         if (mainScreen != null) {
                //           mainScreen.changeTab(1);
                //         }
                //       },
                //       icon: const Icon(Typicons.user, size: 18),
                //       label: const Text(
                //         'پروفایل',
                //         style: TextStyle(fontSize: 12),
                //       ),
                //       style: ElevatedButton.styleFrom(
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 12,
                //           vertical: 8,
                //         ),
                //       ),
                //     ),
                //     ElevatedButton.icon(
                //       onPressed: () {
                //         final mainScreen = context
                //             .findAncestorStateOfType<_MainScreenState>();
                //         if (mainScreen != null) {
                //           mainScreen.changeTab(2);
                //         }
                //       },
                //       icon: const Icon(Typicons.link, size: 18),
                //       label: const Text(
                //         'لینک‌ها',
                //         style: TextStyle(fontSize: 12),
                //       ),
                //       style: ElevatedButton.styleFrom(
                //         backgroundColor: Colors.green,
                //         foregroundColor: Colors.white,
                //         padding: const EdgeInsets.symmetric(
                //           horizontal: 12,
                //           vertical: 8,
                //         ),
                //       ),
                //     ),
                //     if (hasDomain)
                //       ElevatedButton.icon(
                //         onPressed: () {
                //           Navigator.push(
                //             context,
                //             MaterialPageRoute(
                //               builder: (context) => const ApiBucketScreen(),
                //             ),
                //           );
                //         },
                //         icon: const Icon(Typicons.cloud, size: 18),
                //         label: const Text(
                //           'Arvan',
                //           style: TextStyle(fontSize: 12),
                //         ),
                //         style: ElevatedButton.styleFrom(
                //           backgroundColor: Colors.orange,
                //           foregroundColor: Colors.white,
                //           padding: const EdgeInsets.symmetric(
                //             horizontal: 12,
                //             vertical: 8,
                //           ),
                //         ),
                //       ),
                //   ],
                // ),
                const SizedBox(height: 16),
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        _buildDashInfo(
                          'path_url:',
                          SharedPrefManager.userPathUrl,
                        ),
                        const Divider(),
                        _buildDashInfo(
                          'بازدید:',
                          '${SharedPrefManager.userVisit}',
                        ),
                        const Divider(),
                        Row(
                          children: [
                            const SizedBox(
                              width: 70,
                              child: Text(
                                'انقضا:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formattedDate,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: expireColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: expireColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      expireStatus,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: expireColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        _buildDashInfo('نام:', SharedPrefManager.userFullName),
                        _buildDashInfo(
                          'برند:',
                          SharedPrefManager.userBrandName,
                        ),
                        _buildDashInfo('شماره:', SharedPrefManager.userPhone),
                        if (hasDomain) ...[
                          const Divider(),
                          _buildDashInfo(
                            'دامنه:',
                            SharedPrefManager.userDomainUrl,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // ✅ بخش QR Code
                _buildQRCodeSection(),

                // ✅ بخش تیکت‌ها
                _buildTicketsSection(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class LinksScreen extends StatefulWidget {
  const LinksScreen({super.key});

  @override
  State<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends State<LinksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  void _showCreateBankCardBottomSheet(Map<String, dynamic> bank) {
    final existingCount = _bankCards
        .where((card) => card['icon_url'] == bank['icon_url'])
        .length;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    bank['icon_url'] ?? '',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.amber.shade100,
                        child: const Icon(
                          Typicons.credit_card,
                          size: 30,
                          color: Colors.amber,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: Text(
              bank['name_fa'] ?? 'افزودن کارت بانکی',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: CreateBankCardForm(
                      bank: bank,
                      existingCount: existingCount,
                      initialFullname: SharedPrefManager.userFullName,
                      onSave:
                          ({
                            required String cardNumber,
                            required String shabaNumber,
                            required String fullname,
                          }) async {
                            await _createBankCard(
                              profileId: SharedPrefManager.userId,
                              cardNumber: cardNumber,
                              shabaNumber: shabaNumber,
                              iconUrl: bank['icon_url'] ?? '',
                              nameFa: bank['name_fa'] ?? '',
                              fullname: fullname,
                            );
                          },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  void _showEditBankCardBottomSheet(Map<String, dynamic> card) {
    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    card['icon_url'] ?? '',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.amber.shade100,
                        child: const Icon(
                          Typicons.credit_card,
                          size: 30,
                          color: Colors.amber,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: Text(
              card['name_fa'] ?? 'ویرایش کارت بانکی',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: EditBankCardForm(
                      card: card,
                      onSave:
                          ({
                            required String cardNumber,
                            required String shabaNumber,
                            required String fullname,
                          }) async {
                            await _updateBankCard(
                              documentId: card['id'],
                              cardNumber: cardNumber,
                              shabaNumber: shabaNumber,
                              fullname: fullname,
                            );
                          },
                      onDelete: () async {
                        await _deleteBankCard(card['id']);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  void _showCreateLinkBottomSheet(Map<String, dynamic> category) {
    final existingCount = _userLinks
        .where(
          (link) =>
              link['icon_url'] == category['icon_url'] &&
              link['type'] == category['type'],
        )
        .length;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    category['icon_url'] ?? '',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.blue.shade100,
                        child: const Icon(
                          Typicons.link,
                          size: 30,
                          color: Colors.blue,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: const Text(
              'ایجاد لینک جدید',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: CreateLinkForm(
                      category: category,
                      existingCount: existingCount,
                      typeLabel:
                          _typeLabels[category['type']] ?? category['type'],
                      checkArvanConfig: _checkArvanConfig,
                      onSave:
                          ({
                            required String nameFa,
                            required String linkUrl,
                            required String iconUrl,
                          }) async {
                            await _createLink(
                              profileId: SharedPrefManager.userId,
                              iconUrl: iconUrl,
                              nameFa: nameFa,
                              linkUrl: linkUrl,
                              type: category['type'] ?? '',
                            );
                          },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  void _showEditLinkBottomSheet(Map<String, dynamic> link) {
    final defaultCustomIcon = _categories.firstWhere(
      (cat) => cat['type'] == 'custom',
      orElse: () => {'icon_url': ''},
    );

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    link['icon_url'] ?? '',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.blue.shade100,
                        child: const Icon(
                          Typicons.link,
                          size: 30,
                          color: Colors.blue,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: const Text(
              'ویرایش لینک',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: EditLinkForm(
                      link: link,
                      defaultCustomIconUrl: defaultCustomIcon['icon_url'] ?? '',
                      checkArvanConfig: _checkArvanConfig,
                      onSave:
                          ({
                            required String nameFa,
                            required String linkUrl,
                            required String iconUrl,
                          }) async {
                            await _updateLinkWithImage(
                              documentId: link['id'],
                              nameFa: nameFa,
                              linkUrl: linkUrl,
                              iconUrl: iconUrl,
                            );
                          },
                      onDelete: () async {
                        await _deleteLink(link['id']);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // ============================================================
  // 📦 متدهای کمکی برای باتم‌شیت‌های ریسپانسیو
  // ============================================================
  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // 1️⃣ _showAddLinkBottomSheet - لیست دسته‌بندی‌ها
  void _showAddLinkBottomSheet() {
    final Map<String, List<Map<String, dynamic>>> groupedCategories = {};
    for (final category in _categories) {
      final type = category['type'] as String;
      if (type == 'card') continue;
      if (!groupedCategories.containsKey(type)) {
        groupedCategories[type] = [];
      }
      groupedCategories[type]!.add(category);
    }

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.link, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن لینک جدید',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        ..._types.where((t) => t != 'card').map((type) {
                          final categories = groupedCategories[type] ?? [];
                          if (categories.isEmpty)
                            return const SizedBox.shrink();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _typeIcons[type] ?? Typicons.link,
                                      size: 20,
                                      color: _typeColors[type] ?? Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _typeLabels[type] ?? type,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: categories.map((category) {
                                  final linkCount = _userLinks
                                      .where(
                                        (link) =>
                                            link['icon_url'] ==
                                                category['icon_url'] &&
                                            link['type'] == category['type'],
                                      )
                                      .length;

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.of(modalSheetContext).pop();
                                      _showCreateLinkBottomSheet(category);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: linkCount > 0
                                            ? Colors.blue.shade50
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                        border: linkCount > 0
                                            ? Border.all(
                                                color: Colors.blue.shade400,
                                              )
                                            : null,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            child: Image.network(
                                              category['icon_url'] ?? '',
                                              height: 24,
                                              width: 24,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Container(
                                                      height: 24,
                                                      width: 24,
                                                      color:
                                                          Colors.blue.shade100,
                                                      child: const Icon(
                                                        Typicons.link,
                                                        size: 16,
                                                        color: Colors.blue,
                                                      ),
                                                    );
                                                  },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            category['name_fa'] ?? '',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: linkCount > 0
                                                  ? Colors.blue.shade700
                                                  : Colors.grey.shade800,
                                              fontWeight: linkCount > 0
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                          if (linkCount > 0) ...[
                                            const SizedBox(width: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 1,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade100,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                '$linkCount',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.blue.shade700,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        }),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // // 2️⃣ _showCreateBankCardBottomSheet - فرم کارت بانکی
  //   void _showCreateBankCardBottomSheet(Map<String, dynamic> bank) {
  //     final TextEditingController cardNumberController = TextEditingController();
  //     final TextEditingController shabaController = TextEditingController();
  //     final TextEditingController fullnameController = TextEditingController(
  //       text: SharedPrefManager.userFullName,
  //     );
  //
  //     final existingCount = _bankCards
  //         .where((card) => card['icon_url'] == bank['icon_url'])
  //         .length;
  //
  //     WoltModalSheet.show<void>(
  //       context: context,
  //       modalTypeBuilder: (context) {
  //         final width = MediaQuery.sizeOf(context).width;
  //         if (width < 524) {
  //           return const WoltBottomSheetType().copyWith(
  //             showDragHandle: true,
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //             ),
  //           );
  //         } else {
  //           return const WoltDialogType().copyWith(
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.all(Radius.circular(28)),
  //             ),
  //           );
  //         }
  //       },
  //       pageListBuilder: (modalSheetContext) {
  //         return [
  //           SliverWoltModalSheetPage(
  //             resizeToAvoidBottomInset: true,
  //             heroImage: Container(
  //               height: 80,
  //               decoration: BoxDecoration(
  //                 color: Colors.amber.shade50,
  //                 borderRadius: const BorderRadius.vertical(
  //                   top: Radius.circular(24),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: ClipRRect(
  //                   borderRadius: BorderRadius.circular(12),
  //                   child: Image.network(
  //                     bank['icon_url'] ?? '',
  //                     height: 48,
  //                     width: 48,
  //                     fit: BoxFit.cover,
  //                     errorBuilder: (context, error, stackTrace) {
  //                       return Container(
  //                         height: 48,
  //                         width: 48,
  //                         color: Colors.amber.shade100,
  //                         child: const Icon(
  //                           Typicons.credit_card,
  //                           size: 30,
  //                           color: Colors.amber,
  //                         ),
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             pageTitle: Text(
  //               bank['name_fa'] ?? 'افزودن کارت بانکی',
  //               style: const TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             trailingNavBarWidget: IconButton(
  //               icon: const Icon(Icons.close, color: Colors.grey),
  //               onPressed: () => Navigator.of(modalSheetContext).pop(),
  //             ),
  //             mainContentSliversBuilder: (context) {
  //               return [
  //                 SliverPadding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 24),
  //                   sliver: SliverToBoxAdapter(
  //                     child: Column(
  //                       mainAxisSize: MainAxisSize.min,
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         const SizedBox(height: 8),
  //                         if (existingCount > 0)
  //                           Padding(
  //                             padding: const EdgeInsets.only(bottom: 8),
  //                             child: Center(
  //                               child: Text(
  //                                 'تعداد کارت‌های این بانک: $existingCount',
  //                                 style: TextStyle(
  //                                   fontSize: 12,
  //                                   color: Colors.grey.shade500,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         TextField(
  //                           controller: cardNumberController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'شماره کارت',
  //                             prefixIcon: Icon(
  //                               Typicons.credit_card,
  //                               color: Colors.amber,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                             hintText: 'مثال: 6104-3386-8921-2872',
  //                           ),
  //                           keyboardType: TextInputType.number,
  //                         ),
  //                         const SizedBox(height: 12),
  //                         TextField(
  //                           controller: shabaController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'شماره شبا',
  //                             prefixIcon: Icon(
  //                               Typicons.vcard,
  //                               color: Colors.amber,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                             hintText: 'مثال: IR160120010000005060632627',
  //                           ),
  //                         ),
  //                         const SizedBox(height: 12),
  //                         TextField(
  //                           controller: fullnameController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'نام کامل',
  //                             prefixIcon: Icon(
  //                               Typicons.user,
  //                               color: Colors.amber,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                             hintText: 'مثال: میلاد حیدرلو',
  //                           ),
  //                         ),
  //                         const SizedBox(height: 16),
  //                         SizedBox(
  //                           width: double.infinity,
  //                           height: 56,
  //                           child: ElevatedButton(
  //                             onPressed: () async {
  //                               final cardNumber = cardNumberController.text.trim();
  //                               final shaba = shabaController.text.trim();
  //                               final fullname = fullnameController.text.trim();
  //
  //                               if (cardNumber.isEmpty) {
  //                                 _showSnackbar('خطا', 'لطفاً شماره کارت را وارد کنید', isError: true);
  //                                 return;
  //                               }
  //                               if (shaba.isEmpty) {
  //                                 _showSnackbar('خطا', 'لطفاً شماره شبا را وارد کنید', isError: true);
  //                                 return;
  //                               }
  //                               if (fullname.isEmpty) {
  //                                 _showSnackbar('خطا', 'لطفاً نام کامل را وارد کنید', isError: true);
  //                                 return;
  //                               }
  //
  //                               Navigator.of(modalSheetContext).pop();
  //                               await _createBankCard(
  //                                 profileId: SharedPrefManager.userId,
  //                                 cardNumber: cardNumber,
  //                                 shabaNumber: shaba,
  //                                 iconUrl: bank['icon_url'] ?? '',
  //                                 nameFa: bank['name_fa'] ?? '',
  //                                 fullname: fullname,
  //                               );
  //                             },
  //                             style: ElevatedButton.styleFrom(
  //                               backgroundColor: Colors.amber,
  //                               foregroundColor: Colors.white,
  //                               shape: RoundedRectangleBorder(
  //                                 borderRadius: BorderRadius.circular(12),
  //                               ),
  //                             ),
  //                             child: const Text(
  //                               'افزودن کارت',
  //                               style: TextStyle(fontSize: 16),
  //                             ),
  //                           ),
  //                         ),
  //                         const SizedBox(height: 24),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //               ];
  //             },
  //           ),
  //         ];
  //       },
  //     );
  //   }
  //
  // // 3️⃣ _showEditBankCardBottomSheet - ویرایش کارت بانکی
  //   void _showEditBankCardBottomSheet(Map<String, dynamic> card) {
  //     final TextEditingController cardNumberController = TextEditingController(
  //       text: card['card_number'] ?? '',
  //     );
  //     final TextEditingController shabaController = TextEditingController(
  //       text: card['shaba_number'] ?? '',
  //     );
  //     final TextEditingController fullnameController = TextEditingController(
  //       text: card['fullname'] ?? '',
  //     );
  //
  //     WoltModalSheet.show<void>(
  //       context: context,
  //       modalTypeBuilder: (context) {
  //         final width = MediaQuery.sizeOf(context).width;
  //         if (width < 524) {
  //           return const WoltBottomSheetType().copyWith(
  //             showDragHandle: true,
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //             ),
  //           );
  //         } else {
  //           return const WoltDialogType().copyWith(
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.all(Radius.circular(28)),
  //             ),
  //           );
  //         }
  //       },
  //       pageListBuilder: (modalSheetContext) {
  //         return [
  //           SliverWoltModalSheetPage(
  //             resizeToAvoidBottomInset: true,
  //             heroImage: Container(
  //               height: 80,
  //               decoration: BoxDecoration(
  //                 color: Colors.amber.shade50,
  //                 borderRadius: const BorderRadius.vertical(
  //                   top: Radius.circular(24),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: ClipRRect(
  //                   borderRadius: BorderRadius.circular(12),
  //                   child: Image.network(
  //                     card['icon_url'] ?? '',
  //                     height: 48,
  //                     width: 48,
  //                     fit: BoxFit.cover,
  //                     errorBuilder: (context, error, stackTrace) {
  //                       return Container(
  //                         height: 48,
  //                         width: 48,
  //                         color: Colors.amber.shade100,
  //                         child: const Icon(
  //                           Typicons.credit_card,
  //                           size: 30,
  //                           color: Colors.amber,
  //                         ),
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             pageTitle: Text(
  //               card['name_fa'] ?? 'ویرایش کارت بانکی',
  //               style: const TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             trailingNavBarWidget: IconButton(
  //               icon: const Icon(Icons.close, color: Colors.grey),
  //               onPressed: () => Navigator.of(modalSheetContext).pop(),
  //             ),
  //             mainContentSliversBuilder: (context) {
  //               return [
  //                 SliverPadding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 24),
  //                   sliver: SliverToBoxAdapter(
  //                     child: Column(
  //                       mainAxisSize: MainAxisSize.min,
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         const SizedBox(height: 8),
  //                         TextField(
  //                           controller: cardNumberController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'شماره کارت',
  //                             prefixIcon: Icon(
  //                               Typicons.credit_card,
  //                               color: Colors.amber,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                           ),
  //                           keyboardType: TextInputType.number,
  //                         ),
  //                         const SizedBox(height: 12),
  //                         TextField(
  //                           controller: shabaController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'شماره شبا',
  //                             prefixIcon: Icon(
  //                               Typicons.vcard,
  //                               color: Colors.amber,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                           ),
  //                         ),
  //                         const SizedBox(height: 12),
  //                         TextField(
  //                           controller: fullnameController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'نام کامل',
  //                             prefixIcon: Icon(
  //                               Typicons.user,
  //                               color: Colors.amber,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                           ),
  //                         ),
  //                         const SizedBox(height: 16),
  //                         Row(
  //                           children: [
  //                             Expanded(
  //                               child: ElevatedButton(
  //                                 onPressed: () async {
  //                                   final cardNumber = cardNumberController.text.trim();
  //                                   final shaba = shabaController.text.trim();
  //                                   final fullname = fullnameController.text.trim();
  //
  //                                   if (cardNumber.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً شماره کارت را وارد کنید', isError: true);
  //                                     return;
  //                                   }
  //
  //                                   Navigator.of(modalSheetContext).pop();
  //                                   await _updateBankCard(
  //                                     documentId: card['id'],
  //                                     cardNumber: cardNumber,
  //                                     shabaNumber: shaba,
  //                                     fullname: fullname,
  //                                   );
  //                                 },
  //                                 style: ElevatedButton.styleFrom(
  //                                   shape: RoundedRectangleBorder(
  //                                     borderRadius: BorderRadius.circular(12),
  //                                   ),
  //                                 ),
  //                                 child: const Text('ذخیره تغییرات'),
  //                               ),
  //                             ),
  //                             const SizedBox(width: 12),
  //                             Expanded(
  //                               child: ElevatedButton(
  //                                 onPressed: () async {
  //                                   Navigator.of(modalSheetContext).pop();
  //                                   await _deleteBankCard(card['id']);
  //                                 },
  //                                 style: ElevatedButton.styleFrom(
  //                                   backgroundColor: Colors.red,
  //                                   foregroundColor: Colors.white,
  //                                   shape: RoundedRectangleBorder(
  //                                     borderRadius: BorderRadius.circular(12),
  //                                   ),
  //                                 ),
  //                                 child: const Text('حذف'),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                         const SizedBox(height: 24),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //               ];
  //             },
  //           ),
  //         ];
  //       },
  //     );
  //   }

  // 4️⃣ _showAddBankCardBottomSheet - لیست بانک‌ها
  void _showAddBankCardBottomSheet() {
    if (_bankCategories.isEmpty) {
      _showSnackbar('⚠️', 'هیچ بانکی برای انتخاب وجود ندارد', isError: true);
      return;
    }

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(
                  Typicons.credit_card,
                  size: 48,
                  color: Colors.amber,
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'انتخاب بانک',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${_bankCategories.length} بانک موجود',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount = (constraints.maxWidth / 80)
                                .floor();
                            if (crossAxisCount < 2) crossAxisCount = 2;
                            if (crossAxisCount > 5) crossAxisCount = 5;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.75,
                                  ),
                              itemCount: _bankCategories.length,
                              itemBuilder: (context, index) {
                                final bank = _bankCategories[index];
                                final isAdded = _bankCards.any(
                                  (card) =>
                                      card['icon_url'] == bank['icon_url'],
                                );
                                final linkCount = _bankCards
                                    .where(
                                      (card) =>
                                          card['icon_url'] == bank['icon_url'],
                                    )
                                    .length;

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.of(modalSheetContext).pop();
                                    _showCreateBankCardBottomSheet(bank);
                                  },
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: isAdded
                                              ? Border.all(
                                                  color: Colors.green,
                                                  width: 3,
                                                )
                                              : Border.all(
                                                  color: Colors.grey.shade300,
                                                  width: 2,
                                                ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.withOpacity(
                                                0.2,
                                              ),
                                              spreadRadius: 2,
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: ClipOval(
                                          child: Image.network(
                                            bank['icon_url'] ?? '',
                                            height: 60,
                                            width: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Container(
                                                    height: 60,
                                                    width: 60,
                                                    color:
                                                        Colors.amber.shade100,
                                                    child: const Icon(
                                                      Typicons.credit_card,
                                                      size: 30,
                                                      color: Colors.amber,
                                                    ),
                                                  );
                                                },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        bank['name_fa'] ?? '',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: isAdded
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: isAdded
                                              ? Colors.green.shade700
                                              : Colors.grey.shade800,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (isAdded) ...[
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade100,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            '$linkCount',
                                            style: TextStyle(
                                              fontSize: 8,
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  //   void _showCreateLinkBottomSheet(Map<String, dynamic> category) {
  //     final TextEditingController nameController = TextEditingController(
  //       text: category['name_fa'] ?? '',
  //     );
  //     final TextEditingController linkController = TextEditingController();
  //
  //     String uploadedImageUrl = '';
  //     bool useCustomImage = false;
  //     final bool isCustom = category['type'] == 'custom';
  //     bool hasArvanConfig = false;
  //
  //     _checkArvanConfig().then((value) {
  //       hasArvanConfig = value;
  //     });
  //
  //     final existingCount = _userLinks
  //         .where(
  //           (link) =>
  //       link['icon_url'] == category['icon_url'] &&
  //           link['type'] == category['type'],
  //     )
  //         .length;
  //
  //     if (existingCount > 0) {
  //       nameController.text = '${category['name_fa']} ${existingCount + 1}';
  //     }
  //
  //     WoltModalSheet.show<void>(
  //       context: context,
  //       modalTypeBuilder: (context) {
  //         final width = MediaQuery.sizeOf(context).width;
  //         if (width < 524) {
  //           return const WoltBottomSheetType().copyWith(
  //             showDragHandle: true,
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //             ),
  //           );
  //         } else {
  //           return const WoltDialogType().copyWith(
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.all(Radius.circular(28)),
  //             ),
  //           );
  //         }
  //       },
  //       pageListBuilder: (modalSheetContext) {
  //         return [
  //           SliverWoltModalSheetPage(
  //             resizeToAvoidBottomInset: true,
  //             heroImage: Container(
  //               height: 80,
  //               decoration: BoxDecoration(
  //                 color: Colors.blue.shade50,
  //                 borderRadius: const BorderRadius.vertical(
  //                   top: Radius.circular(24),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: ClipRRect(
  //                   borderRadius: BorderRadius.circular(12),
  //                   child: Image.network(
  //                     useCustomImage && uploadedImageUrl.isNotEmpty
  //                         ? uploadedImageUrl
  //                         : (category['icon_url'] ?? ''),
  //                     height: 48,
  //                     width: 48,
  //                     fit: BoxFit.cover,
  //                     errorBuilder: (context, error, stackTrace) {
  //                       return Container(
  //                         height: 48,
  //                         width: 48,
  //                         color: Colors.blue.shade100,
  //                         child: const Icon(
  //                           Typicons.link,
  //                           size: 30,
  //                           color: Colors.blue,
  //                         ),
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             pageTitle: const Text(
  //               'ایجاد لینک جدید',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             trailingNavBarWidget: IconButton(
  //               icon: const Icon(Icons.close, color: Colors.grey),
  //               onPressed: () => Navigator.of(modalSheetContext).pop(),
  //             ),
  //             mainContentSliversBuilder: (context) {
  //               return [
  //                 SliverPadding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 24),
  //                   sliver: SliverToBoxAdapter(
  //                     child: StatefulBuilder(
  //                       builder: (context, setState) {
  //                         // ✅ اینجا StatefulBuilder
  //                         return Column(
  //                           mainAxisSize: MainAxisSize.min,
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             const SizedBox(height: 8),
  //                             Container(
  //                               padding: const EdgeInsets.all(8),
  //                               decoration: BoxDecoration(
  //                                 color: Colors.blue.shade50,
  //                                 borderRadius: BorderRadius.circular(8),
  //                               ),
  //                               child: Row(
  //                                 children: [
  //                                   const Icon(
  //                                     Typicons.info,
  //                                     size: 16,
  //                                     color: Colors.blue,
  //                                   ),
  //                                   const SizedBox(width: 8),
  //                                   Text(
  //                                     'تعداد لینک‌های ساخته شده: $existingCount',
  //                                     style: const TextStyle(
  //                                       fontSize: 12,
  //                                       color: Colors.blue,
  //                                     ),
  //                                   ),
  //                                 ],
  //                               ),
  //                             ),
  //                             const SizedBox(height: 12),
  //                             if (isCustom) ...[
  //                               Container(
  //                                 padding: const EdgeInsets.all(12),
  //                                 decoration: BoxDecoration(
  //                                   color: hasArvanConfig
  //                                       ? Colors.blue.shade50
  //                                       : Colors.grey.shade100,
  //                                   borderRadius: BorderRadius.circular(8),
  //                                   border: Border.all(
  //                                     color: hasArvanConfig
  //                                         ? Colors.blue.shade200
  //                                         : Colors.grey.shade300,
  //                                   ),
  //                                 ),
  //                                 child: Column(
  //                                   crossAxisAlignment: CrossAxisAlignment.start,
  //                                   children: [
  //                                     Row(
  //                                       children: [
  //                                         Icon(
  //                                           hasArvanConfig
  //                                               ? (useCustomImage
  //                                               ? Typicons.check_outline
  //                                               : Typicons.cancel_circled)
  //                                               : Typicons.warning,
  //                                           color: hasArvanConfig
  //                                               ? (useCustomImage
  //                                               ? Colors.green
  //                                               : Colors.grey)
  //                                               : Colors.orange,
  //                                         ),
  //                                         const SizedBox(width: 8),
  //                                         Expanded(
  //                                           child: Text(
  //                                             hasArvanConfig
  //                                                 ? 'آپلود عکس شخصی روی Arvan Cloud'
  //                                                 : '⚠️ تنظیمات Arvan یافت نشد',
  //                                             style: TextStyle(
  //                                               fontSize: 14,
  //                                               fontWeight: hasArvanConfig
  //                                                   ? (useCustomImage
  //                                                   ? FontWeight.bold
  //                                                   : FontWeight.normal)
  //                                                   : FontWeight.normal,
  //                                               color: hasArvanConfig
  //                                                   ? (useCustomImage
  //                                                   ? Colors.green.shade700
  //                                                   : Colors.grey.shade700)
  //                                                   : Colors.orange.shade700,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                       ],
  //                                     ),
  //                                     if (hasArvanConfig) ...[
  //                                       const SizedBox(height: 8),
  //                                       Row(
  //                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                                         children: [
  //                                           const Text(
  //                                             'فعال کردن آپلود عکس',
  //                                             style: TextStyle(fontSize: 13),
  //                                           ),
  //                                           Switch(
  //                                             value: useCustomImage,
  //                                             onChanged: (value) {
  //                                               setState(() {
  //                                                 useCustomImage = value;
  //                                                 if (!value) {
  //                                                   uploadedImageUrl = '';
  //                                                 }
  //                                               });
  //                                             },
  //                                             activeColor: Colors.green,
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ],
  //                                   ],
  //                                 ),
  //                               ),
  //                               const SizedBox(height: 12),
  //                               if (useCustomImage && hasArvanConfig) ...[
  //                                 Container(
  //                                   padding: const EdgeInsets.all(12),
  //                                   decoration: BoxDecoration(
  //                                     color: Colors.grey.shade50,
  //                                     borderRadius: BorderRadius.circular(8),
  //                                     border: Border.all(
  //                                       color: Colors.grey.shade300,
  //                                     ),
  //                                   ),
  //                                   child: Column(
  //                                     crossAxisAlignment: CrossAxisAlignment.start,
  //                                     children: [
  //                                       const Text(
  //                                         '🖼️ انتخاب عکس از دستگاه',
  //                                         style: TextStyle(
  //                                           fontWeight: FontWeight.bold,
  //                                           fontSize: 14,
  //                                         ),
  //                                       ),
  //                                       const SizedBox(height: 8),
  //                                       ImagePickerWithUpload(
  //                                         initialImageUrl: uploadedImageUrl.isNotEmpty
  //                                             ? uploadedImageUrl
  //                                             : null,
  //                                         onImageUploaded: (url) {
  //                                           setState(() {
  //                                             uploadedImageUrl = url;
  //                                           });
  //                                         },
  //                                         width: 120,
  //                                         height: 120,
  //                                         fit: BoxFit.cover,
  //                                         placeHolderIcon: Typicons.cloud,
  //                                         uploadFolder: 'custom_links',
  //                                       ),
  //                                       const SizedBox(height: 4),
  //                                       Text(
  //                                         'برای انتخاب یا آپلود عکس کلیک کنید',
  //                                         style: TextStyle(
  //                                           fontSize: 11,
  //                                           color: Colors.grey.shade600,
  //                                         ),
  //                                       ),
  //                                       if (uploadedImageUrl.isNotEmpty)
  //                                         Padding(
  //                                           padding: const EdgeInsets.only(top: 4),
  //                                           child: Text(
  //                                             '✅ عکس آپلود شد',
  //                                             style: TextStyle(
  //                                               fontSize: 12,
  //                                               color: Colors.green.shade700,
  //                                               fontWeight: FontWeight.bold,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                     ],
  //                                   ),
  //                                 ),
  //                                 const SizedBox(height: 12),
  //                               ],
  //                             ],
  //                             TextField(
  //                               controller: nameController,
  //                               decoration: const InputDecoration(
  //                                 labelText: 'نام فارسی',
  //                                 prefixIcon: Icon(
  //                                   Typicons.pencil,
  //                                   color: Colors.blue,
  //                                 ),
  //                                 border: OutlineInputBorder(),
  //                                 hintText: 'مثال: اینستاگرام من',
  //                               ),
  //                               autofocus: true,
  //                             ),
  //                             const SizedBox(height: 12),
  //                             TextField(
  //                               controller: linkController,
  //                               decoration: const InputDecoration(
  //                                 labelText: 'آدرس لینک',
  //                                 prefixIcon: Icon(
  //                                   Typicons.link,
  //                                   color: Colors.blue,
  //                                 ),
  //                                 border: OutlineInputBorder(),
  //                                 hintText: 'مثال: https://instagram.com/username',
  //                               ),
  //                               keyboardType: TextInputType.url,
  //                             ),
  //                             const SizedBox(height: 12),
  //                             Container(
  //                               padding: const EdgeInsets.all(12),
  //                               decoration: BoxDecoration(
  //                                 color: Colors.grey.shade50,
  //                                 borderRadius: BorderRadius.circular(8),
  //                                 border: Border.all(
  //                                   color: Colors.grey.shade300,
  //                                 ),
  //                               ),
  //                               child: Row(
  //                                 children: [
  //                                   const Icon(
  //                                     Typicons.tag,
  //                                     size: 16,
  //                                     color: Colors.grey,
  //                                   ),
  //                                   const SizedBox(width: 8),
  //                                   Text(
  //                                     'نوع: ${_typeLabels[category['type']] ?? category['type']}',
  //                                     style: const TextStyle(
  //                                       fontSize: 14,
  //                                       color: Colors.grey,
  //                                     ),
  //                                   ),
  //                                 ],
  //                               ),
  //                             ),
  //                             const SizedBox(height: 16),
  //                             SizedBox(
  //                               width: double.infinity,
  //                               height: 56,
  //                               child: ElevatedButton(
  //                                 onPressed: () async {
  //                                   final newName = nameController.text.trim();
  //                                   final newLink = linkController.text.trim();
  //
  //                                   if (newName.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً نام فارسی را وارد کنید', isError: true);
  //                                     return;
  //                                   }
  //                                   if (newLink.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً آدرس لینک را وارد کنید', isError: true);
  //                                     return;
  //                                   }
  //                                   if (isCustom && useCustomImage && hasArvanConfig && uploadedImageUrl.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً عکس را آپلود کنید', isError: true);
  //                                     return;
  //                                   }
  //
  //                                   Navigator.of(modalSheetContext).pop();
  //                                   final finalImageUrl = (isCustom && useCustomImage && hasArvanConfig && uploadedImageUrl.isNotEmpty)
  //                                       ? uploadedImageUrl
  //                                       : (category['icon_url'] ?? '');
  //
  //                                   await _createLink(
  //                                     profileId: SharedPrefManager.userId,
  //                                     iconUrl: finalImageUrl,
  //                                     nameFa: newName,
  //                                     linkUrl: newLink,
  //                                     type: category['type'] ?? '',
  //                                   );
  //                                 },
  //                                 style: ElevatedButton.styleFrom(
  //                                   backgroundColor: Colors.blue,
  //                                   foregroundColor: Colors.white,
  //                                   shape: RoundedRectangleBorder(
  //                                     borderRadius: BorderRadius.circular(12),
  //                                   ),
  //                                 ),
  //                                 child: const Text(
  //                                   'ایجاد لینک',
  //                                   style: TextStyle(fontSize: 16),
  //                                 ),
  //                               ),
  //                             ),
  //                             const SizedBox(height: 24),
  //                           ],
  //                         );
  //                       },
  //                     ),
  //                   ),
  //                 ),
  //               ];
  //             },
  //           ),
  //         ];
  //       },
  //     );
  //   }
  // //6️⃣ _showEditLinkBottomSheet - ویرایش لینک
  //   void _showEditLinkBottomSheet(Map<String, dynamic> link) {
  //     final TextEditingController nameController = TextEditingController(
  //       text: link['name_fa'] ?? '',
  //     );
  //     final TextEditingController linkController = TextEditingController(
  //       text: link['link_url'] ?? '',
  //     );
  //
  //     String uploadedImageUrl = link['icon_url'] ?? '';
  //     final bool isCustom = link['type'] == 'custom';
  //     bool useCustomImage = false;
  //     bool hasArvanConfig = false;
  //
  //     if (isCustom) {
  //       final defaultCustomIcon = _categories.firstWhere(
  //             (cat) => cat['type'] == 'custom',
  //         orElse: () => {'icon_url': ''},
  //       );
  //       if (link['icon_url'] != defaultCustomIcon['icon_url'] &&
  //           link['icon_url']?.isNotEmpty == true) {
  //         useCustomImage = true;
  //         uploadedImageUrl = link['icon_url'] ?? '';
  //       }
  //     }
  //
  //     _checkArvanConfig().then((value) {
  //       hasArvanConfig = value;
  //     });
  //
  //     WoltModalSheet.show<void>(
  //       context: context,
  //       modalTypeBuilder: (context) {
  //         final width = MediaQuery.sizeOf(context).width;
  //         if (width < 524) {
  //           return const WoltBottomSheetType().copyWith(
  //             showDragHandle: true,
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //             ),
  //           );
  //         } else {
  //           return const WoltDialogType().copyWith(
  //             barrierDismissible: true,
  //             forceMaxHeight: false,
  //             shapeBorder: const RoundedRectangleBorder(
  //               borderRadius: BorderRadius.all(Radius.circular(28)),
  //             ),
  //           );
  //         }
  //       },
  //       pageListBuilder: (modalSheetContext) {
  //         return [
  //           SliverWoltModalSheetPage(
  //             resizeToAvoidBottomInset: true,
  //             heroImage: Container(
  //               height: 80,
  //               decoration: BoxDecoration(
  //                 color: Colors.blue.shade50,
  //                 borderRadius: const BorderRadius.vertical(
  //                   top: Radius.circular(24),
  //                 ),
  //               ),
  //               child: Center(
  //                 child: ClipRRect(
  //                   borderRadius: BorderRadius.circular(12),
  //                   child: Image.network(
  //                     useCustomImage && uploadedImageUrl.isNotEmpty
  //                         ? uploadedImageUrl
  //                         : (link['icon_url'] ?? ''),
  //                     height: 48,
  //                     width: 48,
  //                     fit: BoxFit.cover,
  //                     errorBuilder: (context, error, stackTrace) {
  //                       return Container(
  //                         height: 48,
  //                         width: 48,
  //                         color: Colors.blue.shade100,
  //                         child: const Icon(
  //                           Typicons.link,
  //                           size: 30,
  //                           color: Colors.blue,
  //                         ),
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             pageTitle: const Text(
  //               'ویرایش لینک',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //             trailingNavBarWidget: IconButton(
  //               icon: const Icon(Icons.close, color: Colors.grey),
  //               onPressed: () => Navigator.of(modalSheetContext).pop(),
  //             ),
  //             mainContentSliversBuilder: (context) {
  //               return [
  //                 SliverPadding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 24),
  //                   sliver: SliverToBoxAdapter(
  //                     child: Column(
  //                       mainAxisSize: MainAxisSize.min,
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         const SizedBox(height: 8),
  //                         if (isCustom) ...[
  //                           Container(
  //                             padding: const EdgeInsets.all(12),
  //                             decoration: BoxDecoration(
  //                               color: hasArvanConfig
  //                                   ? Colors.blue.shade50
  //                                   : Colors.grey.shade100,
  //                               borderRadius: BorderRadius.circular(8),
  //                               border: Border.all(
  //                                 color: hasArvanConfig
  //                                     ? Colors.blue.shade200
  //                                     : Colors.grey.shade300,
  //                               ),
  //                             ),
  //                             child: Column(
  //                               crossAxisAlignment: CrossAxisAlignment.start,
  //                               children: [
  //                                 Row(
  //                                   children: [
  //                                     Icon(
  //                                       hasArvanConfig
  //                                           ? (useCustomImage
  //                                           ? Typicons.check_outline
  //                                           : Typicons.cancel_circled)
  //                                           : Typicons.warning,
  //                                       color: hasArvanConfig
  //                                           ? (useCustomImage
  //                                           ? Colors.green
  //                                           : Colors.grey)
  //                                           : Colors.orange,
  //                                     ),
  //                                     const SizedBox(width: 8),
  //                                     Expanded(
  //                                       child: Text(
  //                                         hasArvanConfig
  //                                             ? 'آپلود عکس شخصی روی Arvan Cloud'
  //                                             : '⚠️ تنظیمات Arvan یافت نشد',
  //                                         style: TextStyle(
  //                                           fontSize: 14,
  //                                           fontWeight: hasArvanConfig
  //                                               ? (useCustomImage
  //                                               ? FontWeight.bold
  //                                               : FontWeight.normal)
  //                                               : FontWeight.normal,
  //                                           color: hasArvanConfig
  //                                               ? (useCustomImage
  //                                               ? Colors.green.shade700
  //                                               : Colors.grey.shade700)
  //                                               : Colors.orange.shade700,
  //                                         ),
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                                 if (hasArvanConfig) ...[
  //                                   const SizedBox(height: 8),
  //                                   Row(
  //                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                                     children: [
  //                                       const Text(
  //                                         'فعال کردن آپلود عکس',
  //                                         style: TextStyle(fontSize: 13),
  //                                       ),
  //                                       Switch(
  //                                         value: useCustomImage,
  //                                         onChanged: (value) {
  //                                           useCustomImage = value;
  //                                           if (!value) {
  //                                             final defaultIcon = _categories.firstWhere(
  //                                                   (cat) => cat['type'] == 'custom',
  //                                               orElse: () => {'icon_url': ''},
  //                                             );
  //                                             uploadedImageUrl = defaultIcon['icon_url'] ?? '';
  //                                           } else {
  //                                             uploadedImageUrl = link['icon_url'] ?? '';
  //                                           }
  //                                         },
  //                                         activeColor: Colors.green,
  //                                       ),
  //                                     ],
  //                                   ),
  //                                 ],
  //                               ],
  //                             ),
  //                           ),
  //                           const SizedBox(height: 12),
  //                           if (useCustomImage && hasArvanConfig) ...[
  //                             Container(
  //                               padding: const EdgeInsets.all(12),
  //                               decoration: BoxDecoration(
  //                                 color: Colors.grey.shade50,
  //                                 borderRadius: BorderRadius.circular(8),
  //                                 border: Border.all(
  //                                   color: Colors.grey.shade300,
  //                                 ),
  //                               ),
  //                               child: Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   const Text(
  //                                     '🖼️ انتخاب عکس از دستگاه',
  //                                     style: TextStyle(
  //                                       fontWeight: FontWeight.bold,
  //                                       fontSize: 14,
  //                                     ),
  //                                   ),
  //                                   const SizedBox(height: 8),
  //                                   ImagePickerWithUpload(
  //                                     initialImageUrl: uploadedImageUrl.isNotEmpty
  //                                         ? uploadedImageUrl
  //                                         : null,
  //                                     onImageUploaded: (url) {
  //                                       uploadedImageUrl = url;
  //                                     },
  //                                     width: 120,
  //                                     height: 120,
  //                                     fit: BoxFit.cover,
  //                                     placeHolderIcon: Typicons.cloud,
  //                                     uploadFolder: 'custom_links',
  //                                   ),
  //                                   const SizedBox(height: 4),
  //                                   Text(
  //                                     'برای انتخاب یا آپلود عکس کلیک کنید',
  //                                     style: TextStyle(
  //                                       fontSize: 11,
  //                                       color: Colors.grey.shade600,
  //                                     ),
  //                                   ),
  //                                   if (uploadedImageUrl.isNotEmpty)
  //                                     Padding(
  //                                       padding: const EdgeInsets.only(top: 4),
  //                                       child: Text(
  //                                         '✅ عکس آپلود شد',
  //                                         style: TextStyle(
  //                                           fontSize: 12,
  //                                           color: Colors.green.shade700,
  //                                           fontWeight: FontWeight.bold,
  //                                         ),
  //                                       ),
  //                                     ),
  //                                 ],
  //                               ),
  //                             ),
  //                             const SizedBox(height: 12),
  //                           ],
  //                         ],
  //                         TextField(
  //                           controller: nameController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'نام فارسی',
  //                             prefixIcon: Icon(
  //                               Typicons.pencil,
  //                               color: Colors.blue,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                           ),
  //                         ),
  //                         const SizedBox(height: 12),
  //                         TextField(
  //                           controller: linkController,
  //                           decoration: const InputDecoration(
  //                             labelText: 'آدرس لینک',
  //                             prefixIcon: Icon(
  //                               Typicons.link,
  //                               color: Colors.blue,
  //                             ),
  //                             border: OutlineInputBorder(),
  //                           ),
  //                           keyboardType: TextInputType.url,
  //                         ),
  //                         const SizedBox(height: 12),
  //                         Container(
  //                           padding: const EdgeInsets.all(12),
  //                           decoration: BoxDecoration(
  //                             color: Colors.grey.shade50,
  //                             borderRadius: BorderRadius.circular(8),
  //                             border: Border.all(
  //                               color: Colors.grey.shade300,
  //                             ),
  //                           ),
  //                           child: Row(
  //                             children: [
  //                               const Icon(
  //                                 Typicons.eye,
  //                                 size: 16,
  //                                 color: Colors.grey,
  //                               ),
  //                               const SizedBox(width: 8),
  //                               Text(
  //                                 'بازدید: ${link['visit'] ?? 0}',
  //                                 style: const TextStyle(
  //                                   fontSize: 14,
  //                                   color: Colors.grey,
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                         const SizedBox(height: 16),
  //                         Row(
  //                           children: [
  //                             Expanded(
  //                               child: ElevatedButton(
  //                                 onPressed: () async {
  //                                   final newName = nameController.text.trim();
  //                                   final newLink = linkController.text.trim();
  //
  //                                   if (newName.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً نام فارسی را وارد کنید', isError: true);
  //                                     return;
  //                                   }
  //                                   if (newLink.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً آدرس لینک را وارد کنید', isError: true);
  //                                     return;
  //                                   }
  //                                   if (isCustom && useCustomImage && hasArvanConfig && uploadedImageUrl.isEmpty) {
  //                                     _showSnackbar('خطا', 'لطفاً عکس را آپلود کنید', isError: true);
  //                                     return;
  //                                   }
  //
  //                                   Navigator.of(modalSheetContext).pop();
  //                                   final finalImageUrl = (isCustom && useCustomImage && hasArvanConfig && uploadedImageUrl.isNotEmpty)
  //                                       ? uploadedImageUrl
  //                                       : (link['icon_url'] ?? '');
  //
  //                                   await _updateLinkWithImage(
  //                                     documentId: link['id'],
  //                                     nameFa: newName,
  //                                     linkUrl: newLink,
  //                                     iconUrl: finalImageUrl,
  //                                   );
  //                                 },
  //                                 style: ElevatedButton.styleFrom(
  //                                   shape: RoundedRectangleBorder(
  //                                     borderRadius: BorderRadius.circular(12),
  //                                   ),
  //                                 ),
  //                                 child: const Text('ذخیره تغییرات'),
  //                               ),
  //                             ),
  //                             const SizedBox(width: 12),
  //                             Expanded(
  //                               child: ElevatedButton(
  //                                 onPressed: () async {
  //                                   Navigator.of(modalSheetContext).pop();
  //                                   await _deleteLink(link['id']);
  //                                 },
  //                                 style: ElevatedButton.styleFrom(
  //                                   backgroundColor: Colors.red,
  //                                   foregroundColor: Colors.white,
  //                                   shape: RoundedRectangleBorder(
  //                                     borderRadius: BorderRadius.circular(12),
  //                                   ),
  //                                 ),
  //                                 child: const Text('حذف'),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                         const SizedBox(height: 24),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //               ];
  //             },
  //           ),
  //         ];
  //       },
  //     );
  //   }

  Future<void> _updateLink(
    String documentId,
    String newName,
    String newLink,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateProfileLink(
        documentId: documentId,
        nameFa: newName,
        linkUrl: newLink,
      );

      if (success) {
        setState(() {
          final index = _userLinks.indexWhere(
            (link) => link['id'] == documentId,
          );
          if (index != -1) {
            _userLinks[index]['name_fa'] = newName;
            _userLinks[index]['link_url'] = newLink;
          }
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ لینک با موفقیت ویرایش شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ویرایش لینک'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // بررسی وجود تنظیمات Arvan در SharedPreferences
  Future<bool> _hasArvanConfig() async {
    try {
      final accessKey = SharedPrefManager.arvanAccessKey;
      final secretKey = SharedPrefManager.arvanSecretKey;
      final bucket = SharedPrefManager.arvanBucket;

      return accessKey.isNotEmpty && secretKey.isNotEmpty && bucket.isNotEmpty;
    } catch (e) {
      print('❌ Error checking Arvan config: $e');
      return false;
    }
  }

  // ✅ متد کمکی برای بررسی تنظیمات Arvan
  Future<bool> _checkArvanConfig() async {
    try {
      final accessKey = SharedPrefManager.arvanAccessKey;
      final secretKey = SharedPrefManager.arvanSecretKey;
      final bucket = SharedPrefManager.arvanBucket;
      final region = SharedPrefManager.arvanRegion;
      final endpoint = SharedPrefManager.arvanEndpoint;

      return accessKey.isNotEmpty &&
          secretKey.isNotEmpty &&
          bucket.isNotEmpty &&
          region.isNotEmpty &&
          endpoint.isNotEmpty;
    } catch (e) {
      print('❌ Error checking Arvan config: $e');
      return false;
    }
  }

  Widget _buildLimitInfo() {
    if (!_isProfileOnly) {
      if (_hasBasic) {
        return Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Typicons.check_outline, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                '✅ دسترسی کامل به لینک‌ها و کارت‌های بانکی (بیسیک)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final remainingLinks = 2 - _userLinks.length;
    final remainingCards = 1 - _bankCards.length;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Typicons.info_outline, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                '🔒 محدودیت‌های پروفایل:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('📌 لینک‌های باقی‌مانده: $remainingLinks از ۲'),
          Text('💳 کارت‌های باقی‌مانده: $remainingCards از ۱'),
          if (remainingLinks == 0 && remainingCards == 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '⚠️ به حداکثر محدودیت رسیده‌اید',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool get _isProfileOnly {
    final types = SharedPrefManager.userPageType;
    return types.length == 1 && types.contains('profile');
  }

  bool get _hasBasic {
    return SharedPrefManager.userPageType.contains('basic');
  }

  bool get _canAddMoreLinks {
    if (_hasBasic) return true;
    if (_isProfileOnly) return _userLinks.length < 2;
    return true;
  }

  bool get _canAddMoreCards {
    if (_hasBasic) return true;
    if (_isProfileOnly) return _bankCards.length < 1;
    return true;
  }

  bool _isLoading = false;
  List<Map<String, dynamic>> _userLinks = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _bankCards = [];
  List<Map<String, dynamic>> _bankCategories = [];

  final List<String> _types = [
    'social',
    'audio',
    'video',
    'messenger',
    'custom',
    'card',
    'address',
  ];

  final Map<String, String> _typeLabels = {
    'social': 'شبکه‌های اجتماعی',
    'audio': 'صوتی',
    'video': 'ویدیویی',
    'messenger': 'پیام‌رسان',
    'custom': 'سفارشی',
    'card': 'کارت‌ها',
    'address': 'مکان‌یاب',
  };

  final Map<String, IconData> _typeIcons = {
    'social': Typicons.users,
    'audio': Typicons.music,
    'video': Typicons.video,
    'messenger': Typicons.chat,
    'custom': Typicons.cog,
    'card': Typicons.credit_card,
    'address': Typicons.location,
  };

  final Map<String, Color> _typeColors = {
    'social': Colors.purple,
    'audio': Colors.orange,
    'video': Colors.red,
    'messenger': Colors.green,
    'custom': Colors.blue,
    'card': Colors.amber,
    'address': Colors.teal,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final links = await AppwriteService.getProfileLinks(
        SharedPrefManager.userId,
      );
      final cards = await AppwriteService.getBankCards(
        SharedPrefManager.userId,
      );

      final allCategories = <Map<String, dynamic>>[];
      for (final type in _types) {
        final cats = await AppwriteService.getCategoriesByType(type);
        allCategories.addAll(cats);
      }

      final bankCats = await AppwriteService.getCategoriesByType('card');

      setState(() {
        _userLinks = links;
        _categories = allCategories;
        _bankCards = cards;
        _bankCategories = bankCats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // گروه‌بندی
  // ============================================================

  Map<String, List<Map<String, dynamic>>> _getGroupedUserLinks() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (final type in _types) {
      grouped[type] = [];
    }
    for (final link in _userLinks) {
      final type = link['type'] as String;
      if (grouped.containsKey(type)) {
        grouped[type]!.add(link);
      }
    }
    return grouped;
  }

  Future<void> _createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) async {
    if (!_canAddMoreCards) {
      final message = _isProfileOnly
          ? '❌ کاربران پروفایل فقط می‌توانند ۱ کارت بانکی داشته باشند'
          : '❌ محدودیت کارت';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.orange),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });

    try {
      final newCard = await AppwriteService.createBankCard(
        profileId: profileId,
        cardNumber: cardNumber,
        shabaNumber: shabaNumber,
        iconUrl: iconUrl,
        nameFa: nameFa,
        fullname: fullname,
      );

      if (newCard != null) {
        setState(() {
          _bankCards.add(newCard);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ کارت با موفقیت اضافه شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در افزودن کارت'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _updateBankCard({
    required String documentId,
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateBankCard(
        documentId: documentId,
        cardNumber: cardNumber,
        shabaNumber: shabaNumber,
        fullname: fullname,
      );

      if (success) {
        setState(() {
          final index = _bankCards.indexWhere(
            (card) => card['id'] == documentId,
          );
          if (index != -1) {
            _bankCards[index]['card_number'] = cardNumber;
            _bankCards[index]['shaba_number'] = shabaNumber;
            _bankCards[index]['fullname'] = fullname;
          }
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ کارت با موفقیت ویرایش شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ویرایش کارت'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteBankCard(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.deleteBankCard(documentId);

      if (success) {
        setState(() {
          _bankCards.removeWhere((card) => card['id'] == documentId);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ کارت با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در حذف کارت'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ============================================================
  // ✅ متدهای لینک‌ها با قابلیت آپلود عکس روی Arvan Cloud
  // ============================================================

  // ============================================================
  // ایجاد لینک جدید - BottomSheet
  // ============================================================

  Future<void> _updateLinkWithImage({
    required String documentId,
    required String nameFa,
    required String linkUrl,
    required String iconUrl,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateProfileLink(
        documentId: documentId,
        nameFa: nameFa,
        linkUrl: linkUrl,
        iconUrl: iconUrl,
      );

      if (success) {
        setState(() {
          final index = _userLinks.indexWhere(
            (link) => link['id'] == documentId,
          );
          if (index != -1) {
            _userLinks[index]['name_fa'] = nameFa;
            _userLinks[index]['link_url'] = linkUrl;
            _userLinks[index]['icon_url'] = iconUrl;
          }
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ لینک با موفقیت ویرایش شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ویرایش لینک'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _createLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) async {
    if (!_canAddMoreLinks) {
      final message = _isProfileOnly
          ? '❌ کاربران پروفایل فقط می‌توانند ۲ لینک داشته باشند'
          : '❌ محدودیت لینک';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.orange),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });

    try {
      final newLink = await AppwriteService.createProfileLink(
        profileId: profileId,
        iconUrl: iconUrl,
        nameFa: nameFa,
        linkUrl: linkUrl,
        type: type,
      );

      if (newLink != null) {
        setState(() {
          _userLinks.add(newLink);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ لینک با موفقیت اضافه شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در افزودن لینک'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteLink(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.deleteProfileLink(documentId);

      if (success) {
        setState(() {
          _userLinks.removeWhere((link) => link['id'] == documentId);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ لینک با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در حذف لینک'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ============================================================
  // ساخت ویجت
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لینک‌ها و کارت‌ها'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'لینک‌ها'),
                Tab(text: 'کارت‌ها'),
              ],
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.blue.shade700,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [_buildLinksTab(), _buildCardsTab()],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_tabController.index == 0) {
            _showAddLinkBottomSheet();
          } else {
            _showAddBankCardBottomSheet();
          }
        },
        backgroundColor: _tabController.index == 0
            ? Colors.blue.shade700
            : Colors.amber,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }

  Widget _buildLinksTab() {
    final groupedLinks = _getGroupedUserLinks();

    if (_userLinks.isEmpty) {
      return Column(
        children: [
          _buildLimitInfo(),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Typicons.link, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'هنوز لینکی اضافه نکرده‌اید',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'روی دکمه + پایین صفحه کلیک کنید',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildLimitInfo(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _types.length,
            itemBuilder: (context, index) {
              final type = _types[index];
              final links = groupedLinks[type] ?? [];

              if (links.isEmpty) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          _typeIcons[type] ?? Typicons.link,
                          color: _typeColors[type] ?? Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _typeLabels[type] ?? type,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${links.length}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: links.map((link) {
                      return SizedBox(
                        width: 100,
                        height: 120,
                        child: GestureDetector(
                          onTap: () {
                            _showEditLinkBottomSheet(link);
                          },
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    _typeColors[type]?.withOpacity(0.1) ??
                                        Colors.blue.shade50,
                                    Colors.white,
                                  ],
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      link['icon_url'] ?? '',
                                      height: 40,
                                      width: 40,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              height: 40,
                                              width: 40,
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade100,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                _typeIcons[type] ??
                                                    Typicons.link,
                                                size: 24,
                                                color:
                                                    _typeColors[type] ??
                                                    Colors.blue,
                                              ),
                                            );
                                          },
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    link['name_fa'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Typicons.eye,
                                        size: 12,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        '${link['visit'] ?? 0}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCardsTab() {
    if (_bankCards.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.credit_card, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'هنوز کارتی اضافه نکرده‌اید',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'روی دکمه + پایین صفحه کلیک کنید',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 1,
      itemBuilder: (context, index) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(Typicons.credit_card, color: Colors.amber),
                  const SizedBox(width: 8),
                  const Text(
                    'کارت‌های بانکی',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(
                    '${_bankCards.length}',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _bankCards.map((card) {
                return SizedBox(
                  width: 100,
                  height: 120,
                  child: GestureDetector(
                    onTap: () {
                      _showEditBankCardBottomSheet(card);
                    },
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                card['icon_url'] ?? '',
                                height: 40,
                                width: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade100,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Typicons.credit_card,
                                      size: 24,
                                      color: Colors.amber,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card['name_fa'] ?? '',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              card['card_number'] ?? '',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _categories = [];
  bool _hasApiBucket = false;

  @override
  void initState() {
    super.initState();
    _checkApiBucketAndLoad();
  }

  // ============================================================
  // ✅ چک کردن api_bucket قبل از بارگذاری
  // ============================================================
  Future<void> _checkApiBucketAndLoad() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiBucket = await AppwriteService.loadAndSaveApiBucket(
        SharedPrefManager.userId,
      );

      if (apiBucket != null) {
        setState(() {
          _hasApiBucket = true;
        });
        await _loadData();
      } else {
        setState(() {
          _hasApiBucket = false;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '⚠️ تنظیمات Arvan یافت نشد. لطفاً ابتدا در پروفایل تنظیم کنید.',
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('❌ Error checking api_bucket: $e');
    }
  }

  Future<void> _loadData() async {
    try {
      final categories = await AppwriteService.getProfileCategories(
        profileId: SharedPrefManager.userId,
        type: 'menu',
      );

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showAddCategoryBottomSheet() {
    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.menu, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن دسته‌بندی منو',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    // ✅ اینجا از AddCategoryForm استفاده کن
                    child: AddCategoryForm(
                      hintText: 'مثال: غذاهای ایرانی',
                      primaryColor: Colors.blue,
                      onSave: (name) async {
                        await _createCategory(name);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // void _showAddCategoryBottomSheet() {
  //   final TextEditingController nameController = TextEditingController();
  //
  //   WoltModalSheet.show<void>(
  //     context: context,
  //     modalTypeBuilder: (context) {
  //       final width = MediaQuery.sizeOf(context).width;
  //       if (width < 524) {
  //         return const WoltBottomSheetType().copyWith(
  //           showDragHandle: true,
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //           ),
  //         );
  //       } else {
  //         return const WoltDialogType().copyWith(
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(Radius.circular(28)),
  //           ),
  //         );
  //       }
  //     },
  //     pageListBuilder: (modalSheetContext) {
  //       return [
  //         SliverWoltModalSheetPage(
  //           resizeToAvoidBottomInset: true,
  //           heroImage: Container(
  //             height: 80,
  //             decoration: BoxDecoration(
  //               color: Colors.blue.shade50,
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(24),
  //               ),
  //             ),
  //             child: const Center(
  //               child: Icon(Typicons.menu, size: 48, color: Colors.blue),
  //             ),
  //           ),
  //           pageTitle: const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  //             child: Text(
  //               'افزودن دسته‌بندی منو',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           trailingNavBarWidget: IconButton(
  //             icon: const Icon(Icons.close, color: Colors.grey),
  //             onPressed: () => Navigator.of(modalSheetContext).pop(),
  //           ),
  //           mainContentSliversBuilder: (context) {
  //             return [
  //               SliverPadding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 24),
  //                 sliver: SliverToBoxAdapter(
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min,
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       const SizedBox(height: 8),
  //                       TextField(
  //                         controller: nameController,
  //                         decoration: const InputDecoration(
  //                           labelText: 'نام دسته‌بندی',
  //                           prefixIcon: Icon(
  //                             Typicons.tag,
  //                             color: Colors.blue,
  //                           ),
  //                           border: OutlineInputBorder(),
  //                           hintText: 'مثال: غذاهای ایرانی',
  //                         ),
  //                         autofocus: true,
  //                       ),
  //                       const SizedBox(height: 16),
  //                       SizedBox(
  //                         width: double.infinity,
  //                         height: 56,
  //                         child: ElevatedButton(
  //                           onPressed: () async {
  //                             final name = nameController.text.trim();
  //                             if (name.isEmpty) {
  //                               _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
  //                               return;
  //                             }
  //                             Navigator.of(modalSheetContext).pop();
  //                             await _createCategory(name);
  //                           },
  //                           style: ElevatedButton.styleFrom(
  //                             backgroundColor: Colors.blue,
  //                             foregroundColor: Colors.white,
  //                             shape: RoundedRectangleBorder(
  //                               borderRadius: BorderRadius.circular(12),
  //                             ),
  //                           ),
  //                           child: const Text(
  //                             'افزودن',
  //                             style: TextStyle(fontSize: 16),
  //                           ),
  //                         ),
  //                       ),
  //                       const SizedBox(height: 24),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ];
  //           },
  //         ),
  //       ];
  //     },
  //   );
  // }

  Future<void> _createCategory(String name) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final newCategory = await AppwriteService.createProfileCategory(
        profileId: SharedPrefManager.userId,
        nameFa: name,
        type: 'menu',
        isActive: true,
      );

      if (newCategory != null) {
        setState(() {
          _categories.add(newCategory);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ دسته‌بندی با موفقیت اضافه شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در افزودن دسته‌بندی'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showEditCategoryBottomSheet(Map<String, dynamic> category) {
    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.pencil, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش دسته‌بندی منو',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    // ✅ اینجا از EditCategoryForm استفاده کن
                    child: EditCategoryForm(
                      category: category,
                      primaryColor: Colors.blue,
                      onSave: (name, isActive) async {
                        await _updateCategory(category['id'], name, isActive);
                      },
                      onDelete: () async {
                        await _deleteCategory(category['id']);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // void _showEditCategoryBottomSheet(Map<String, dynamic> category) {
  //   final TextEditingController nameController = TextEditingController(
  //     text: category['name_fa'] ?? '',
  //   );
  //   bool isActive = category['is_active'] ?? false;
  //
  //   WoltModalSheet.show<void>(
  //     context: context,
  //     modalTypeBuilder: (context) {
  //       final width = MediaQuery.sizeOf(context).width;
  //       if (width < 524) {
  //         return const WoltBottomSheetType().copyWith(
  //           showDragHandle: true,
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //           ),
  //         );
  //       } else {
  //         return const WoltDialogType().copyWith(
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(Radius.circular(28)),
  //           ),
  //         );
  //       }
  //     },
  //     pageListBuilder: (modalSheetContext) {
  //       return [
  //         SliverWoltModalSheetPage(
  //           resizeToAvoidBottomInset: true,
  //           heroImage: Container(
  //             height: 80,
  //             decoration: BoxDecoration(
  //               color: Colors.blue.shade50,
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(24),
  //               ),
  //             ),
  //             child: const Center(
  //               child: Icon(Typicons.pencil, size: 48, color: Colors.blue),
  //             ),
  //           ),
  //           pageTitle: const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  //             child: Text(
  //               'ویرایش دسته‌بندی منو',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           trailingNavBarWidget: IconButton(
  //             icon: const Icon(Icons.close, color: Colors.grey),
  //             onPressed: () => Navigator.of(modalSheetContext).pop(),
  //           ),
  //           mainContentSliversBuilder: (context) {
  //             return [
  //               SliverPadding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 24),
  //                 sliver: SliverToBoxAdapter(
  //                   child: StatefulBuilder(
  //                     builder: (context, setState) {
  //                       return Column(
  //                         mainAxisSize: MainAxisSize.min,
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           const SizedBox(height: 8),
  //                           TextField(
  //                             controller: nameController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'نام دسته‌بندی',
  //                               prefixIcon: Icon(
  //                                 Typicons.tag,
  //                                 color: Colors.blue,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                             ),
  //                           ),
  //                           const SizedBox(height: 12),
  //                           SwitchListTile(
  //                             title: const Text('فعال'),
  //                             subtitle: Text(
  //                               isActive ? 'فعال ✅' : 'غیرفعال ❌',
  //                             ),
  //                             value: isActive,
  //                             onChanged: (value) {
  //                               setState(() {
  //                                 isActive = value;
  //                               });
  //                             },
  //                             secondary: Icon(
  //                               isActive
  //                                   ? Typicons.check_outline
  //                                   : Typicons.cancel,
  //                               color: isActive ? Colors.green : Colors.red,
  //                             ),
  //                             contentPadding: EdgeInsets.zero,
  //                           ),
  //                           const SizedBox(height: 16),
  //                           Row(
  //                             children: [
  //                               Expanded(
  //                                 child: ElevatedButton(
  //                                   onPressed: () async {
  //                                     final name = nameController.text.trim();
  //                                     if (name.isEmpty) {
  //                                       _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
  //                                       return;
  //                                     }
  //                                     Navigator.of(modalSheetContext).pop();
  //                                     await _updateCategory(category['id'], name, isActive);
  //                                   },
  //                                   style: ElevatedButton.styleFrom(
  //                                     shape: RoundedRectangleBorder(
  //                                       borderRadius: BorderRadius.circular(12),
  //                                     ),
  //                                   ),
  //                                   child: const Text('ذخیره تغییرات'),
  //                                 ),
  //                               ),
  //                               const SizedBox(width: 12),
  //                               Expanded(
  //                                 child: ElevatedButton(
  //                                   onPressed: () async {
  //                                     Navigator.of(modalSheetContext).pop();
  //                                     await _deleteCategory(category['id']);
  //                                   },
  //                                   style: ElevatedButton.styleFrom(
  //                                     backgroundColor: Colors.red,
  //                                     foregroundColor: Colors.white,
  //                                     shape: RoundedRectangleBorder(
  //                                       borderRadius: BorderRadius.circular(12),
  //                                     ),
  //                                   ),
  //                                   child: const Text('حذف'),
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           const SizedBox(height: 24),
  //                         ],
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ];
  //           },
  //         ),
  //       ];
  //     },
  //   );
  // }

  Future<void> _updateCategory(
    String documentId,
    String name,
    bool isActive,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateProfileCategory(
        documentId: documentId,
        nameFa: name,
        isActive: isActive,
      );

      if (success) {
        setState(() {
          final index = _categories.indexWhere((c) => c['id'] == documentId);
          if (index != -1) {
            _categories[index]['name_fa'] = name;
            _categories[index]['is_active'] = isActive;
          }
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ دسته‌بندی با موفقیت ویرایش شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ویرایش دسته‌بندی'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteCategory(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.deleteProfileCategory(documentId);

      if (success) {
        setState(() {
          _categories.removeWhere((c) => c['id'] == documentId);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ دسته‌بندی با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در حذف دسته‌بندی'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _goToItems(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryItemsScreen(
          categoryId: category['id'],
          categoryName: category['name_fa'] ?? '',
          type: 'menu',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('منوها'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw, color: Colors.white),
            onPressed: _loadData,
            tooltip: 'به‌روزرسانی',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Typicons.menu, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'هیچ دسته‌بندی منویی ندارید',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'روی دکمه + پایین صفحه کلیک کنید',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isActive = category['is_active'] ?? false;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isActive
                        ? BorderSide(color: Colors.green.shade300, width: 2)
                        : BorderSide(color: Colors.red.shade300, width: 2),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isActive
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      child: Icon(
                        Typicons.menu,
                        color: isActive ? Colors.green : Colors.red,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      category['name_fa'] ?? '',
                      style: TextStyle(
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      isActive ? 'فعال ✅' : 'غیرفعال ❌',
                      style: TextStyle(
                        color: isActive ? Colors.green : Colors.red,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Typicons.th_list,
                            color: Colors.blue,
                          ),
                          onPressed: () => _goToItems(category),
                          tooltip: 'مشاهده آیتم‌ها',
                        ),
                        IconButton(
                          icon: const Icon(
                            Typicons.pencil,
                            color: Colors.orange,
                          ),
                          onPressed: () =>
                              _showEditCategoryBottomSheet(category),
                          tooltip: 'ویرایش',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryBottomSheet,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }
}

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final categories = await AppwriteService.getProfileCategories(
        profileId: SharedPrefManager.userId,
        type: 'portfolio',
      );

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showAddCategoryBottomSheet() {
    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.briefcase, size: 48, color: Colors.purple),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن دسته‌بندی نمونه کار',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    // ✅ اینجا از AddCategoryForm استفاده کن
                    child: AddCategoryForm(
                      hintText: 'مثال: پروژه‌های موبایل',
                      primaryColor: Colors.purple,
                      onSave: (name) async {
                        await _createCategory(name);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // void _showAddCategoryBottomSheet() {
  //   final TextEditingController nameController = TextEditingController();
  //
  //   WoltModalSheet.show<void>(
  //     context: context,
  //     modalTypeBuilder: (context) {
  //       final width = MediaQuery.sizeOf(context).width;
  //       if (width < 524) {
  //         return const WoltBottomSheetType().copyWith(
  //           showDragHandle: true,
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //           ),
  //         );
  //       } else {
  //         return const WoltDialogType().copyWith(
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(Radius.circular(28)),
  //           ),
  //         );
  //       }
  //     },
  //     pageListBuilder: (modalSheetContext) {
  //       return [
  //         SliverWoltModalSheetPage(
  //           resizeToAvoidBottomInset: true,
  //           heroImage: Container(
  //             height: 80,
  //             decoration: BoxDecoration(
  //               color: Colors.purple.shade50,
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(24),
  //               ),
  //             ),
  //             child: const Center(
  //               child: Icon(Typicons.briefcase, size: 48, color: Colors.purple),
  //             ),
  //           ),
  //           pageTitle: const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  //             child: Text(
  //               'افزودن دسته‌بندی نمونه کار',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           trailingNavBarWidget: IconButton(
  //             icon: const Icon(Icons.close, color: Colors.grey),
  //             onPressed: () => Navigator.of(modalSheetContext).pop(),
  //           ),
  //           mainContentSliversBuilder: (context) {
  //             return [
  //               SliverPadding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 24),
  //                 sliver: SliverToBoxAdapter(
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min,
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       const SizedBox(height: 8),
  //                       TextField(
  //                         controller: nameController,
  //                         decoration: const InputDecoration(
  //                           labelText: 'نام دسته‌بندی',
  //                           prefixIcon: Icon(
  //                             Typicons.tag,
  //                             color: Colors.purple,
  //                           ),
  //                           border: OutlineInputBorder(),
  //                           hintText: 'مثال: پروژه‌های موبایل',
  //                         ),
  //                         autofocus: true,
  //                       ),
  //                       const SizedBox(height: 16),
  //                       SizedBox(
  //                         width: double.infinity,
  //                         height: 56,
  //                         child: ElevatedButton(
  //                           onPressed: () async {
  //                             final name = nameController.text.trim();
  //                             if (name.isEmpty) {
  //                               _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
  //                               return;
  //                             }
  //                             Navigator.of(modalSheetContext).pop();
  //                             await _createCategory(name);
  //                           },
  //                           style: ElevatedButton.styleFrom(
  //                             backgroundColor: Colors.purple,
  //                             foregroundColor: Colors.white,
  //                             shape: RoundedRectangleBorder(
  //                               borderRadius: BorderRadius.circular(12),
  //                             ),
  //                           ),
  //                           child: const Text(
  //                             'افزودن',
  //                             style: TextStyle(fontSize: 16),
  //                           ),
  //                         ),
  //                       ),
  //                       const SizedBox(height: 24),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ];
  //           },
  //         ),
  //       ];
  //     },
  //   );
  // }
  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _createCategory(String name) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final newCategory = await AppwriteService.createProfileCategory(
        profileId: SharedPrefManager.userId,
        nameFa: name,
        type: 'portfolio',
        isActive: true,
      );

      if (newCategory != null) {
        setState(() {
          _categories.add(newCategory);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ دسته‌بندی با موفقیت اضافه شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در افزودن دسته‌بندی'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showEditCategoryBottomSheet(Map<String, dynamic> category) {
    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.pencil, size: 48, color: Colors.purple),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش دسته‌بندی نمونه کار',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    // ✅ اینجا از EditCategoryForm استفاده کن
                    child: EditCategoryForm(
                      category: category,
                      primaryColor: Colors.purple,
                      onSave: (name, isActive) async {
                        await _updateCategory(category['id'], name, isActive);
                      },
                      onDelete: () async {
                        await _deleteCategory(category['id']);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // void _showEditCategoryBottomSheet(Map<String, dynamic> category) {
  //   final TextEditingController nameController = TextEditingController(
  //     text: category['name_fa'] ?? '',
  //   );
  //   bool isActive = category['is_active'] ?? false;
  //
  //   WoltModalSheet.show<void>(
  //     context: context,
  //     modalTypeBuilder: (context) {
  //       final width = MediaQuery.sizeOf(context).width;
  //       if (width < 524) {
  //         return const WoltBottomSheetType().copyWith(
  //           showDragHandle: true,
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //           ),
  //         );
  //       } else {
  //         return const WoltDialogType().copyWith(
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(Radius.circular(28)),
  //           ),
  //         );
  //       }
  //     },
  //     pageListBuilder: (modalSheetContext) {
  //       return [
  //         SliverWoltModalSheetPage(
  //           resizeToAvoidBottomInset: true,
  //           heroImage: Container(
  //             height: 80,
  //             decoration: BoxDecoration(
  //               color: Colors.purple.shade50,
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(24),
  //               ),
  //             ),
  //             child: const Center(
  //               child: Icon(Typicons.pencil, size: 48, color: Colors.purple),
  //             ),
  //           ),
  //           pageTitle: const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  //             child: Text(
  //               'ویرایش دسته‌بندی نمونه کار',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           trailingNavBarWidget: IconButton(
  //             icon: const Icon(Icons.close, color: Colors.grey),
  //             onPressed: () => Navigator.of(modalSheetContext).pop(),
  //           ),
  //           mainContentSliversBuilder: (context) {
  //             return [
  //               SliverPadding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 24),
  //                 sliver: SliverToBoxAdapter(
  //                   child: StatefulBuilder(
  //                     builder: (context, setState) {
  //                       return Column(
  //                         mainAxisSize: MainAxisSize.min,
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           const SizedBox(height: 8),
  //                           TextField(
  //                             controller: nameController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'نام دسته‌بندی',
  //                               prefixIcon: Icon(
  //                                 Typicons.tag,
  //                                 color: Colors.purple,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                             ),
  //                           ),
  //                           const SizedBox(height: 12),
  //                           SwitchListTile(
  //                             title: const Text('فعال'),
  //                             subtitle: Text(
  //                               isActive ? 'فعال ✅' : 'غیرفعال ❌',
  //                             ),
  //                             value: isActive,
  //                             onChanged: (value) {
  //                               setState(() {
  //                                 isActive = value;
  //                               });
  //                             },
  //                             secondary: Icon(
  //                               isActive
  //                                   ? Typicons.check_outline
  //                                   : Typicons.cancel,
  //                               color: isActive ? Colors.green : Colors.red,
  //                             ),
  //                             contentPadding: EdgeInsets.zero,
  //                           ),
  //                           const SizedBox(height: 16),
  //                           Row(
  //                             children: [
  //                               Expanded(
  //                                 child: ElevatedButton(
  //                                   onPressed: () async {
  //                                     final name = nameController.text.trim();
  //                                     if (name.isEmpty) {
  //                                       _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
  //                                       return;
  //                                     }
  //                                     Navigator.of(modalSheetContext).pop();
  //                                     await _updateCategory(category['id'], name, isActive);
  //                                   },
  //                                   style: ElevatedButton.styleFrom(
  //                                     shape: RoundedRectangleBorder(
  //                                       borderRadius: BorderRadius.circular(12),
  //                                     ),
  //                                   ),
  //                                   child: const Text('ذخیره تغییرات'),
  //                                 ),
  //                               ),
  //                               const SizedBox(width: 12),
  //                               Expanded(
  //                                 child: ElevatedButton(
  //                                   onPressed: () async {
  //                                     Navigator.of(modalSheetContext).pop();
  //                                     await _deleteCategory(category['id']);
  //                                   },
  //                                   style: ElevatedButton.styleFrom(
  //                                     backgroundColor: Colors.red,
  //                                     foregroundColor: Colors.white,
  //                                     shape: RoundedRectangleBorder(
  //                                       borderRadius: BorderRadius.circular(12),
  //                                     ),
  //                                   ),
  //                                   child: const Text('حذف'),
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           const SizedBox(height: 24),
  //                         ],
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ];
  //           },
  //         ),
  //       ];
  //     },
  //   );
  // }

  Future<void> _updateCategory(
    String documentId,
    String name,
    bool isActive,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateProfileCategory(
        documentId: documentId,
        nameFa: name,
        isActive: isActive,
      );

      if (success) {
        setState(() {
          final index = _categories.indexWhere((c) => c['id'] == documentId);
          if (index != -1) {
            _categories[index]['name_fa'] = name;
            _categories[index]['is_active'] = isActive;
          }
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ دسته‌بندی با موفقیت ویرایش شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ویرایش دسته‌بندی'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteCategory(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.deleteProfileCategory(documentId);

      if (success) {
        setState(() {
          _categories.removeWhere((c) => c['id'] == documentId);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ دسته‌بندی با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در حذف دسته‌بندی'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _goToItems(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryItemsScreen(
          categoryId: category['id'],
          categoryName: category['name_fa'] ?? '',
          type: 'portfolio',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نمونه کارها'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw, color: Colors.white),
            onPressed: _loadData,
            tooltip: 'به‌روزرسانی',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Typicons.briefcase, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'هیچ دسته‌بندی نمونه کاری ندارید',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'روی دکمه + پایین صفحه کلیک کنید',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isActive = category['is_active'] ?? false;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isActive
                        ? BorderSide(color: Colors.green.shade300, width: 2)
                        : BorderSide(color: Colors.red.shade300, width: 2),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isActive
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      child: Icon(
                        Typicons.briefcase,
                        color: isActive ? Colors.green : Colors.red,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      category['name_fa'] ?? '',
                      style: TextStyle(
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      isActive ? 'فعال ✅' : 'غیرفعال ❌',
                      style: TextStyle(
                        color: isActive ? Colors.green : Colors.red,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Typicons.th_list,
                            color: Colors.purple,
                          ),
                          onPressed: () => _goToItems(category),
                          tooltip: 'مشاهده آیتم‌ها',
                        ),
                        IconButton(
                          icon: const Icon(
                            Typicons.pencil,
                            color: Colors.orange,
                          ),
                          onPressed: () =>
                              _showEditCategoryBottomSheet(category),
                          tooltip: 'ویرایش',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryBottomSheet,
        backgroundColor: Colors.purple.shade700,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }
}

class CategoryItemsScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String type; // 'menu' یا 'portfolio'

  const CategoryItemsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.type,
  });

  @override
  State<CategoryItemsScreen> createState() => _CategoryItemsScreenState();
}

class _CategoryItemsScreenState extends State<CategoryItemsScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final items = await AppwriteService.getCategoryItems(
        profileCategoryId: widget.categoryId,
      );

      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildImagePickerField({
    required String? currentImageUrl,
    required Function(String) onImageUploaded,
    required VoidCallback onImageDeleted, // ✅ جدید
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '🖼️ تصویر',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              // ✅ دکمه حذف عکس (فقط در صورت وجود عکس نمایش داده شود)
              if (currentImageUrl != null && currentImageUrl!.isNotEmpty)
                TextButton.icon(
                  onPressed: onImageDeleted,
                  icon: const Icon(Typicons.trash, color: Colors.red, size: 16),
                  label: const Text(
                    'حذف عکس',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ImagePickerWithUpload(
            initialImageUrl: currentImageUrl,
            onImageUploaded: onImageUploaded,
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            placeHolderIcon: Typicons.picture,
            uploadFolder: widget.type,
          ),
          const SizedBox(height: 4),
          Text(
            currentImageUrl != null && currentImageUrl!.isNotEmpty
                ? '✅ عکس انتخاب شده است - برای تغییر کلیک کنید'
                : 'برای انتخاب تصویر کلیک کنید',
            style: TextStyle(
              fontSize: 11,
              color: currentImageUrl != null && currentImageUrl!.isNotEmpty
                  ? Colors.green.shade700
                  : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemBottomSheet() {
    final bool isMenu = widget.type == 'menu';
    final Color primaryColor = isMenu ? Colors.blue : Colors.purple;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Icon(
                  isMenu ? Typicons.menu : Typicons.briefcase,
                  size: 48,
                  color: primaryColor,
                ),
              ),
            ),
            pageTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                isMenu ? 'افزودن آیتم منو' : 'افزودن نمونه کار',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    // ✅ اینجا از AddItemForm استفاده کن
                    child: AddItemForm(
                      isMenu: isMenu,
                      primaryColor: primaryColor,
                      uploadFolder: widget.type,
                      onSave:
                          ({
                            required String title,
                            required String description,
                            required String imageUrl,
                            required String price,
                            required String clickUrl,
                            required bool isActive,
                          }) async {
                            await _createItem(
                              title: title,
                              description: description,
                              imageUrl: imageUrl,
                              price: price,
                              clickUrl: clickUrl,
                              isActive: isActive,
                            );
                          },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // void _showAddItemBottomSheet() {
  //   final TextEditingController titleController = TextEditingController();
  //   final TextEditingController descriptionController = TextEditingController();
  //   final TextEditingController imageUrlController = TextEditingController();
  //   final TextEditingController priceController = TextEditingController();
  //   final TextEditingController clickUrlController = TextEditingController();
  //
  //   bool isActive = true;
  //   bool isMenu = widget.type == 'menu';
  //   final Color primaryColor = isMenu ? Colors.blue : Colors.purple;
  //
  //   WoltModalSheet.show<void>(
  //     context: context,
  //     modalTypeBuilder: (context) {
  //       final width = MediaQuery.sizeOf(context).width;
  //       if (width < 524) {
  //         return const WoltBottomSheetType().copyWith(
  //           showDragHandle: true,
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //           ),
  //         );
  //       } else {
  //         return const WoltDialogType().copyWith(
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(Radius.circular(28)),
  //           ),
  //         );
  //       }
  //     },
  //     pageListBuilder: (modalSheetContext) {
  //       return [
  //         SliverWoltModalSheetPage(
  //           resizeToAvoidBottomInset: true,
  //           heroImage: Container(
  //             height: 80,
  //             decoration: BoxDecoration(
  //               color: primaryColor.withOpacity(0.1),
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(24),
  //               ),
  //             ),
  //             child: Center(
  //               child: Icon(
  //                 isMenu ? Typicons.menu : Typicons.briefcase,
  //                 size: 48,
  //                 color: primaryColor,
  //               ),
  //             ),
  //           ),
  //           pageTitle: Padding(
  //             padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  //             child: Text(
  //               isMenu ? 'افزودن آیتم منو' : 'افزودن نمونه کار',
  //               style: const TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           trailingNavBarWidget: IconButton(
  //             icon: const Icon(Icons.close, color: Colors.grey),
  //             onPressed: () => Navigator.of(modalSheetContext).pop(),
  //           ),
  //           mainContentSliversBuilder: (context) {
  //             return [
  //               SliverPadding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 24),
  //                 sliver: SliverToBoxAdapter(
  //                   child: StatefulBuilder(
  //                     builder: (context, setState) {
  //                       return Column(
  //                         mainAxisSize: MainAxisSize.min,
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           const SizedBox(height: 8),
  //                           TextField(
  //                             controller: titleController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'عنوان *',
  //                               prefixIcon: Icon(
  //                                 Typicons.pencil,
  //                                 color: Colors.blue,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                               hintText: 'عنوان آیتم را وارد کنید',
  //                             ),
  //                             autofocus: true,
  //                           ),
  //                           const SizedBox(height: 12),
  //                           TextField(
  //                             controller: descriptionController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'توضیحات',
  //                               prefixIcon: Icon(
  //                                 Typicons.doc_text,
  //                                 color: Colors.blue,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                               hintText: 'توضیحات مربوط به آیتم',
  //                             ),
  //                             maxLines: 3,
  //                           ),
  //                           const SizedBox(height: 12),
  //                           _buildImagePickerField(
  //                             currentImageUrl: imageUrlController.text.isNotEmpty
  //                                 ? imageUrlController.text
  //                                 : null,
  //                             onImageUploaded: (url) {
  //                               setState(() {
  //                                 imageUrlController.text = url;
  //                               });
  //                             },
  //                             onImageDeleted: () {
  //                               setState(() {
  //                                 imageUrlController.clear();
  //                               });
  //                             },
  //                           ),
  //                           const SizedBox(height: 12),
  //                           TextField(
  //                             controller: priceController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'قیمت (اختیاری)',
  //                               prefixIcon: Icon(
  //                                 Typicons.vcard,
  //                                 color: Colors.green,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                               hintText: 'مثال: 2000000',
  //                             ),
  //                             keyboardType: TextInputType.number,
  //                           ),
  //                           const SizedBox(height: 12),
  //                           TextField(
  //                             controller: clickUrlController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'لینک (اختیاری)',
  //                               prefixIcon: Icon(
  //                                 Typicons.link,
  //                                 color: Colors.purple,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                               hintText: 'https://example.com',
  //                             ),
  //                             keyboardType: TextInputType.url,
  //                           ),
  //                           const SizedBox(height: 12),
  //                           SwitchListTile(
  //                             title: const Text('فعال'),
  //                             subtitle: Text(
  //                               isActive ? 'فعال ✅' : 'غیرفعال ❌',
  //                             ),
  //                             value: isActive,
  //                             onChanged: (value) {
  //                               setState(() {
  //                                 isActive = value;
  //                               });
  //                             },
  //                             secondary: Icon(
  //                               isActive
  //                                   ? Typicons.check_outline
  //                                   : Typicons.cancel,
  //                               color: isActive ? Colors.green : Colors.red,
  //                             ),
  //                             contentPadding: EdgeInsets.zero,
  //                           ),
  //                           const SizedBox(height: 16),
  //                           SizedBox(
  //                             width: double.infinity,
  //                             height: 56,
  //                             child: ElevatedButton(
  //                               onPressed: () async {
  //                                 final title = titleController.text.trim();
  //                                 final imageUrl = imageUrlController.text.trim();
  //
  //                                 if (title.isEmpty && imageUrl.isEmpty) {
  //                                   _showSnackbar('خطا', 'لطفاً حداقل عنوان یا تصویر را پر کنید', isError: true);
  //                                   return;
  //                                 }
  //
  //                                 Navigator.of(modalSheetContext).pop();
  //                                 await _createItem(
  //                                   title: title,
  //                                   description: descriptionController.text.trim(),
  //                                   imageUrl: imageUrl,
  //                                   price: priceController.text.trim(),
  //                                   clickUrl: clickUrlController.text.trim(),
  //                                   isActive: isActive,
  //                                 );
  //                               },
  //                               style: ElevatedButton.styleFrom(
  //                                 backgroundColor: primaryColor,
  //                                 foregroundColor: Colors.white,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(12),
  //                                 ),
  //                               ),
  //                               child: const Text(
  //                                 'ذخیره آیتم',
  //                                 style: TextStyle(fontSize: 16),
  //                               ),
  //                             ),
  //                           ),
  //                           const SizedBox(height: 24),
  //                         ],
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ];
  //           },
  //         ),
  //       ];
  //     },
  //   );
  // }

  void _showEditItemBottomSheet(Map<String, dynamic> item) {
    final bool isMenu = widget.type == 'menu';
    final Color primaryColor = isMenu ? Colors.blue : Colors.purple;

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Icon(
                  isMenu ? Typicons.menu : Typicons.briefcase,
                  size: 48,
                  color: primaryColor,
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش آیتم',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    // ✅ اینجا از EditItemForm استفاده کن
                    child: EditItemForm(
                      item: item,
                      isMenu: isMenu,
                      primaryColor: primaryColor,
                      uploadFolder: widget.type,
                      onSave:
                          ({
                            required String title,
                            String? description,
                            String? imageUrl,
                            String? price,
                            String? clickUrl,
                            required bool isActive,
                          }) async {
                            await _updateItem(
                              documentId: item['id'],
                              title: title,
                              description: description,
                              imageUrl: imageUrl,
                              price: price,
                              clickUrl: clickUrl,
                              isActive: isActive,
                            );
                          },
                      onDelete: () async {
                        await _deleteItem(item['id']);
                      },
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // void _showEditItemBottomSheet(Map<String, dynamic> item) {
  //   final TextEditingController titleController = TextEditingController(
  //     text: item['title'] ?? '',
  //   );
  //   final TextEditingController descriptionController = TextEditingController(
  //     text: item['description'] ?? '',
  //   );
  //   final TextEditingController imageUrlController = TextEditingController(
  //     text: item['image_url'] ?? '',
  //   );
  //   final TextEditingController priceController = TextEditingController(
  //     text: item['price'] ?? '',
  //   );
  //   final TextEditingController clickUrlController = TextEditingController(
  //     text: item['click_url'] ?? '',
  //   );
  //   bool isActive = item['is_active'] ?? false;
  //   bool isMenu = widget.type == 'menu';
  //   final Color primaryColor = isMenu ? Colors.blue : Colors.purple;
  //
  //   WoltModalSheet.show<void>(
  //     context: context,
  //     modalTypeBuilder: (context) {
  //       final width = MediaQuery.sizeOf(context).width;
  //       if (width < 524) {
  //         return const WoltBottomSheetType().copyWith(
  //           showDragHandle: true,
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  //           ),
  //         );
  //       } else {
  //         return const WoltDialogType().copyWith(
  //           barrierDismissible: true,
  //           forceMaxHeight: false,
  //           shapeBorder: const RoundedRectangleBorder(
  //             borderRadius: BorderRadius.all(Radius.circular(28)),
  //           ),
  //         );
  //       }
  //     },
  //     pageListBuilder: (modalSheetContext) {
  //       return [
  //         SliverWoltModalSheetPage(
  //           resizeToAvoidBottomInset: true,
  //           heroImage: Container(
  //             height: 80,
  //             decoration: BoxDecoration(
  //               color: primaryColor.withOpacity(0.1),
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(24),
  //               ),
  //             ),
  //             child: Center(
  //               child: Icon(
  //                 isMenu ? Typicons.menu : Typicons.briefcase,
  //                 size: 48,
  //                 color: primaryColor,
  //               ),
  //             ),
  //           ),
  //           pageTitle: const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
  //             child: Text(
  //               'ویرایش آیتم',
  //               style: TextStyle(
  //                 fontSize: 22,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           trailingNavBarWidget: IconButton(
  //             icon: const Icon(Icons.close, color: Colors.grey),
  //             onPressed: () => Navigator.of(modalSheetContext).pop(),
  //           ),
  //           mainContentSliversBuilder: (context) {
  //             return [
  //               SliverPadding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 24),
  //                 sliver: SliverToBoxAdapter(
  //                   child: StatefulBuilder(
  //                     builder: (context, setState) {
  //                       return Column(
  //                         mainAxisSize: MainAxisSize.min,
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           const SizedBox(height: 8),
  //                           TextField(
  //                             controller: titleController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'عنوان',
  //                               prefixIcon: Icon(
  //                                 Typicons.pencil,
  //                                 color: Colors.blue,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                             ),
  //                           ),
  //                           const SizedBox(height: 12),
  //                           TextField(
  //                             controller: descriptionController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'توضیحات',
  //                               prefixIcon: Icon(
  //                                 Typicons.doc_text,
  //                                 color: Colors.blue,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                             ),
  //                             maxLines: 3,
  //                           ),
  //                           const SizedBox(height: 12),
  //                           _buildImagePickerField(
  //                             currentImageUrl: imageUrlController.text.isNotEmpty
  //                                 ? imageUrlController.text
  //                                 : null,
  //                             onImageUploaded: (url) {
  //                               setState(() {
  //                                 imageUrlController.text = url;
  //                               });
  //                             },
  //                             onImageDeleted: () {
  //                               setState(() {
  //                                 imageUrlController.clear();
  //                               });
  //                             },
  //                           ),
  //                           const SizedBox(height: 12),
  //                           TextField(
  //                             controller: priceController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'قیمت',
  //                               prefixIcon: Icon(
  //                                 Typicons.vcard,
  //                                 color: Colors.green,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                             ),
  //                             keyboardType: TextInputType.number,
  //                           ),
  //                           const SizedBox(height: 12),
  //                           TextField(
  //                             controller: clickUrlController,
  //                             decoration: const InputDecoration(
  //                               labelText: 'لینک',
  //                               prefixIcon: Icon(
  //                                 Typicons.link,
  //                                 color: Colors.purple,
  //                               ),
  //                               border: OutlineInputBorder(),
  //                             ),
  //                           ),
  //                           const SizedBox(height: 12),
  //                           SwitchListTile(
  //                             title: const Text('فعال'),
  //                             subtitle: Text(
  //                               isActive ? 'فعال ✅' : 'غیرفعال ❌',
  //                             ),
  //                             value: isActive,
  //                             onChanged: (value) {
  //                               setState(() {
  //                                 isActive = value;
  //                               });
  //                             },
  //                             secondary: Icon(
  //                               isActive
  //                                   ? Typicons.check_outline
  //                                   : Typicons.cancel,
  //                               color: isActive ? Colors.green : Colors.red,
  //                             ),
  //                             contentPadding: EdgeInsets.zero,
  //                           ),
  //                           const SizedBox(height: 16),
  //                           Row(
  //                             children: [
  //                               Expanded(
  //                                 child: ElevatedButton(
  //                                   onPressed: () async {
  //                                     final title = titleController.text.trim();
  //                                     final description = descriptionController.text.trim();
  //                                     final imageUrl = imageUrlController.text.trim();
  //                                     final price = priceController.text.trim();
  //                                     final clickUrl = clickUrlController.text.trim();
  //
  //                                     if (title.isEmpty &&
  //                                         description.isEmpty &&
  //                                         imageUrl.isEmpty &&
  //                                         price.isEmpty &&
  //                                         clickUrl.isEmpty) {
  //                                       _showSnackbar('خطا', 'لطفاً حداقل یکی از فیلدها را پر کنید', isError: true);
  //                                       return;
  //                                     }
  //
  //                                     Navigator.of(modalSheetContext).pop();
  //                                     await _updateItem(
  //                                       documentId: item['id'],
  //                                       title: title,
  //                                       description: description.isEmpty ? null : description,
  //                                       imageUrl: imageUrl.isEmpty ? null : imageUrl,
  //                                       price: price.isEmpty ? null : price,
  //                                       clickUrl: clickUrl.isEmpty ? null : clickUrl,
  //                                       isActive: isActive,
  //                                     );
  //                                   },
  //                                   style: ElevatedButton.styleFrom(
  //                                     shape: RoundedRectangleBorder(
  //                                       borderRadius: BorderRadius.circular(12),
  //                                     ),
  //                                   ),
  //                                   child: const Text('ذخیره تغییرات'),
  //                                 ),
  //                               ),
  //                               const SizedBox(width: 12),
  //                               Expanded(
  //                                 child: ElevatedButton(
  //                                   onPressed: () async {
  //                                     Navigator.of(modalSheetContext).pop();
  //                                     await _deleteItem(item['id']);
  //                                   },
  //                                   style: ElevatedButton.styleFrom(
  //                                     backgroundColor: Colors.red,
  //                                     foregroundColor: Colors.white,
  //                                     shape: RoundedRectangleBorder(
  //                                       borderRadius: BorderRadius.circular(12),
  //                                     ),
  //                                   ),
  //                                   child: const Text('حذف'),
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                           const SizedBox(height: 24),
  //                         ],
  //                       );
  //                     },
  //                   ),
  //                 ),
  //               ),
  //             ];
  //           },
  //         ),
  //       ];
  //     },
  //   );
  // }
  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('خطا در باز کردن لینک'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('آدرس لینک نامعتبر است'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _createItem({
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    required bool isActive,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final newItem = await AppwriteService.createCategoryItem(
        profileCategoryId: widget.categoryId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        price: price,
        clickUrl: clickUrl,
        isActive: isActive,
      );

      if (newItem != null) {
        setState(() {
          _items.add(newItem);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ آیتم با موفقیت اضافه شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در افزودن آیتم'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _updateItem({
    required String documentId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    required bool isActive,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateCategoryItem(
        documentId: documentId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        price: price,
        clickUrl: clickUrl,
        isActive: isActive,
      );

      if (success) {
        setState(() {
          final index = _items.indexWhere((i) => i['id'] == documentId);
          if (index != -1) {
            _items[index]['title'] = title;
            _items[index]['description'] = description;
            _items[index]['image_url'] = imageUrl;
            _items[index]['price'] = price;
            _items[index]['click_url'] = clickUrl;
            _items[index]['is_active'] = isActive;
          }
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ آیتم با موفقیت ویرایش شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در ویرایش آیتم'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteItem(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.deleteCategoryItem(documentId);

      if (success) {
        setState(() {
          _items.removeWhere((i) => i['id'] == documentId);
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ آیتم با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ خطا در حذف آیتم'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMenu = widget.type == 'menu';
    final Color primaryColor = isMenu
        ? Colors.blue.shade700
        : Colors.purple.shade700;

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.categoryName,
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw),
            onPressed: _loadData,
            tooltip: 'به‌روزرسانی',
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isMenu ? Typicons.menu : Typicons.briefcase,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'هیچ آیتمی در این دسته‌بندی وجود ندارد',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'روی دکمه + پایین صفحه کلیک کنید',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final isActive = item['is_active'] ?? false;
                final hasImage =
                    item['image_url'] != null && item['image_url']!.isNotEmpty;
                final hasDescription =
                    item['description'] != null &&
                    item['description']!.isNotEmpty;
                final hasPrice =
                    item['price'] != null && item['price']!.isNotEmpty;
                final hasClickUrl =
                    item['click_url'] != null && item['click_url']!.isNotEmpty;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isActive
                        ? BorderSide(color: Colors.green.shade300, width: 2)
                        : BorderSide(color: Colors.red.shade300, width: 2),
                  ),
                  child: ListTile(
                    leading: hasImage
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item['image_url']!,
                              height: 50,
                              width: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    isMenu ? Typicons.menu : Typicons.briefcase,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          )
                        : Container(
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isMenu ? Typicons.menu : Typicons.briefcase,
                              color: Colors.grey,
                            ),
                          ),
                    title: Text(
                      item['title'] ?? 'بدون عنوان',
                      style: TextStyle(
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasDescription)
                          Text(
                            item['description']!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        if (hasPrice)
                          Text(
                            '💰 ${item['price']}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        if (hasClickUrl)
                          GestureDetector(
                            onTap: () => _launchUrl(item['click_url']!),
                            child: Text(
                              '🔗 ${item['click_url']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        Text(
                          isActive ? 'فعال ✅' : 'غیرفعال ❌',
                          style: TextStyle(
                            fontSize: 11,
                            color: isActive ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasClickUrl)
                          IconButton(
                            icon: const Icon(Typicons.link, color: Colors.blue),
                            onPressed: () => _launchUrl(item['click_url']!),
                            tooltip: 'باز کردن لینک',
                          ),
                        IconButton(
                          icon: const Icon(
                            Typicons.pencil,
                            color: Colors.orange,
                          ),
                          onPressed: () => _showEditItemBottomSheet(item),
                          tooltip: 'ویرایش',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemBottomSheet,
        backgroundColor: primaryColor,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }
}

class _ImagePickerField extends StatelessWidget {
  final String? currentImageUrl;
  final String uploadFolder;
  final ValueChanged<String> onImageUploaded;
  final VoidCallback onImageDeleted;

  const _ImagePickerField({
    required this.currentImageUrl,
    required this.uploadFolder,
    required this.onImageUploaded,
    required this.onImageDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = currentImageUrl != null && currentImageUrl!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '🖼️ تصویر',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (hasImage)
                TextButton.icon(
                  onPressed: onImageDeleted,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 16,
                  ),
                  label: const Text(
                    'حذف عکس',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ImagePickerWithUpload(
            initialImageUrl: currentImageUrl,
            onImageUploaded: onImageUploaded,
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            placeHolderIcon: Icons.image_outlined,
            uploadFolder: uploadFolder,
          ),
          const SizedBox(height: 4),
          Text(
            hasImage
                ? '✅ عکس انتخاب شده است - برای تغییر کلیک کنید'
                : 'برای انتخاب تصویر کلیک کنید',
            style: TextStyle(
              fontSize: 11,
              color: hasImage ? Colors.green.shade700 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class AddItemForm extends StatefulWidget {
  final bool isMenu;
  final Color primaryColor;
  final String uploadFolder;
  final Future<void> Function({
    required String title,
    required String description,
    required String imageUrl,
    required String price,
    required String clickUrl,
    required bool isActive,
  })
  onSave;

  const AddItemForm({
    super.key,
    required this.isMenu,
    required this.primaryColor,
    required this.uploadFolder,
    required this.onSave,
  });

  @override
  State<AddItemForm> createState() => _AddItemFormState();
}

class _AddItemFormState extends State<AddItemForm> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController imageUrlController;
  late final TextEditingController priceController;
  late final TextEditingController clickUrlController;

  bool isActive = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController();
    descriptionController = TextEditingController();
    imageUrlController = TextEditingController();
    priceController = TextEditingController();
    clickUrlController = TextEditingController();
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
    priceController.dispose();
    clickUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = titleController.text.trim();
    final imageUrl = imageUrlController.text.trim();

    if (title.isEmpty && imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً حداقل عنوان یا تصویر را پر کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(
      title: title,
      description: descriptionController.text.trim(),
      imageUrl: imageUrl,
      price: priceController.text.trim(),
      clickUrl: clickUrlController.text.trim(),
      isActive: isActive,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: 'عنوان *',
            prefixIcon: Icon(Icons.edit, color: Colors.blue),
            border: OutlineInputBorder(),
            hintText: 'عنوان آیتم را وارد کنید',
          ),
          autofocus: true,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: descriptionController,
          decoration: const InputDecoration(
            labelText: 'توضیحات',
            prefixIcon: Icon(Icons.description_outlined, color: Colors.blue),
            border: OutlineInputBorder(),
            hintText: 'توضیحات مربوط به آیتم',
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        _ImagePickerField(
          currentImageUrl: imageUrlController.text.isNotEmpty
              ? imageUrlController.text
              : null,
          uploadFolder: widget.uploadFolder,
          onImageUploaded: (url) =>
              setState(() => imageUrlController.text = url),
          onImageDeleted: () => setState(() => imageUrlController.clear()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: priceController,
          decoration: const InputDecoration(
            labelText: 'قیمت (اختیاری)',
            prefixIcon: Icon(Icons.payments_outlined, color: Colors.green),
            border: OutlineInputBorder(),
            hintText: 'مثال: 2000000',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: clickUrlController,
          decoration: const InputDecoration(
            labelText: 'لینک (اختیاری)',
            prefixIcon: Icon(Icons.link, color: Colors.purple),
            border: OutlineInputBorder(),
            hintText: 'https://example.com',
          ),
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('فعال'),
          subtitle: Text(isActive ? 'فعال ✅' : 'غیرفعال ❌'),
          value: isActive,
          onChanged: (value) => setState(() => isActive = value),
          secondary: Icon(
            isActive ? Icons.check_circle : Icons.cancel,
            color: isActive ? Colors.green : Colors.red,
          ),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('ذخیره آیتم', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class EditItemForm extends StatefulWidget {
  final Map<String, dynamic> item;
  final bool isMenu;
  final Color primaryColor;
  final String uploadFolder;
  final Future<void> Function({
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    required bool isActive,
  })
  onSave;
  final Future<void> Function() onDelete;

  const EditItemForm({
    super.key,
    required this.item,
    required this.isMenu,
    required this.primaryColor,
    required this.uploadFolder,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditItemForm> createState() => _EditItemFormState();
}

class _EditItemFormState extends State<EditItemForm> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController imageUrlController;
  late final TextEditingController priceController;
  late final TextEditingController clickUrlController;
  late bool isActive;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.item['title'] ?? '');
    descriptionController = TextEditingController(
      text: widget.item['description'] ?? '',
    );
    imageUrlController = TextEditingController(
      text: widget.item['image_url'] ?? '',
    );
    priceController = TextEditingController(text: widget.item['price'] ?? '');
    clickUrlController = TextEditingController(
      text: widget.item['click_url'] ?? '',
    );
    isActive = widget.item['is_active'] ?? false;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
    priceController.dispose();
    clickUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final imageUrl = imageUrlController.text.trim();
    final price = priceController.text.trim();
    final clickUrl = clickUrlController.text.trim();

    if (title.isEmpty &&
        description.isEmpty &&
        imageUrl.isEmpty &&
        price.isEmpty &&
        clickUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً حداقل یکی از فیلدها را پر کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context);
    await widget.onSave(
      title: title,
      description: description.isEmpty ? null : description,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
      price: price.isEmpty ? null : price,
      clickUrl: clickUrl.isEmpty ? null : clickUrl,
      isActive: isActive,
    );
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: 'عنوان',
            prefixIcon: Icon(Icons.edit, color: Colors.blue),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: descriptionController,
          decoration: const InputDecoration(
            labelText: 'توضیحات',
            prefixIcon: Icon(Icons.description_outlined, color: Colors.blue),
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        _ImagePickerField(
          currentImageUrl: imageUrlController.text.isNotEmpty
              ? imageUrlController.text
              : null,
          uploadFolder: widget.uploadFolder,
          onImageUploaded: (url) =>
              setState(() => imageUrlController.text = url),
          onImageDeleted: () => setState(() => imageUrlController.clear()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: priceController,
          decoration: const InputDecoration(
            labelText: 'قیمت',
            prefixIcon: Icon(Icons.payments_outlined, color: Colors.green),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: clickUrlController,
          decoration: const InputDecoration(
            labelText: 'لینک',
            prefixIcon: Icon(Icons.link, color: Colors.purple),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('فعال'),
          subtitle: Text(isActive ? 'فعال ✅' : 'غیرفعال ❌'),
          value: isActive,
          onChanged: (value) => setState(() => isActive = value),
          secondary: Icon(
            isActive ? Icons.check_circle : Icons.cancel,
            color: isActive ? Colors.green : Colors.red,
          ),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class AddCategoryForm extends StatefulWidget {
  final String hintText;
  final Color primaryColor;
  final Future<void> Function(String name) onSave;

  const AddCategoryForm({
    super.key,
    required this.hintText,
    required this.primaryColor,
    required this.onSave,
  });

  @override
  State<AddCategoryForm> createState() => _AddCategoryFormState();
}

class _AddCategoryFormState extends State<AddCategoryForm> {
  late final TextEditingController nameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً نام دسته‌بندی را وارد کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(name);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'نام دسته‌بندی',
            prefixIcon: Icon(Icons.label_outline, color: widget.primaryColor),
            border: const OutlineInputBorder(),
            hintText: widget.hintText,
          ),
          autofocus: true,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('افزودن', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class EditCategoryForm extends StatefulWidget {
  final Map<String, dynamic> category;
  final Color primaryColor;
  final Future<void> Function(String name, bool isActive) onSave;
  final Future<void> Function() onDelete;

  const EditCategoryForm({
    super.key,
    required this.category,
    required this.primaryColor,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditCategoryForm> createState() => _EditCategoryFormState();
}

class _EditCategoryFormState extends State<EditCategoryForm> {
  late final TextEditingController nameController;
  late bool isActive;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(
      text: widget.category['name_fa'] ?? '',
    );
    isActive = widget.category['is_active'] ?? false;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً نام دسته‌بندی را وارد کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    Navigator.pop(context);
    await widget.onSave(name, isActive);
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'نام دسته‌بندی',
            prefixIcon: Icon(Icons.label_outline, color: widget.primaryColor),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('فعال'),
          subtitle: Text(isActive ? 'فعال ✅' : 'غیرفعال ❌'),
          value: isActive,
          onChanged: (value) => setState(() => isActive = value),
          secondary: Icon(
            isActive ? Icons.check_circle : Icons.cancel,
            color: isActive ? Colors.green : Colors.red,
          ),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class CreateBankCardForm extends StatefulWidget {
  final Map<String, dynamic> bank;
  final int existingCount;
  final String initialFullname;
  final Future<void> Function({
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  })
  onSave;

  const CreateBankCardForm({
    super.key,
    required this.bank,
    required this.existingCount,
    required this.initialFullname,
    required this.onSave,
  });

  @override
  State<CreateBankCardForm> createState() => _CreateBankCardFormState();
}

class _CreateBankCardFormState extends State<CreateBankCardForm> {
  late final TextEditingController cardNumberController;
  late final TextEditingController shabaController;
  late final TextEditingController fullnameController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    cardNumberController = TextEditingController();
    shabaController = TextEditingController();
    fullnameController = TextEditingController(text: widget.initialFullname);
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    shabaController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطا: $message'), backgroundColor: Colors.red),
    );
  }

  Future<void> _handleSave() async {
    final cardNumber = cardNumberController.text.trim();
    final shaba = shabaController.text.trim();
    final fullname = fullnameController.text.trim();

    if (cardNumber.isEmpty) return _showError('لطفاً شماره کارت را وارد کنید');
    if (shaba.isEmpty) return _showError('لطفاً شماره شبا را وارد کنید');
    if (fullname.isEmpty) return _showError('لطفاً نام کامل را وارد کنید');

    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(
      cardNumber: cardNumber,
      shabaNumber: shaba,
      fullname: fullname,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (widget.existingCount > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: Text(
                'تعداد کارت‌های این بانک: ${widget.existingCount}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
          ),
        TextField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: 'شماره کارت',
            prefixIcon: Icon(Icons.credit_card, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: 6104-3386-8921-2872',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: shabaController,
          decoration: const InputDecoration(
            labelText: 'شماره شبا',
            prefixIcon: Icon(Icons.badge, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: IR160120010000005060632627',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fullnameController,
          decoration: const InputDecoration(
            labelText: 'نام کامل',
            prefixIcon: Icon(Icons.person, color: Colors.amber),
            border: OutlineInputBorder(),
            hintText: 'مثال: میلاد حیدرلو',
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('افزودن کارت', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class EditBankCardForm extends StatefulWidget {
  final Map<String, dynamic> card;
  final Future<void> Function({
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  })
  onSave;
  final Future<void> Function() onDelete;

  const EditBankCardForm({
    super.key,
    required this.card,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditBankCardForm> createState() => _EditBankCardFormState();
}

class _EditBankCardFormState extends State<EditBankCardForm> {
  late final TextEditingController cardNumberController;
  late final TextEditingController shabaController;
  late final TextEditingController fullnameController;

  @override
  void initState() {
    super.initState();
    cardNumberController = TextEditingController(
      text: widget.card['card_number'] ?? '',
    );
    shabaController = TextEditingController(
      text: widget.card['shaba_number'] ?? '',
    );
    fullnameController = TextEditingController(
      text: widget.card['fullname'] ?? '',
    );
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    shabaController.dispose();
    fullnameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final cardNumber = cardNumberController.text.trim();
    if (cardNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً شماره کارت را وارد کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    Navigator.pop(context);
    await widget.onSave(
      cardNumber: cardNumber,
      shabaNumber: shabaController.text.trim(),
      fullname: fullnameController.text.trim(),
    );
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        TextField(
          controller: cardNumberController,
          decoration: const InputDecoration(
            labelText: 'شماره کارت',
            prefixIcon: Icon(Icons.credit_card, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: shabaController,
          decoration: const InputDecoration(
            labelText: 'شماره شبا',
            prefixIcon: Icon(Icons.badge, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: fullnameController,
          decoration: const InputDecoration(
            labelText: 'نام کامل',
            prefixIcon: Icon(Icons.person, color: Colors.amber),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class CreateLinkForm extends StatefulWidget {
  final Map<String, dynamic> category;
  final int existingCount;
  final String typeLabel;
  final Future<bool> Function() checkArvanConfig;
  final Future<void> Function({
    required String nameFa,
    required String linkUrl,
    required String iconUrl,
  })
  onSave;

  const CreateLinkForm({
    super.key,
    required this.category,
    required this.existingCount,
    required this.typeLabel,
    required this.checkArvanConfig,
    required this.onSave,
  });

  @override
  State<CreateLinkForm> createState() => _CreateLinkFormState();
}

class _CreateLinkFormState extends State<CreateLinkForm> {
  late final TextEditingController nameController;
  late final TextEditingController linkController;
  late final bool isCustom;

  String uploadedImageUrl = '';
  bool useCustomImage = false;
  bool hasArvanConfig = false; // ✅ حالا با setState به‌روزرسانی می‌شه
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    isCustom = widget.category['type'] == 'custom';

    final initialName = widget.existingCount > 0
        ? '${widget.category['name_fa']} ${widget.existingCount + 1}'
        : (widget.category['name_fa'] ?? '');
    nameController = TextEditingController(text: initialName);
    linkController = TextEditingController();

    widget.checkArvanConfig().then((value) {
      if (mounted) setState(() => hasArvanConfig = value);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    linkController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطا: $message'), backgroundColor: Colors.red),
    );
  }

  Future<void> _handleSave() async {
    final newName = nameController.text.trim();
    final newLink = linkController.text.trim();

    if (newName.isEmpty) return _showError('لطفاً نام فارسی را وارد کنید');
    if (newLink.isEmpty) return _showError('لطفاً آدرس لینک را وارد کنید');
    if (isCustom &&
        useCustomImage &&
        hasArvanConfig &&
        uploadedImageUrl.isEmpty) {
      return _showError('لطفاً عکس را آپلود کنید');
    }

    final finalImageUrl =
        (isCustom &&
            useCustomImage &&
            hasArvanConfig &&
            uploadedImageUrl.isNotEmpty)
        ? uploadedImageUrl
        : (widget.category['icon_url'] ?? '');

    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(
      nameFa: newName,
      linkUrl: newLink,
      iconUrl: finalImageUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                'تعداد لینک‌های ساخته شده: ${widget.existingCount}',
                style: const TextStyle(fontSize: 12, color: Colors.blue),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (isCustom) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: hasArvanConfig
                  ? Colors.blue.shade50
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasArvanConfig
                    ? Colors.blue.shade200
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasArvanConfig
                          ? (useCustomImage ? Icons.check_circle : Icons.cancel)
                          : Icons.warning,
                      color: hasArvanConfig
                          ? (useCustomImage ? Colors.green : Colors.grey)
                          : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasArvanConfig
                            ? 'آپلود عکس شخصی روی Arvan Cloud'
                            : '⚠️ تنظیمات Arvan یافت نشد',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: hasArvanConfig
                              ? (useCustomImage
                                    ? FontWeight.bold
                                    : FontWeight.normal)
                              : FontWeight.normal,
                          color: hasArvanConfig
                              ? (useCustomImage
                                    ? Colors.green.shade700
                                    : Colors.grey.shade700)
                              : Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasArvanConfig) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'فعال کردن آپلود عکس',
                        style: TextStyle(fontSize: 13),
                      ),
                      Switch(
                        value: useCustomImage,
                        onChanged: (value) {
                          setState(() {
                            useCustomImage = value;
                            if (!value) uploadedImageUrl = '';
                          });
                        },
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (useCustomImage && hasArvanConfig) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🖼️ انتخاب عکس از دستگاه',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  ImagePickerWithUpload(
                    initialImageUrl: uploadedImageUrl.isNotEmpty
                        ? uploadedImageUrl
                        : null,
                    onImageUploaded: (url) =>
                        setState(() => uploadedImageUrl = url),
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    placeHolderIcon: Icons.cloud_outlined,
                    uploadFolder: 'custom_links',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'برای انتخاب یا آپلود عکس کلیک کنید',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  if (uploadedImageUrl.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '✅ عکس آپلود شد',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'نام فارسی',
            prefixIcon: Icon(Icons.edit, color: Colors.blue),
            border: OutlineInputBorder(),
            hintText: 'مثال: اینستاگرام من',
          ),
          autofocus: true,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: linkController,
          decoration: const InputDecoration(
            labelText: 'آدرس لینک',
            prefixIcon: Icon(Icons.link, color: Colors.blue),
            border: OutlineInputBorder(),
            hintText: 'مثال: https://instagram.com/username',
          ),
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Icon(Icons.label_outline, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'نوع: ${widget.typeLabel}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('ایجاد لینک', style: TextStyle(fontSize: 16)),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class EditLinkForm extends StatefulWidget {
  final Map<String, dynamic> link;
  final String defaultCustomIconUrl;
  final Future<bool> Function() checkArvanConfig;
  final Future<void> Function({
    required String nameFa,
    required String linkUrl,
    required String iconUrl,
  })
  onSave;
  final Future<void> Function() onDelete;

  const EditLinkForm({
    super.key,
    required this.link,
    required this.defaultCustomIconUrl,
    required this.checkArvanConfig,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditLinkForm> createState() => _EditLinkFormState();
}

class _EditLinkFormState extends State<EditLinkForm> {
  late final TextEditingController nameController;
  late final TextEditingController linkController;
  late final bool isCustom;

  late String uploadedImageUrl;
  bool useCustomImage = false;
  bool hasArvanConfig = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.link['name_fa'] ?? '');
    linkController = TextEditingController(text: widget.link['link_url'] ?? '');

    isCustom = widget.link['type'] == 'custom';
    uploadedImageUrl = widget.link['icon_url'] ?? '';

    if (isCustom &&
        widget.link['icon_url'] != widget.defaultCustomIconUrl &&
        (widget.link['icon_url']?.isNotEmpty ?? false)) {
      useCustomImage = true;
    }

    widget.checkArvanConfig().then((value) {
      if (mounted) setState(() => hasArvanConfig = value);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    linkController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطا: $message'), backgroundColor: Colors.red),
    );
  }

  Future<void> _handleSave() async {
    final newName = nameController.text.trim();
    final newLink = linkController.text.trim();

    if (newName.isEmpty) return _showError('لطفاً نام فارسی را وارد کنید');
    if (newLink.isEmpty) return _showError('لطفاً آدرس لینک را وارد کنید');
    if (isCustom &&
        useCustomImage &&
        hasArvanConfig &&
        uploadedImageUrl.isEmpty) {
      return _showError('لطفاً عکس را آپلود کنید');
    }

    final finalImageUrl =
        (isCustom &&
            useCustomImage &&
            hasArvanConfig &&
            uploadedImageUrl.isNotEmpty)
        ? uploadedImageUrl
        : (widget.link['icon_url'] ?? '');

    Navigator.pop(context);
    await widget.onSave(
      nameFa: newName,
      linkUrl: newLink,
      iconUrl: finalImageUrl,
    );
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (isCustom) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: hasArvanConfig
                  ? Colors.blue.shade50
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasArvanConfig
                    ? Colors.blue.shade200
                    : Colors.grey.shade300,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasArvanConfig
                          ? (useCustomImage ? Icons.check_circle : Icons.cancel)
                          : Icons.warning,
                      color: hasArvanConfig
                          ? (useCustomImage ? Colors.green : Colors.grey)
                          : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasArvanConfig
                            ? 'آپلود عکس شخصی روی Arvan Cloud'
                            : '⚠️ تنظیمات Arvan یافت نشد',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: hasArvanConfig
                              ? (useCustomImage
                                    ? FontWeight.bold
                                    : FontWeight.normal)
                              : FontWeight.normal,
                          color: hasArvanConfig
                              ? (useCustomImage
                                    ? Colors.green.shade700
                                    : Colors.grey.shade700)
                              : Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasArvanConfig) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'فعال کردن آپلود عکس',
                        style: TextStyle(fontSize: 13),
                      ),
                      // ✅ قبلاً این Switch بدون setState بود و اصلاً کار نمی‌کرد
                      Switch(
                        value: useCustomImage,
                        onChanged: (value) {
                          setState(() {
                            useCustomImage = value;
                            uploadedImageUrl = value
                                ? (widget.link['icon_url'] ?? '')
                                : widget.defaultCustomIconUrl;
                          });
                        },
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (useCustomImage && hasArvanConfig) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🖼️ انتخاب عکس از دستگاه',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  ImagePickerWithUpload(
                    initialImageUrl: uploadedImageUrl.isNotEmpty
                        ? uploadedImageUrl
                        : null,
                    onImageUploaded: (url) =>
                        setState(() => uploadedImageUrl = url),
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    placeHolderIcon: Icons.cloud_outlined,
                    uploadFolder: 'custom_links',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'برای انتخاب یا آپلود عکس کلیک کنید',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                  if (uploadedImageUrl.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '✅ عکس آپلود شد',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'نام فارسی',
            prefixIcon: Icon(Icons.edit, color: Colors.blue),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: linkController,
          decoration: const InputDecoration(
            labelText: 'آدرس لینک',
            prefixIcon: Icon(Icons.link, color: Colors.blue),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.visibility_outlined,
                size: 16,
                color: Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                'بازدید: ${widget.link['visit'] ?? 0}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _handleSave,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('ذخیره تغییرات'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _handleDelete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('حذف'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class WorkingHoursScreen extends StatefulWidget {
  const WorkingHoursScreen({super.key});

  @override
  State<WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _WorkingHoursScreenState extends State<WorkingHoursScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _isLoading = false;
  bool _isInitializing = false;
  bool _hasShownDeleteDialog = false;

  // ============================================================
  // متغیرهای ساعات کاری
  // ============================================================
  List<Map<String, dynamic>> _workingHours = [];

  // ============================================================
  // متغیرهای نوبت‌ها (appointments) با پیجینگ
  // ============================================================
  List<Map<String, dynamic>> _appointments = [];
  List<Map<String, dynamic>> _filteredAppointments = [];

  // متغیرهای پیجینگ
  int _currentPage = 0;
  int _totalDocuments = 0;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;
  final int _limit = 20;

  final Map<String, String> _days = {
    '1': 'شنبه',
    '2': 'یک‌شنبه',
    '3': 'دوشنبه',
    '4': 'سه‌شنبه',
    '5': 'چهارشنبه',
    '6': 'پنج‌شنبه',
    '7': 'جمعه',
  };

  // ============================================================
  // لیست گزینه‌ها برای هر فیلد
  // ============================================================

  final List<int> _slotDurationOptions = [
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
    70,
    80,
    90,
    100,
    110,
    120,
  ];

  final List<int> _breakDurationOptions = [
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
    70,
    80,
    90,
    100,
    110,
    120,
  ];

  final List<int> _slotGapOptions = [
    0,
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
  ];

  final List<int> _breakAfterSlotsOptions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkAndLoadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _hasDuplicateDays() {
    final Set<String> days = {};
    for (final hour in _workingHours) {
      final dayKey = hour['day_of_week']?.toString() ?? '';
      if (dayKey.isNotEmpty) {
        if (days.contains(dayKey)) {
          return true;
        }
        days.add(dayKey);
      }
    }
    return false;
  }

  Future<void> _checkAndLoadData() async {
    print('🔍 _checkAndLoadData: START');
    setState(() {
      _isLoading = true;
    });

    try {
      final hours = await AppwriteService.getWorkingHours(
        SharedPrefManager.userId,
      );
      print('📊 _checkAndLoadData: hours count = ${hours.length}');

      if (hours.isEmpty) {
        print('📊 _checkAndLoadData: hours is EMPTY');
        setState(() {
          _workingHours = [];
          _isLoading = false;
          _isInitializing = false;
          _hasShownDeleteDialog = false;
        });
      } else {
        print('📊 _checkAndLoadData: loading data...');
        await _loadData();
        print(
          '📊 _checkAndLoadData: _hasShownDeleteDialog = $_hasShownDeleteDialog',
        );
        print(
          '📊 _checkAndLoadData: _hasDuplicateDays() = ${_hasDuplicateDays()}',
        );

        // ✅ این خط رو حذف کن - دیگه ریست نکن
        // _hasShownDeleteDialog = false;
        if (_hasDuplicateDays() && !_hasShownDeleteDialog) {
          print(
            '📊 _checkAndLoadData: ✅ calling _showDeleteDuplicateDaysDialog',
          );
          _showDeleteDuplicateDaysDialog();
        } else {
          print('📊 _checkAndLoadData: ❌ NOT calling dialog');
          print('   - hasDuplicate: ${_hasDuplicateDays()}');
          print('   - !_hasShownDeleteDialog: ${!_hasShownDeleteDialog}');
        }
      }
    } catch (e) {
      print('❌ _checkAndLoadData: ERROR = $e');
      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
      _showSnackbar('خطا', 'خطا در بررسی داده‌ها: $e', isError: true);
    }
    print('🔍 _checkAndLoadData: END');
  }

  Future<void> _showDeleteDuplicateDaysDialog() async {
    print('🔍 _showDeleteDuplicateDaysDialog: START');
    print('   _hasShownDeleteDialog = $_hasShownDeleteDialog');

    if (_hasShownDeleteDialog) {
      print('🔍 _showDeleteDuplicateDaysDialog: ❌ ALREADY DELETED, RETURN');
      return;
    }

    final Map<String, List<Map<String, dynamic>>> groupedDays = {};
    for (final hour in _workingHours) {
      final dayKey = hour['day_of_week']?.toString() ?? '';
      if (dayKey.isNotEmpty) {
        groupedDays.putIfAbsent(dayKey, () => []).add(hour);
      }
    }

    final List<String> duplicateDays = [];
    for (final entry in groupedDays.entries) {
      if (entry.value.length > 1) {
        duplicateDays.add(_days[entry.key] ?? entry.key);
      }
    }

    print('   duplicateDays = $duplicateDays');

    if (duplicateDays.isEmpty) {
      print('🔍 _showDeleteDuplicateDaysDialog: ✅ NO DUPLICATES, setting true');
      _hasShownDeleteDialog = true;
      return;
    }

    final confirm = await WoltModalSheet.show<bool>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.warning, size: 48, color: Colors.orange),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'روزهای تکراری!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(false),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'روزهای تکراری زیر در ساعات کاری شما وجود دارد:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...duplicateDays.map(
                          (day) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Typicons.cancel_circled,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    day,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(Typicons.info, color: Colors.blue, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '💡 با حذف، فقط یک نسخه از هر روز باقی می‌ماند.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Typicons.warning,
                                color: Colors.red,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '⚠️ آیا مایل به حذف روزهای تکراری هستید؟',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  foregroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'حذف تکراری‌ها',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );

    print('🔍 _showDeleteDuplicateDaysDialog: confirm = $confirm');

    if (confirm != true) {
      print('🔍 _showDeleteDuplicateDaysDialog: ❌ USER CANCELLED');
      return;
    }

    print('🔍 _showDeleteDuplicateDaysDialog: ✅ USER CONFIRMED, deleting...');
    setState(() {
      _isLoading = true;
    });

    try {
      int deletedCount = 0;
      final Set<String> keptDays = {};
      final List<String> idsToDelete = [];

      final sortedHours = List<Map<String, dynamic>>.from(_workingHours)
        ..sort(
          (a, b) =>
              (a['day_of_week'] ?? '0').compareTo(b['day_of_week'] ?? '0'),
        );

      for (final hour in sortedHours) {
        final dayKey = hour['day_of_week']?.toString() ?? '';
        if (keptDays.contains(dayKey)) {
          idsToDelete.add(hour['id']);
        } else {
          keptDays.add(dayKey);
        }
      }

      print('🔍 _showDeleteDuplicateDaysDialog: idsToDelete = $idsToDelete');

      // ✅ حذف از دیتابیس
      for (final id in idsToDelete) {
        final success = await AppwriteService.deleteWorkingHour(id);
        if (success) {
          deletedCount++;
        }
      }

      print('🔍 _showDeleteDuplicateDaysDialog: deletedCount = $deletedCount');

      // ✅ به‌روزرسانی لیست محلی - حذف آیتم‌های تکراری
      final Set<String> keptDaySet = {};
      final List<Map<String, dynamic>> newWorkingHours = [];

      for (final hour in _workingHours) {
        final dayKey = hour['day_of_week']?.toString() ?? '';
        if (!keptDaySet.contains(dayKey)) {
          keptDaySet.add(dayKey);
          newWorkingHours.add(hour);
        }
      }

      setState(() {
        _workingHours = newWorkingHours;
        _hasShownDeleteDialog = true;
        _isLoading = false;
      });

      print(
        '🔍 _showDeleteDuplicateDaysDialog: ✅ DELETION COMPLETE, _hasShownDeleteDialog = $_hasShownDeleteDialog',
      );
      print(
        '🔍 _showDeleteDuplicateDaysDialog: NEW _workingHours length = ${_workingHours.length}',
      );

      // ✅ دیالوگ موفقیت رو نمایش بده
      await WoltModalSheet.show<void>(
        context: context,
        modalTypeBuilder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          if (width < 524) {
            return const WoltBottomSheetType().copyWith(
              showDragHandle: true,
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            );
          } else {
            return const WoltDialogType().copyWith(
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(28)),
              ),
            );
          }
        },
        pageListBuilder: (modalSheetContext) {
          return [
            SliverWoltModalSheetPage(
              resizeToAvoidBottomInset: true,
              heroImage: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Typicons.check_outline,
                    size: 48,
                    color: Colors.green,
                  ),
                ),
              ),
              pageTitle: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  '✅ حذف کامل شد!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              trailingNavBarWidget: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.of(modalSheetContext).pop(),
              ),
              mainContentSliversBuilder: (context) {
                return [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'تعداد $deletedCount روز تکراری حذف شد.',
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Typicons.info,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '💡 اکنون هر روز فقط یک بار در لیست ساعات کاری شما وجود دارد.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Typicons.calendar,
                                  color: Colors.green,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '📋 تعداد کل روزهای باقی‌مانده: ${_workingHours.length} روز',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(modalSheetContext).pop();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'متوجه شدم',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ];
              },
            ),
          ];
        },
      );

      _showSnackbar('موفقیت', '✅ $deletedCount روز تکراری حذف شد');
    } catch (e) {
      print('❌ _showDeleteDuplicateDaysDialog: ERROR = $e');
      setState(() {
        _isLoading = false;
        _hasShownDeleteDialog = false;
      });

      await WoltModalSheet.show<void>(
        context: context,
        modalTypeBuilder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          if (width < 524) {
            return const WoltBottomSheetType().copyWith(
              showDragHandle: true,
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            );
          } else {
            return const WoltDialogType().copyWith(
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(28)),
              ),
            );
          }
        },
        pageListBuilder: (modalSheetContext) {
          return [
            SliverWoltModalSheetPage(
              resizeToAvoidBottomInset: true,
              heroImage: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Typicons.cancel_circled,
                    size: 48,
                    color: Colors.red,
                  ),
                ),
              ),
              pageTitle: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  '❌ خطا در حذف',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              trailingNavBarWidget: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.of(modalSheetContext).pop(),
              ),
              mainContentSliversBuilder: (context) {
                return [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'خطا در حذف روزهای تکراری:\n$e',
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () =>
                                  Navigator.of(modalSheetContext).pop(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'متوجه شدم',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ];
              },
            ),
          ];
        },
      );

      _showSnackbar('خطا', '❌ خطا در حذف: $e', isError: true);
    }
    print('🔍 _showDeleteDuplicateDaysDialog: END');
  }

  Future<void> _initializeWorkingHours() async {
    final confirm = await WoltModalSheet.show<bool>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.clock, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'فعال‌سازی ساعات کاری',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(false),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'با فعال‌سازی ساعات کاری، تنظیمات پیش‌فرض برای ۷ روز هفته ایجاد می‌شود.',
                          style: TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '📋 تنظیمات پیش‌فرض:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text('• ساعت شروع: 09:00'),
                              Text('• ساعت پایان: 17:00'),
                              Text('• استراحت ناهار: 13:00-14:00'),
                              Text('• مدت هر نوبت: ۳۰ دقیقه'),
                              Text('• فاصله بین نوبت‌ها: ۱۰ دقیقه'),
                              Text('• استراحت بعد از ۴ نوبت: ۳۰ دقیقه'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  foregroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'فعال‌سازی',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );

    if (confirm != true) return;

    setState(() {
      _isInitializing = true;
      _isLoading = true;
    });

    try {
      for (int i = 1; i <= 7; i++) {
        await AppwriteService.createWorkingHour(
          profileId: SharedPrefManager.userId,
          dayOfWeek: i.toString(),
          startTime: '09:00',
          endTime: '17:00',
          isActive: true,
          lunchBreak: '13:00-14:00',
          breakDuration: 30,
          slotDuration: 30,
          slotGap: 10,
          breakAfterSlots: 4,
        );
      }

      await _loadData();
      _hasShownDeleteDialog = true;

      await WoltModalSheet.show<void>(
        context: context,
        modalTypeBuilder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          if (width < 524) {
            return const WoltBottomSheetType().copyWith(
              showDragHandle: true,
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            );
          } else {
            return const WoltDialogType().copyWith(
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(28)),
              ),
            );
          }
        },
        pageListBuilder: (modalSheetContext) {
          return [
            SliverWoltModalSheetPage(
              resizeToAvoidBottomInset: true,
              heroImage: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Typicons.check_outline,
                    size: 48,
                    color: Colors.green,
                  ),
                ),
              ),
              pageTitle: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  '✅ فعال‌سازی کامل شد!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              trailingNavBarWidget: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.of(modalSheetContext).pop(),
              ),
              mainContentSliversBuilder: (context) {
                return [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          const Text(
                            'ساعات کاری شما با موفقیت فعال شد.',
                            style: TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '📋 تنظیمات زیر برای ۷ روز هفته ایجاد شد:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text('✅ ساعت کاری: 09:00 تا 17:00'),
                                Text('✅ استراحت ناهار: 13:00-14:00'),
                                Text('✅ هر نوبت: ۳۰ دقیقه'),
                                Text('✅ فاصله بین نوبت‌ها: ۱۰ دقیقه'),
                                Text('✅ استراحت بعد از ۴ نوبت: ۳۰ دقیقه'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Typicons.info,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '💡 می‌توانید هر روز را به‌صورت جداگانه ویرایش کنید.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(modalSheetContext).pop();
                                setState(() {
                                  _isInitializing = false;
                                  _isLoading = false;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'متوجه شدم',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ];
              },
            ),
          ];
        },
      );

      _showSnackbar('موفقیت', '✅ ساعات کاری با موفقیت فعال شد');
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _isLoading = false;
      });

      await WoltModalSheet.show<void>(
        context: context,
        modalTypeBuilder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          if (width < 524) {
            return const WoltBottomSheetType().copyWith(
              showDragHandle: true,
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
            );
          } else {
            return const WoltDialogType().copyWith(
              barrierDismissible: false,
              forceMaxHeight: false,
              shapeBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(28)),
              ),
            );
          }
        },
        pageListBuilder: (modalSheetContext) {
          return [
            SliverWoltModalSheetPage(
              resizeToAvoidBottomInset: true,
              heroImage: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Typicons.cancel_circled,
                    size: 48,
                    color: Colors.red,
                  ),
                ),
              ),
              pageTitle: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(
                  '❌ خطا در فعال‌سازی',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              trailingNavBarWidget: IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.of(modalSheetContext).pop(),
              ),
              mainContentSliversBuilder: (context) {
                return [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'خطا در فعال‌سازی ساعات کاری:\n$e',
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () =>
                                  Navigator.of(modalSheetContext).pop(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'متوجه شدم',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ];
              },
            ),
          ];
        },
      );

      _showSnackbar('خطا', '❌ خطا در فعال‌سازی: $e', isError: true);
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.wait([_loadWorkingHours(), _loadAppointments(reset: true)]);

      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
      _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
    }
  }

  Future<void> _loadWorkingHours() async {
    final hours = await AppwriteService.getWorkingHours(
      SharedPrefManager.userId,
    );

    if (hours.isEmpty) {
      setState(() {
        _workingHours = [];
      });
      return;
    }

    hours.sort(
      (a, b) => (a['day_of_week'] ?? '0').compareTo(b['day_of_week'] ?? '0'),
    );
    setState(() {
      _workingHours = hours;
    });
  }

  Future<void> _loadAppointments({bool reset = true}) async {
    if (reset) {
      setState(() {
        _currentPage = 0;
        _appointments = [];
        _filteredAppointments = [];
        _hasMoreData = true;
        _isLoadingMore = false;
      });
    }

    final newAppointments = await AppwriteService.getAppointments(
      profileId: SharedPrefManager.userId,
      offset: _currentPage * _limit,
      limit: _limit,
    );

    final total = await AppwriteService.getAppointmentsCount(
      SharedPrefManager.userId,
    );
    _totalDocuments = total;
    _hasMoreData = (_currentPage * _limit + _limit) < total;

    setState(() {
      if (reset) {
        _appointments = newAppointments;
      } else {
        _appointments.addAll(newAppointments);
      }
      _filteredAppointments = List.from(_appointments);
      _currentPage++;
      _isLoadingMore = false;
    });
  }

  Future<void> _loadMoreAppointments() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    await _loadAppointments(reset: false);
  }

  // ============================================================
  // تبدیل تاریخ شمسی
  // ============================================================
  String _formatShamsiDate(String date) {
    if (date.isEmpty) return 'بدون تاریخ';
    try {
      final parts = date.split('-');
      if (parts.length != 3) return date;
      return '${parts[0]}/${parts[1]}/${parts[2]}';
    } catch (e) {
      return date;
    }
  }

  // رنگ و آیکون وضعیت
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'registered':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'registered':
        return Typicons.clock;
      case 'confirmed':
        return Typicons.check_outline;
      case 'completed':
        return Typicons.ok;
      case 'cancelled':
        return Typicons.cancel;
      default:
        return Typicons.clock;
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // فراخوانی
  // ============================================================
  void _showEditBottomSheet(Map<String, dynamic> hour) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _EditWorkingHourSheet(
          hour: hour,
          dayName: _days[hour['day_of_week']] ?? '',
          slotDurationOptions: _slotDurationOptions,
          breakDurationOptions: _breakDurationOptions,
          slotGapOptions: _slotGapOptions,
          breakAfterSlotsOptions: _breakAfterSlotsOptions,
          onSave: (result) async {
            await _updateWorkingHour(
              documentId: hour['id'],
              startTime: result.startTime,
              endTime: result.endTime,
              isActive: result.isActive,
              lunchBreak: result.lunchBreak,
              breakDuration: result.breakDuration,
              slotDuration: result.slotDuration,
              slotGap: result.slotGap,
              breakAfterSlots: result.breakAfterSlots,
            );
          },
          onValidationError: (msg) => _showSnackbar('خطا', msg, isError: true),
        );
      },
    );
  }

  // void _showEditBottomSheet(Map<String, dynamic> hour) {
  //   final TextEditingController startController = TextEditingController(
  //     text: hour['start_time'] ?? '09:00',
  //   );
  //   final TextEditingController endController = TextEditingController(
  //     text: hour['end_time'] ?? '17:00',
  //   );
  //   final TextEditingController lunchBreakController = TextEditingController(
  //     text: hour['lunch_break'] ?? '13:00-14:00',
  //   );
  //
  //   bool isActive = (hour['is_active'] ?? 1) == 1;
  //   int slotDuration = hour['slot_duration'] ?? 30;
  //   int breakDuration = hour['break_duration'] ?? 30;
  //   int slotGap = hour['slot_gap'] ?? 10;
  //   int breakAfterSlots = hour['break_after_slots'] ?? 4;
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (modalContext) {
  //       return StatefulBuilder(
  //         builder: (context, setState) {
  //           return Padding(
  //             padding: EdgeInsets.only(
  //               bottom: MediaQuery.of(context).viewInsets.bottom,
  //             ),
  //             child: Container(
  //               padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
  //               decoration: const BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.vertical(
  //                   top: Radius.circular(24),
  //                 ),
  //               ),
  //               child: SafeArea(
  //                 top: false,
  //                 child: SingleChildScrollView(
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min, // ✅ تغییر کرد
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       // هدر با آیکون ساعت
  //                       Container(
  //                         height: 80,
  //                         decoration: BoxDecoration(
  //                           color: Colors.blue.shade100,
  //                           borderRadius: const BorderRadius.vertical(
  //                             top: Radius.circular(24),
  //                           ),
  //                         ),
  //                         child: const Center(
  //                           child: Icon(Typicons.clock, size: 48, color: Colors.blue),
  //                         ),
  //                       ),
  //                       const SizedBox(height: 8),
  //
  //                       // تایتل
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                         children: [
  //                           Text(
  //                             'تنظیم ساعات کاری ${_days[hour['day_of_week']] ?? ''}',
  //                             style: const TextStyle(
  //                               fontSize: 20,
  //                               fontWeight: FontWeight.bold,
  //                             ),
  //                           ),
  //                           IconButton(
  //                             icon: const Icon(Icons.close, color: Colors.grey),
  //                             onPressed: () => Navigator.pop(context),
  //                           ),
  //                         ],
  //                       ),
  //                       const SizedBox(height: 8),
  //
  //                       // Switch وضعیت روز
  //                       SwitchListTile(
  //                         title: const Text('وضعیت روز'),
  //                         subtitle: Text(
  //                           isActive ? 'فعال ✅' : 'تعطیل ❌',
  //                         ),
  //                         value: isActive,
  //                         onChanged: (value) {
  //                           setState(() {
  //                             isActive = value;
  //                           });
  //                         },
  //                         secondary: Icon(
  //                           isActive
  //                               ? Typicons.check_outline
  //                               : Typicons.cancel,
  //                           color: isActive ? Colors.green : Colors.red,
  //                         ),
  //                         contentPadding: EdgeInsets.zero,
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // ساعت کاری روز
  //                       const Text(
  //                         'ساعت کاری روز',
  //                         style: TextStyle(
  //                           fontWeight: FontWeight.bold,
  //                           fontSize: 14,
  //                         ),
  //                       ),
  //                       const SizedBox(height: 8),
  //                       Row(
  //                         children: [
  //                           Flexible( // ✅ تغییر کرد
  //                             child: _buildTimeField(
  //                               controller: startController,
  //                               label: 'ساعت شروع',
  //                               icon: Typicons.play,
  //                               color: Colors.green,
  //                             ),
  //                           ),
  //                           const SizedBox(width: 12),
  //                           Flexible( // ✅ تغییر کرد
  //                             child: _buildTimeField(
  //                               controller: endController,
  //                               label: 'ساعت پایان',
  //                               icon: Typicons.stop,
  //                               color: Colors.red,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // استراحت ناهار
  //                       const Text(
  //                         'استراحت ناهار',
  //                         style: TextStyle(
  //                           fontWeight: FontWeight.bold,
  //                           fontSize: 14,
  //                         ),
  //                       ),
  //                       const SizedBox(height: 8),
  //                       TextField(
  //                         controller: lunchBreakController,
  //                         decoration: const InputDecoration(
  //                           labelText: 'زمان استراحت',
  //                           prefixIcon: Icon(
  //                             Typicons.coffee,
  //                             color: Colors.orange,
  //                           ),
  //                           border: OutlineInputBorder(),
  //                           hintText: '13:00-14:00',
  //                         ),
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // مدت هر نوبت
  //                       _buildEditableDropdownField(
  //                         value: slotDuration,
  //                         options: _slotDurationOptions,
  //                         label: '⏱️ مدت هر نوبت (مدت زمان هر مشتری)',
  //                         unit: 'دقیقه',
  //                         onChanged: (value) {
  //                           setState(() {
  //                             slotDuration = value ?? 30;
  //                           });
  //                         },
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // مدت هر استراحت
  //                       _buildEditableDropdownField(
  //                         value: breakDuration,
  //                         options: _breakDurationOptions,
  //                         label: '☕ مدت هر استراحت (زمان استراحت بعد هر سرویس)',
  //                         unit: 'دقیقه',
  //                         onChanged: (value) {
  //                           setState(() {
  //                             breakDuration = value ?? 30;
  //                           });
  //                         },
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // فاصله بین نوبت‌ها
  //                       _buildEditableDropdownField(
  //                         value: slotGap,
  //                         options: _slotGapOptions,
  //                         label: '⏳ فاصله بین نوبت‌ها (زمان آماده‌سازی سرویس بعدی)',
  //                         unit: 'دقیقه',
  //                         minValue: 0,
  //                         maxValue: 60,
  //                         onChanged: (value) {
  //                           setState(() {
  //                             slotGap = value ?? 10;
  //                           });
  //                         },
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // بعد از نوبت چندم استراحت
  //                       _buildBreakAfterSlotsField(
  //                         value: breakAfterSlots,
  //                         options: _breakAfterSlotsOptions,
  //                         label: '🔄 بعد از نوبت چندم استراحت میکنی؟',
  //                         onChanged: (value) {
  //                           setState(() {
  //                             breakAfterSlots = value ?? 4;
  //                           });
  //                         },
  //                       ),
  //                       const SizedBox(height: 24),
  //
  //                       // دکمه ذخیره
  //                       SizedBox(
  //                         width: double.infinity,
  //                         height: 56,
  //                         child: ElevatedButton(
  //                           onPressed: () async {
  //                             final start = startController.text.trim();
  //                             final end = endController.text.trim();
  //                             final lunch = lunchBreakController.text.trim();
  //
  //                             if (start.isEmpty || end.isEmpty) {
  //                               _showSnackbar('خطا',
  //                                   'لطفاً ساعت شروع و پایان را وارد کنید',
  //                                   isError: true);
  //                               return;
  //                             }
  //
  //                             Navigator.pop(context);
  //                             await _updateWorkingHour(
  //                               documentId: hour['id'],
  //                               startTime: start,
  //                               endTime: end,
  //                               isActive: isActive,
  //                               lunchBreak: lunch,
  //                               breakDuration: breakDuration,
  //                               slotDuration: slotDuration,
  //                               slotGap: slotGap,
  //                               breakAfterSlots: breakAfterSlots,
  //                             );
  //                           },
  //                           style: ElevatedButton.styleFrom(
  //                             backgroundColor: Colors.blue,
  //                             foregroundColor: Colors.white,
  //                             shape: RoundedRectangleBorder(
  //                               borderRadius: BorderRadius.circular(12),
  //                             ),
  //                           ),
  //                           child: const Text(
  //                             'ذخیره تغییرات',
  //                             style: TextStyle(fontSize: 16),
  //                           ),
  //                         ),
  //                       ),
  //                       const SizedBox(height: 12), // ✅ نگه داشتن
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  void _showEditTimeDialog(Map<String, dynamic> appointment) {
    final TextEditingController startController = TextEditingController(
      text: appointment['appointment_time_start'] ?? '',
    );
    final TextEditingController endController = TextEditingController(
      text: appointment['appointment_time_end'] ?? '',
    );

    WoltModalSheet.show<void>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: true,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.clock, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش زمان نوبت',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        TextField(
                          controller: startController,
                          decoration: const InputDecoration(
                            labelText: 'ساعت شروع',
                            prefixIcon: Icon(Typicons.clock),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: 09:00',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: endController,
                          decoration: const InputDecoration(
                            labelText: 'ساعت پایان',
                            prefixIcon: Icon(Typicons.clock),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: 10:00',
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              final start = startController.text.trim();
                              final end = endController.text.trim();

                              if (start.isEmpty || end.isEmpty) {
                                _showSnackbar(
                                  'خطا',
                                  'لطفاً ساعت شروع و پایان را وارد کنید',
                                  isError: true,
                                );
                                return;
                              }

                              Navigator.of(modalSheetContext).pop();
                              await _updateAppointment(
                                documentId: appointment['id'],
                                startTime: start,
                                endTime: end,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'ذخیره',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );
  }

  // ============================================================
  // به‌روزرسانی نوبت
  // ============================================================
  Future<void> _updateAppointment({
    required String documentId,
    required String startTime,
    required String endTime,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateAppointmentTime(
        documentId: documentId,
        startTime: startTime,
        endTime: endTime,
      );

      if (success) {
        setState(() {
          final index = _appointments.indexWhere(
            (item) => item['id'] == documentId,
          );
          if (index != -1) {
            _appointments[index]['appointment_time_start'] = startTime;
            _appointments[index]['appointment_time_end'] = endTime;
          }
          _filteredAppointments = List.from(_appointments);
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ زمان نوبت با موفقیت ویرایش شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در ویرایش زمان', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // حذف نوبت با تایید
  // ============================================================
  Future<void> _deleteAppointmentWithConfirm(String documentId) async {
    final confirm = await WoltModalSheet.show<bool>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          );
        }
      },
      pageListBuilder: (modalSheetContext) {
        return [
          SliverWoltModalSheetPage(
            resizeToAvoidBottomInset: true,
            heroImage: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.trash, size: 48, color: Colors.red),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'حذف نوبت',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(false),
            ),
            mainContentSliversBuilder: (context) {
              return [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'آیا از حذف این نوبت اطمینان دارید؟',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Typicons.warning,
                                color: Colors.red,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'این عملیات قابل بازگشت نیست!',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  foregroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'حذف',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
        ];
      },
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.deleteAppointment(documentId);

      if (success) {
        setState(() {
          _appointments.removeWhere((item) => item['id'] == documentId);
          _filteredAppointments = List.from(_appointments);
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ نوبت با موفقیت حذف شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در حذف نوبت', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // ویجت‌ها
  // ============================================================

  Widget _buildEditableDropdownField({
    required int? value,
    required List<int> options,
    required String label,
    required String unit,
    required Function(int?) onChanged,
    int minValue = 0,
    int maxValue = 120,
  }) {
    final TextEditingController _textController = TextEditingController(
      text: value != null ? value.toString() : '',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _textController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'مقدار را وارد کنید',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: unit,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (text) {
                  final intValue = int.tryParse(text);
                  if (intValue != null) {
                    onChanged(intValue);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                value: options.contains(value) ? value : null,
                hint: const Text('انتخاب'),
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                items: options.map((option) {
                  return DropdownMenuItem(
                    value: option,
                    child: Text(
                      '$option $unit',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (selected) {
                  if (selected != null) {
                    _textController.text = selected.toString();
                    onChanged(selected);
                  }
                },
              ),
            ),
          ],
        ),
        if (value != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'مقدار فعلی: $value $unit',
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBreakAfterSlotsField({
    required int? value,
    required List<int> options,
    required String label,
    required Function(int?) onChanged,
  }) {
    final TextEditingController _textController = TextEditingController(
      text: value != null ? value.toString() : '',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _textController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'تعداد بازه‌ها',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: 'بازه',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (text) {
                  final intValue = int.tryParse(text);
                  if (intValue != null) {
                    onChanged(intValue);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                value: options.contains(value) ? value : null,
                hint: const Text('انتخاب'),
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                ),
                items: options.map((option) {
                  return DropdownMenuItem(
                    value: option,
                    child: Text(
                      '$option سرویس بعد',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (selected) {
                  if (selected != null) {
                    _textController.text = selected.toString();
                    onChanged(selected);
                  }
                },
              ),
            ),
          ],
        ),
        if (value != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'مقدار فعلی: $value بازه',
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTimeField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: color),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        hintText: '09:00',
        suffixIcon: IconButton(
          icon: Icon(Typicons.clock, color: color),
          onPressed: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.light().copyWith(
                    colorScheme: ColorScheme.light(primary: color),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              final hour = picked.hour.toString().padLeft(2, '0');
              final minute = picked.minute.toString().padLeft(2, '0');
              controller.text = '$hour:$minute';
            }
          },
        ),
      ),
    );
  }

  // ============================================================
  // به‌روزرسانی ساعات کاری
  // ============================================================
  Future<void> _updateWorkingHour({
    required String documentId,
    required String startTime,
    required String endTime,
    required bool isActive,
    required String lunchBreak,
    required int breakDuration,
    required int slotDuration,
    required int slotGap,
    required int breakAfterSlots,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await AppwriteService.updateWorkingHour(
        documentId: documentId,
        startTime: startTime,
        endTime: endTime,
        isActive: isActive,
        lunchBreak: lunchBreak,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      );

      if (success) {
        setState(() {
          final index = _workingHours.indexWhere((h) => h['id'] == documentId);
          if (index != -1) {
            _workingHours[index]['start_time'] = startTime;
            _workingHours[index]['end_time'] = endTime;
            _workingHours[index]['is_active'] = isActive ? 1 : 0;
            _workingHours[index]['lunch_break'] = lunchBreak;
            _workingHours[index]['break_duration'] = breakDuration;
            _workingHours[index]['slot_duration'] = slotDuration;
            _workingHours[index]['slot_gap'] = slotGap;
            _workingHours[index]['break_after_slots'] = breakAfterSlots;
          }
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ ساعات کاری با موفقیت به‌روزرسانی شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در به‌روزرسانی', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // ویجت صفحه خالی (برای فعال‌سازی اولیه)
  // ============================================================
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.clock, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'ساعات کاری تنظیم نشده است',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'برای شروع، ساعات کاری خود را فعال کنید',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  const Text(
                    '📋 تنظیمات پیش‌فرض ایجاد می‌شود:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ۷ روز هفته (شنبه تا جمعه)',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  Text(
                    '• ساعت کاری: 09:00 تا 17:00',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  Text(
                    '• هر نوبت ۳۰ دقیقه',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: _isInitializing ? null : _initializeWorkingHours,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isInitializing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'فعال‌سازی ساعات کاری',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ویجت نوبت‌ها (appointments) با پیجینگ
  // ============================================================
  Widget _buildAppointmentsTab() {
    return Column(
      children: [
        const Divider(),
        Expanded(
          child: _filteredAppointments.isEmpty && !_isLoading
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Typicons.calendar, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'هیچ نوبتی یافت نشد',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 100 &&
                        !_isLoadingMore &&
                        _hasMoreData) {
                      _loadMoreAppointments();
                    }
                    return true;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount:
                        _filteredAppointments.length + (_hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _filteredAppointments.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      final item = _filteredAppointments[index];
                      final date = _formatShamsiDate(
                        item['appointment_date_only'] ?? '',
                      );

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: _getStatusColor(item['status']),
                            width: 2,
                          ),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(
                              item['status'],
                            ).withOpacity(0.2),
                            child: Icon(
                              _getStatusIcon(item['status']),
                              color: _getStatusColor(item['status']),
                            ),
                          ),
                          title: Text(
                            item['user_fullname'] ?? 'بدون نام',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('📞 ${item['user_phone'] ?? ''}'),
                              Text(
                                '📅 $date',
                                style: const TextStyle(fontSize: 12),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Typicons.clock,
                                    size: 14,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${item['appointment_time_start'] ?? ''} - ${item['appointment_time_end'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(
                                        item['status'],
                                      ).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      item['status'] ?? 'registered',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: _getStatusColor(item['status']),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Typicons.pencil,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _showEditTimeDialog(item),
                                tooltip: 'ویرایش زمان',
                              ),
                              IconButton(
                                icon: const Icon(
                                  Typicons.trash,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    _deleteAppointmentWithConfirm(item['id']),
                                tooltip: 'حذف نوبت',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // ============================================================
  // تب ساعات کاری
  // ============================================================
  Widget _buildWorkingHoursTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _workingHours.length,
      itemBuilder: (context, index) {
        final hour = _workingHours[index];
        final dayKey = hour['day_of_week'] ?? '0';
        final dayName = _days[dayKey] ?? '';
        final isActive = (hour['is_active'] ?? 1) == 1;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isActive
                ? BorderSide(color: Colors.green.shade300, width: 2)
                : BorderSide(color: Colors.red.shade300, width: 2),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isActive
                  ? Colors.green.shade100
                  : Colors.red.shade100,
              child: Text(
                dayName.isNotEmpty ? dayName.substring(0, 1) : '?',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Row(
              children: [
                Text(
                  dayName,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (!isActive) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'تعطیل',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.red.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: isActive
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${hour['start_time']} - ${hour['end_time']} ✅'),
                      Text(
                        'نوبت: ${hour['slot_duration'] ?? 0}دقیقه | '
                        'فاصله: ${hour['slot_gap'] ?? 0}دقیقه',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        'استراحت: ${hour['break_duration'] ?? 0}دقیقه | '
                        'بعد از ${hour['break_after_slots'] ?? 0} نوبت',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )
                : const Text('روز تعطیل ❌'),
            trailing: IconButton(
              icon: Icon(
                Typicons.pencil,
                color: isActive ? Colors.blue : Colors.red,
              ),
              onPressed: () {
                _showEditBottomSheet(hour);
              },
              tooltip: 'ویرایش',
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    // ✅ اگر ساعات کاری وجود ندارد و در حال بارگذاری نیست، صفحه خالی نمایش داده شود
    if (_workingHours.isEmpty && !_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('ساعات کاری و نوبت‌ها'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
        ),
        body: _buildEmptyState(),
        floatingActionButton: null,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ساعات کاری و نوبت‌ها'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'ساعات کاری'),
                Tab(text: 'نوبت‌ها'),
              ],
              indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.blue.shade700,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [_buildWorkingHoursTab(), _buildAppointmentsTab()],
            ),
      floatingActionButton: _workingHours.isNotEmpty
          ? FloatingActionButton(
              onPressed: () async {
                // ✅ ریست کردن فلگ
                _hasShownDeleteDialog = false;

                // ✅ بارگذاری مجدد
                await _loadData();

                // ✅ چک کردن و نمایش دیالوگ در صورت نیاز
                if (_hasDuplicateDays()) {
                  _showDeleteDuplicateDaysDialog();
                } else {
                  _showSnackbar('✅', 'همه روزها سالم هستند', isError: false);
                }
              },
              backgroundColor: Colors.blue.shade700,
              child: const Icon(Typicons.arrows_cw, color: Colors.white),
              tooltip: 'به‌روزرسانی',
            )
          : null,
    );
  }
}

class _EditWorkingHourResult {
  final String startTime;
  final String endTime;
  final bool isActive;
  final String lunchBreak;
  final int breakDuration;
  final int slotDuration;
  final int slotGap;
  final int breakAfterSlots;

  _EditWorkingHourResult({
    required this.startTime,
    required this.endTime,
    required this.isActive,
    required this.lunchBreak,
    required this.breakDuration,
    required this.slotDuration,
    required this.slotGap,
    required this.breakAfterSlots,
  });
}

class _EditWorkingHourSheet extends StatefulWidget {
  final Map<String, dynamic> hour;
  final String dayName;
  final List<int> slotDurationOptions;
  final List<int> breakDurationOptions;
  final List<int> slotGapOptions;
  final List<int> breakAfterSlotsOptions;
  final void Function(_EditWorkingHourResult result) onSave;
  final void Function(String message) onValidationError;

  const _EditWorkingHourSheet({
    required this.hour,
    required this.dayName,
    required this.slotDurationOptions,
    required this.breakDurationOptions,
    required this.slotGapOptions,
    required this.breakAfterSlotsOptions,
    required this.onSave,
    required this.onValidationError,
  });

  @override
  State<_EditWorkingHourSheet> createState() => _EditWorkingHourSheetState();
}

class _EditWorkingHourSheetState extends State<_EditWorkingHourSheet> {
  late final TextEditingController startController;
  late final TextEditingController endController;
  late final TextEditingController lunchBreakController;
  late final TextEditingController slotDurationController;
  late final TextEditingController breakDurationController;
  late final TextEditingController slotGapController;
  late final TextEditingController breakAfterSlotsController;

  late bool isActive;
  late int slotDuration;
  late int breakDuration;
  late int slotGap;
  late int breakAfterSlots;

  @override
  void initState() {
    super.initState();
    final hour = widget.hour;

    startController = TextEditingController(
      text: hour['start_time'] ?? '09:00',
    );
    endController = TextEditingController(text: hour['end_time'] ?? '17:00');
    lunchBreakController = TextEditingController(
      text: hour['lunch_break'] ?? '13:00-14:00',
    );

    isActive = (hour['is_active'] ?? 1) == 1;
    slotDuration = hour['slot_duration'] ?? 30;
    breakDuration = hour['break_duration'] ?? 30;
    slotGap = hour['slot_gap'] ?? 10;
    breakAfterSlots = hour['break_after_slots'] ?? 4;

    slotDurationController = TextEditingController(
      text: slotDuration.toString(),
    );
    breakDurationController = TextEditingController(
      text: breakDuration.toString(),
    );
    slotGapController = TextEditingController(text: slotGap.toString());
    breakAfterSlotsController = TextEditingController(
      text: breakAfterSlots.toString(),
    );
  }

  @override
  void dispose() {
    startController.dispose();
    endController.dispose();
    lunchBreakController.dispose();
    slotDurationController.dispose();
    breakDurationController.dispose();
    slotGapController.dispose();
    breakAfterSlotsController.dispose();
    super.dispose();
  }

  void _onSavePressed() {
    final start = startController.text.trim();
    final end = endController.text.trim();
    final lunch = lunchBreakController.text.trim();

    if (start.isEmpty || end.isEmpty) {
      widget.onValidationError('لطفاً ساعت شروع و پایان را وارد کنید');
      return;
    }

    Navigator.pop(context);
    widget.onSave(
      _EditWorkingHourResult(
        startTime: start,
        endTime: end,
        isActive: isActive,
        lunchBreak: lunch,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: const Center(
                    child: Icon(Typicons.clock, size: 48, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'تنظیم ساعات کاری ${widget.dayName}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                SwitchListTile(
                  title: const Text('وضعیت روز'),
                  subtitle: Text(isActive ? 'فعال ✅' : 'تعطیل ❌'),
                  value: isActive,
                  onChanged: (value) => setState(() => isActive = value),
                  secondary: Icon(
                    isActive ? Typicons.check_outline : Typicons.cancel,
                    color: isActive ? Colors.green : Colors.red,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),

                const Text(
                  'ساعت کاری روز',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Flexible(
                      child: _buildTimeField(
                        controller: startController,
                        label: 'ساعت شروع',
                        icon: Typicons.play,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: _buildTimeField(
                        controller: endController,
                        label: 'ساعت پایان',
                        icon: Typicons.stop,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text(
                  'استراحت ناهار',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lunchBreakController,
                  decoration: const InputDecoration(
                    labelText: 'زمان استراحت',
                    prefixIcon: Icon(Typicons.coffee, color: Colors.orange),
                    border: OutlineInputBorder(),
                    hintText: '13:00-14:00',
                  ),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: slotDurationController,
                  value: slotDuration,
                  options: widget.slotDurationOptions,
                  label: '⏱️ مدت هر نوبت (مدت زمان هر مشتری)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => slotDuration = v ?? 30),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: breakDurationController,
                  value: breakDuration,
                  options: widget.breakDurationOptions,
                  label: '☕ مدت هر استراحت (زمان استراحت بعد هر سرویس)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => breakDuration = v ?? 30),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: slotGapController,
                  value: slotGap,
                  options: widget.slotGapOptions,
                  label: '⏳ فاصله بین نوبت‌ها (زمان آماده‌سازی سرویس بعدی)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => slotGap = v ?? 10),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: breakAfterSlotsController,
                  value: breakAfterSlots,
                  options: widget.breakAfterSlotsOptions,
                  label: '🔄 بعد از نوبت چندم استراحت میکنی؟',
                  unit: 'سرویس بعد',
                  onChanged: (v) => setState(() => breakAfterSlots = v ?? 4),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _onSavePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'ذخیره تغییرات',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // یک تابع مشترک برای هر دو نوع دراپ‌داون (slot/break/gap/afterSlots)
  Widget _buildDropdownField({
    required TextEditingController controller,
    required int value,
    required List<int> options,
    required String label,
    required String unit,
    required Function(int?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'مقدار را وارد کنید',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: unit,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (text) {
                  final intValue = int.tryParse(text);
                  if (intValue != null) onChanged(intValue);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                value: options.contains(value) ? value : null,
                hint: const Text('انتخاب'),
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                items: options
                    .map(
                      (o) => DropdownMenuItem(
                        value: o,
                        child: Text(
                          '$o $unit',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (selected) {
                  if (selected != null) {
                    controller.text = selected.toString();
                    onChanged(selected);
                  }
                },
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'مقدار فعلی: $value $unit',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: color),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        hintText: '09:00',
        suffixIcon: IconButton(
          icon: Icon(Typicons.clock, color: color),
          onPressed: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
              builder: (context, child) => Theme(
                data: ThemeData.light().copyWith(
                  colorScheme: ColorScheme.light(primary: color),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              final h = picked.hour.toString().padLeft(2, '0');
              final m = picked.minute.toString().padLeft(2, '0');
              controller.text = '$h:$m';
            }
          },
        ),
      ),
    );
  }
}

class ApiBucketScreen extends StatefulWidget {
  const ApiBucketScreen({super.key});

  @override
  State<ApiBucketScreen> createState() => _ApiBucketScreenState();
}
class _ApiBucketScreenState extends State<ApiBucketScreen> {
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isDeleting = false;

  // کنترل نمایش/مخفی کردن Secret Key
  bool _obscureSecretKey = true;

  // داده‌های api_bucket
  String? _documentId;
  String _accessKey = '';
  String _secretKey = '';
  String _bucket = '';
  String _region = '';
  String _endpoint = '';
  String _publicUrl = '';
  String _apiKeyPanel = '';
  bool _hasApiBucket = false;

  // ✅ فقط این ۳ کنترلر فعال هستن (قابل ویرایش توسط کاربر)
  final TextEditingController _accessKeyController = TextEditingController();
  final TextEditingController _secretKeyController = TextEditingController();
  final TextEditingController _apiKeyPanelController = TextEditingController();

  // ❌ این کنترلرها فقط برای نمایش هستن (از سرور دریافت میشن)
  final TextEditingController _bucketController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _endpointController = TextEditingController();
  final TextEditingController _publicUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _accessKeyController.dispose();
    _secretKeyController.dispose();
    _apiKeyPanelController.dispose();
    _bucketController.dispose();
    _regionController.dispose();
    _endpointController.dispose();
    _publicUrlController.dispose();
    super.dispose();
  }

  // ============================================================
  // 📥 بارگذاری داده‌ها از سرور و ذخیره در SharedPreferences
  // ============================================================
  //
  // 🔄 این متد در ۲ حالت اجرا میشه:
  // 1️⃣ وقتی صفحه باز میشه (initState)
  // 2️⃣ وقتی کاربر روی دکمه 🔄 (به‌روزرسانی) کلیک میکنه
  //
  // 📌 کاری که انجام میده:
  // 1. از سرور (Appwrite) اطلاعات api_bucket رو دریافت میکنه
  // 2. اگر اطلاعات وجود داشت، همه رو در SharedPreferences ذخیره میکنه
  // 3. اگر اطلاعات وجود نداشت، همه فیلدها رو خالی میذاره
  // 4. اطلاعات رو در UI نمایش میده
  // ============================================================
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 📥 دریافت از سرور
      final apiBucket = await AppwriteService.getApiBucketByProfileId(
        SharedPrefManager.userId,
      );

      if (apiBucket != null) {
        // ✅ ذخیره در SharedPreferences (برای آپلود فایل)
        // 🔑 اینجا همه اطلاعات حتی اگه خالی باشن، در SharedPreferences ذخیره میشن
        await SharedPrefManager.saveArvanConfig(
          accessKey: apiBucket['accessKey'] ?? '',
          secretKey: apiBucket['secretKey'] ?? '',
          bucket: apiBucket['bucket'] ?? '',        // ❌ خالی اگر در سرور نباشه
          region: apiBucket['region'] ?? '',        // ❌ خالی اگر در سرور نباشه
          endpoint: apiBucket['endpoint'] ?? '',    // ❌ خالی اگر در سرور نباشه
          publicBaseUrl: apiBucket['publicUrl'] ?? '', // ❌ خالی اگر در سرور نباشه
          profileId: SharedPrefManager.userId,
          apiKeyPanel: apiBucket['apikeypanel'] ?? '',
        );

        setState(() {
          _hasApiBucket = true;
          _documentId = apiBucket['id'];
          _accessKey = apiBucket['accessKey'] ?? '';
          _secretKey = apiBucket['secretKey'] ?? '';
          _bucket = apiBucket['bucket'] ?? '';        // ❌ خالی اگر نباشه
          _region = apiBucket['region'] ?? '';        // ❌ خالی اگر نباشه
          _endpoint = apiBucket['endpoint'] ?? '';    // ❌ خالی اگر نباشه
          _publicUrl = apiBucket['publicUrl'] ?? '';  // ❌ خالی اگر نباشه
          _apiKeyPanel = apiBucket['apikeypanel'] ?? '';

          // ✅ فقط این ۳ تا قابل ویرایش هستن
          _accessKeyController.text = _accessKey;
          _secretKeyController.text = _secretKey;
          _apiKeyPanelController.text = _apiKeyPanel;

          // ❌ اینا فقط نمایشی هستن (از سرور اومدن)
          _bucketController.text = _bucket;
          _regionController.text = _region;
          _endpointController.text = _endpoint;
          _publicUrlController.text = _publicUrl;

          _isLoading = false;
        });

        print('✅ اطلاعات از سرور دریافت و در SharedPreferences ذخیره شد');
      } else {
        // 🆕 اگر هنوز رکوردی وجود نداره (مدیر سیستم هنوز ایجاد نکرده)
        // 📌 همه فیلدها خالی میمونن
        setState(() {
          _hasApiBucket = false;
          _isLoading = false;
          // ❌ همه چیز خالی بمونه
          _accessKeyController.clear();
          _secretKeyController.clear();
          _apiKeyPanelController.clear();
          _bucketController.clear();
          _regionController.clear();
          _endpointController.clear();
          _publicUrlController.clear();
        });
        print('⚠️ هیچ رکوردی برای این کاربر یافت نشد');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
    }
  }

  // ============================================================
  // 📤 ذخیره (فقط ۳ فیلد قابل ویرایش توسط کاربر)
  // ============================================================
  //
  // 🔄 این متد وقتی اجرا میشه که کاربر روی دکمه "ذخیره" یا "به‌روزرسانی" کلیک کنه
  //
  // 📌 کاری که انجام میده:
  // 1. فقط ۳ فیلد (Access Key, Secret Key, API Key Panel) رو از کاربر میگیره
  // 2. این ۳ فیلد رو به سرور ارسال میکنه (بقیه رو تغییر نمیده)
  // 3. همه اطلاعات رو در SharedPreferences ذخیره میکنه
  // 4. به کاربر پیام موفقیت نشون میده
  // ============================================================
  Future<void> _saveApiBucket() async {
    // ✅ فقط این ۳ فیلد از کاربر گرفته میشه
    final accessKey = _accessKeyController.text.trim();
    final secretKey = _secretKeyController.text.trim();
    final apiKeyPanel = _apiKeyPanelController.text.trim();

    // ✅ فقط Access Key و Secret Key الزامی هستن
    if (accessKey.isEmpty || secretKey.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً Access Key و Secret Key را وارد کنید',
        isError: true,
      );
      return;
    }

    if (!SharedPrefManager.isLoggedIn) {
      _showSnackbar('خطا', 'لطفاً ابتدا وارد حساب کاربری شوید', isError: true);
      return;
    }

    if (SharedPrefManager.userId.isEmpty) {
      _showSnackbar('خطا', 'شناسه کاربر یافت نشد', isError: true);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      bool success;

      if (_hasApiBucket && _documentId != null) {
        // 📤 فقط این ۳ فیلد رو به سرور ارسال کن (بقیه بدون تغییر)
        // 🔑 bucket, region, endpoint, publicUrl تغییر نمیکنن
        success = await AppwriteService.updateApiBucket(
          documentId: _documentId!,
          accessKey: accessKey,
          secretKey: secretKey,
          apiKeyPanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null,
          // ❌ bucket, region, endpoint, publicUrl رو به‌روزرسانی نکن
        );
      } else {
        // ⚠️ این حالت نباید پیش بیاد چون مدیر سیستم قبلاً رکورد رو ساخته
        // ولی اگر هم پیش اومد، فقط با همون ۳ فیلد ایجاد کن
        final result = await AppwriteService.createApiBucket(
          accessKey: accessKey,
          secretKey: secretKey,
          bucket: '',  // ❌ خالی
          region: '',  // ❌ خالی
          endpoint: '', // ❌ خالی
          profileId: SharedPrefManager.userId,
          apiKeyPanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null,
          publicUrl: '', // ❌ خالی
        );

        success = result != null;
        if (result != null) {
          _documentId = result['id'];
        }
      }

      if (success) {
        // ✅ همه اطلاعات در SharedPreferences ذخیره میشه (برای آپلود)
        // 🔑 اینجا همه اطلاعات (حتی اونایی که کاربر نمی‌بینه) ذخیره میشن
        await SharedPrefManager.saveArvanConfig(
          accessKey: accessKey,
          secretKey: secretKey,
          bucket: _bucket,        // ❌ همون مقداری که از سرور اومده (یا خالی)
          region: _region,        // ❌ همون مقداری که از سرور اومده (یا خالی)
          endpoint: _endpoint,    // ❌ همون مقداری که از سرور اومده (یا خالی)
          publicBaseUrl: _publicUrl, // ❌ همون مقداری که از سرور اومده (یا خالی)
          profileId: SharedPrefManager.userId,
          apiKeyPanel: apiKeyPanel,
        );

        setState(() {
          _hasApiBucket = true;
          _isSaving = false;
          _accessKey = accessKey;
          _secretKey = secretKey;
          _apiKeyPanel = apiKeyPanel;
        });

        _showSnackbar('موفقیت', 'تنظیمات با موفقیت ذخیره شد');
        print('✅ اطلاعات در SharedPreferences ذخیره شد');
      } else {
        setState(() {
          _isSaving = false;
        });
        _showSnackbar('خطا', 'خطا در ذخیره تنظیمات', isError: true);
      }
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 🗑️ حذف کامل تنظیمات
  // ============================================================
  Future<void> _deleteApiBucket() async {
    if (_documentId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تنظیمات'),
        content: const Text(
          'آیا از حذف تنظیمات Arvan اطمینان دارید؟\n'
              'پس از حذف، امکان آپلود تصویر وجود نخواهد داشت.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final success = await AppwriteService.deleteApiBucket(_documentId!);

      if (success) {
        // 🗑️ پاک کردن SharedPreferences
        await SharedPrefManager.clearArvanConfig();

        setState(() {
          _hasApiBucket = false;
          _isDeleting = false;
          _documentId = null;
          _accessKey = '';
          _secretKey = '';
          _bucket = '';
          _region = '';
          _endpoint = '';
          _publicUrl = '';
          _apiKeyPanel = '';

          _accessKeyController.clear();
          _secretKeyController.clear();
          _apiKeyPanelController.clear();
          _bucketController.clear();
          _regionController.clear();
          _endpointController.clear();
          _publicUrlController.clear();
        });

        _showSnackbar('موفقیت', 'تنظیمات با موفقیت حذف شد');
      } else {
        setState(() {
          _isDeleting = false;
        });
        _showSnackbar('خطا', 'خطا در حذف تنظیمات', isError: true);
      }
    } catch (e) {
      setState(() {
        _isDeleting = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // متدهای کمکی
  // ============================================================
  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // ✅ ویجت فیلد قابل ویرایش (فقط ۳ فیلد)
  // ============================================================
  Widget _buildEditableField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    bool obscure = false,
    bool showVisibilityToggle = false,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        enabled: true,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.blue),
          suffixIcon: showVisibilityToggle
              ? IconButton(
            icon: Icon(
              _obscureSecretKey ? Typicons.eye_outline : Typicons.eye,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _obscureSecretKey = !_obscureSecretKey;
              });
            },
            tooltip: _obscureSecretKey ? 'نمایش کلید' : 'مخفی کردن کلید',
          )
              : null,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  // ============================================================
  // ❌ ویجت فیلد نمایشی (غیرقابل ویرایش - از سرور میاد)
  // ============================================================
  Widget _buildDisplayField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        enabled: false,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey),
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
      ),
    );
  }

  // ============================================================
  // Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'تنظیمات Arvan Cloud',
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw),
            onPressed: _loadData,
            tooltip: 'دریافت اطلاعات از سرور',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ============================================
            // هدر با وضعیت
            // ============================================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _hasApiBucket
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _hasApiBucket
                      ? Colors.green.shade300
                      : Colors.orange.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasApiBucket
                        ? Typicons.check_outline
                        : Typicons.warning,
                    color: _hasApiBucket ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _hasApiBucket
                          ? '✅ تنظیمات Arvan ذخیره شده است'
                          : '⚠️ تنظیمات توسط مدیر سیستم تکمیل نشده است',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _hasApiBucket
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ============================================
            // توضیحات
            // ============================================
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Typicons.info_outline, color: Colors.blue),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'تنظیمات Arvan Cloud برای آپلود تصاویر استفاده می‌شود.\n'
                            'فیلدهای خاکستری توسط مدیر سیستم تنظیم شده‌اند.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ============================================
            // فرم ورودی
            // ============================================
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // ==========================================
                    // 📝 بخش قابل ویرایش (۳ فیلد اول)
                    // ==========================================
                    Container(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '✏️ فیلدهای قابل ویرایش',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 1️⃣ Access Key (قابل ویرایش)
                    _buildEditableField(
                      controller: _accessKeyController,
                      label: 'Access Key',
                      icon: Typicons.key,
                      hint: 'کلید دسترسی Arvan',
                    ),
                    const SizedBox(height: 8),

                    // 2️⃣ Secret Key (قابل ویرایش)
                    _buildEditableField(
                      controller: _secretKeyController,
                      label: 'Secret Key',
                      icon: Typicons.lock,
                      hint: 'کلید مخفی Arvan',
                      obscure: _obscureSecretKey,
                      showVisibilityToggle: true,
                    ),
                    const SizedBox(height: 8),

                    // 3️⃣ API Key Panel (قابل ویرایش - اختیاری)
                    _buildEditableField(
                      controller: _apiKeyPanelController,
                      label: 'API Key Panel',
                      icon: Typicons.key_outline,
                      hint: 'کلید پنل API (اختیاری)',
                      required: false,
                    ),

                    const Divider(height: 30),

                    // ==========================================
                    // 📋 بخش نمایشی (غیرقابل ویرایش - از سرور میاد)
                    // ==========================================
                    Container(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '📋 اطلاعات تنظیم شده توسط مدیر سیستم',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 4️⃣ Bucket (فقط نمایشی - از سرور)
                    _buildDisplayField(
                      controller: _bucketController,
                      label: 'Bucket Name',
                      icon: Typicons.folder,
                    ),
                    const SizedBox(height: 8),

                    // 5️⃣ Region (فقط نمایشی - از سرور)
                    _buildDisplayField(
                      controller: _regionController,
                      label: 'Region',
                      icon: Typicons.globe,
                    ),
                    const SizedBox(height: 8),

                    // 6️⃣ Endpoint (فقط نمایشی - از سرور)
                    _buildDisplayField(
                      controller: _endpointController,
                      label: 'Endpoint',
                      icon: Typicons.link,
                    ),
                    const SizedBox(height: 8),

                    // 7️⃣ Public URL (فقط نمایشی - از سرور)
                    _buildDisplayField(
                      controller: _publicUrlController,
                      label: 'Public Base URL',
                      icon: Typicons.cloud,
                    ),
                    const SizedBox(height: 8),

                    // ==========================================
                    // نمایش وضعیت فعلی
                    // ==========================================
                    if (_hasApiBucket) ...[
                      const Divider(),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '✅ تنظیمات کامل است',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '🔑 Access Key: ${_accessKey.isNotEmpty ? '✅ تنظیم شده' : '❌ خالی'}',
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              '🔐 Secret Key: ${_secretKey.isNotEmpty ? '✅ تنظیم شده' : '❌ خالی'}',
                              style: TextStyle(fontSize: 12),
                            ),
                            if (_apiKeyPanel.isNotEmpty)
                              Text(
                                '🔑 API Key Panel: $_apiKeyPanel',
                                style: TextStyle(fontSize: 12),
                              ),
                            Text(
                              '📦 Bucket: ${_bucket.isNotEmpty ? _bucket : '❌ خالی'}',
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              '🌍 Region: ${_region.isNotEmpty ? _region : '❌ خالی'}',
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              '🔗 Endpoint: ${_endpoint.isNotEmpty ? _endpoint : '❌ خالی'}',
                              style: TextStyle(fontSize: 12),
                            ),
                            if (_publicUrl.isNotEmpty)
                              Text(
                                '🌐 Public URL: $_publicUrl',
                                style: TextStyle(fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ============================================
            // دکمه‌های عملیات
            // ============================================
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_isSaving || _isDeleting)
                        ? null
                        : _saveApiBucket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Text(
                      _hasApiBucket ? 'به‌روزرسانی' : 'ذخیره',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                if (_hasApiBucket) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isSaving || _isDeleting)
                          ? null
                          : _deleteApiBucket,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isDeleting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'حذف',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            // ============================================
            // راهنمایی
            // ============================================
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📖 راهنما:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Access Key و Secret Key را از پنل Arvan دریافت کنید.\n'
                        '• API Key Panel برای ارتباط با پنل مدیریت استفاده می‌شود.\n'
                        '• فیلدهای خاکستری توسط مدیر سیستم تنظیم شده‌اند.\n'
                        '• برای دریافت اطلاعات از سرور، روی دکمه 🔄 کلیک کنید.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//
// class _ApiBucketScreenState extends State<ApiBucketScreen> {
//   bool _isLoading = false;
//   bool _isSaving = false;
//   bool _isDeleting = false;
//
//   // کنترل نمایش/مخفی کردن Secret Key
//   bool _obscureSecretKey = true;
//
//   // داده‌های api_bucket
//   String? _documentId;
//   String _accessKey = '';
//   String _secretKey = '';
//   String _bucket = '';
//   String _region = '';
//   String _endpoint = '';
//   String _publicUrl = '';
//   bool _hasApiBucket = false;
//
//   // کنترل‌های فرم
//   // در بخش متغیرهای _ApiBucketScreenState اضافه کنید:
//   String _apiKeyPanel = '';
//
// // در بخش کنترلرها اضافه کنید:
//   final TextEditingController _apiKeyPanelController = TextEditingController();
//   final TextEditingController _accessKeyController = TextEditingController();
//   final TextEditingController _secretKeyController = TextEditingController();
//   final TextEditingController _bucketController = TextEditingController();
//   final TextEditingController _regionController = TextEditingController();
//   final TextEditingController _endpointController = TextEditingController();
//   final TextEditingController _publicUrlController = TextEditingController();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   @override
//   void dispose() {
//     _accessKeyController.dispose();
//     _secretKeyController.dispose();
//     _bucketController.dispose();
//     _regionController.dispose();
//     _endpointController.dispose();
//     _publicUrlController.dispose();
//     _apiKeyPanelController.dispose();
//     super.dispose();
//   }
//
//   // ============================================================
//   // بارگذاری داده‌ها
//   // ============================================================
//   Future<void> _loadData() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       final apiBucket = await AppwriteService.getApiBucketByProfileId(
//         SharedPrefManager.userId,
//       );
//
//       if (apiBucket != null) {
//         setState(() {
//           _hasApiBucket = true;
//           _documentId = apiBucket['id'];
//           _accessKey = apiBucket['accessKey'] ?? '';
//           _secretKey = apiBucket['secretKey'] ?? '';
//           _bucket = apiBucket['bucket'] ?? '';
//           _region = apiBucket['region'] ?? '';
//           _endpoint = apiBucket['endpoint'] ?? '';
//           _publicUrl = apiBucket['publicUrl'] ?? '';
//
//           _apiKeyPanel = apiBucket['apikeypanel'] ?? ''; // 🆕 اضافه شد
//
//           _accessKeyController.text = _accessKey;
//           _secretKeyController.text = _secretKey;
//           _bucketController.text = _bucket;
//           _regionController.text = _region;
//           _endpointController.text = _endpoint;
//           _publicUrlController.text = _publicUrl;
//           _apiKeyPanelController.text = _apiKeyPanel; // 🆕 اضافه شد
//
//
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _hasApiBucket = false;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
//     }
//   }
//
//   // ============================================================
//   // ذخیره (ایجاد یا به‌روزرسانی)
//   // ============================================================
//   Future<void> _saveApiBucket() async {
//     final accessKey = _accessKeyController.text.trim();
//     final secretKey = _secretKeyController.text.trim();
//     final bucket = _bucketController.text.trim();
//     final region = _regionController.text.trim();
//     final endpoint = _endpointController.text.trim();
//     final publicUrl = _publicUrlController.text.trim();
//     final apiKeyPanel = _apiKeyPanelController.text.trim(); // 🆕 اضافه شد  final apiKeyPanel = _apiKeyPanelController.text.trim(); // 🆕 اضافه شد
//     if (accessKey.isEmpty ||
//         secretKey.isEmpty ||
//         bucket.isEmpty ||
//         apiKeyPanel.isEmpty ||
//         region.isEmpty ||
//         endpoint.isEmpty) {
//       _showSnackbar(
//         'خطا',
//         'لطفاً تمام فیلدهای اجباری را پر کنید',
//         isError: true,
//       );
//       return;
//     }
//
//     if (!SharedPrefManager.isLoggedIn) {
//       _showSnackbar('خطا', 'لطفاً ابتدا وارد حساب کاربری شوید', isError: true);
//       return;
//     }
//
//     if (SharedPrefManager.userId.isEmpty) {
//       _showSnackbar('خطا', 'شناسه کاربر یافت نشد', isError: true);
//       return;
//     }
//
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       bool success;
//
//       if (_hasApiBucket && _documentId != null) {
//         success = await AppwriteService.updateApiBucket(
//           documentId: _documentId!,
//           accessKey: accessKey,
//           secretKey: secretKey,
//           bucket: bucket,
//           region: region,
//           endpoint: endpoint,
//           apiKeyPanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null, // 🆕 اضافه شد
//           publicUrl: publicUrl.isNotEmpty ? publicUrl : null,
//         );
//       } else {
//         final result = await AppwriteService.createApiBucket(
//           accessKey: accessKey,
//           secretKey: secretKey,
//           bucket: bucket,
//           region: region,
//           endpoint: endpoint,
//           profileId: SharedPrefManager.userId,
//           apiKeyPanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null, // 🆕 اضافه شد
//           publicUrl: publicUrl.isNotEmpty ? publicUrl : null,
//         );
//
//         success = result != null;
//         if (result != null) {
//           _documentId = result['id'];
//         }
//       }
//
//       if (success) {
//         await SharedPrefManager.saveArvanConfig(
//           accessKey: accessKey,
//           secretKey: secretKey,
//           bucket: bucket,
//           region: region,
//           endpoint: endpoint,
//           publicBaseUrl: publicUrl,
//           profileId: SharedPrefManager.userId,
//           apiKeyPanel: apiKeyPanel, // 🆕 اضافه شد
//         );
//
//         setState(() {
//           _hasApiBucket = true;
//           _isSaving = false;
//           _accessKey = accessKey;
//           _secretKey = secretKey;
//           _bucket = bucket;
//           _region = region;
//           _endpoint = endpoint;
//           _publicUrl = publicUrl;
//           _apiKeyPanel = apiKeyPanel; // 🆕 اضافه شد
//         });
//
//         _showSnackbar('موفقیت', 'تنظیمات با موفقیت ذخیره شد');
//       } else {
//         setState(() {
//           _isSaving = false;
//         });
//         _showSnackbar('خطا', 'خطا در ذخیره تنظیمات', isError: true);
//       }
//     } catch (e) {
//       setState(() {
//         _isSaving = false;
//       });
//       _showSnackbar('خطا', 'خطا: $e', isError: true);
//     }
//   }
//
//   // ============================================================
//   // حذف
//   // ============================================================
//   Future<void> _deleteApiBucket() async {
//     if (_documentId == null) return;
//
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('حذف تنظیمات'),
//         content: const Text(
//           'آیا از حذف تنظیمات Arvan اطمینان دارید؟\n'
//               'پس از حذف، امکان آپلود تصویر وجود نخواهد داشت.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('لغو'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(foregroundColor: Colors.red),
//             child: const Text('حذف'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     setState(() {
//       _isDeleting = true;
//     });
//
//     try {
//       final success = await AppwriteService.deleteApiBucket(_documentId!);
//
//       if (success) {
//         await SharedPrefManager.clearArvanConfig();
//
//         setState(() {
//           _hasApiBucket = false;
//           _isDeleting = false;
//           _documentId = null;
//           _accessKey = '';
//           _secretKey = '';
//           _bucket = '';
//           _region = '';
//           _endpoint = '';
//           _publicUrl = '';
//           _apiKeyPanel = ''; // 🆕 اضافه شد
//           _accessKeyController.clear();
//           _secretKeyController.clear();
//           _bucketController.clear();
//           _regionController.clear();
//           _endpointController.clear();
//           _publicUrlController.clear();
//           _apiKeyPanelController.clear(); // 🆕 اضافه شد
//         });
//
//         _showSnackbar('موفقیت', 'تنظیمات با موفقیت حذف شد');
//       } else {
//         setState(() {
//           _isDeleting = false;
//         });
//         _showSnackbar('خطا', 'خطا در حذف تنظیمات', isError: true);
//       }
//     } catch (e) {
//       setState(() {
//         _isDeleting = false;
//       });
//       _showSnackbar('خطا', 'خطا: $e', isError: true);
//     }
//   }
//
//   // ============================================================
//   // متدهای کمکی
//   // ============================================================
//   void _showSnackbar(String title, String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$title: $message'),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }
//
//   // ============================================================
//   // ویجت فیلد با دکمه نمایش Secret Key
//   // ============================================================
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     String? hint,
//     bool obscure = false,
//     TextInputType keyboardType = TextInputType.text,
//     bool required = true,
//     bool showVisibilityToggle = false,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: TextField(
//         controller: controller,
//         obscureText: obscure,
//         keyboardType: keyboardType,
//         decoration: InputDecoration(
//           labelText: required ? '$label *' : label,
//           hintText: hint,
//           prefixIcon: Icon(icon, color: Colors.blue),
//           suffixIcon: showVisibilityToggle
//               ? IconButton(
//             icon: Icon(
//               _obscureSecretKey ? Typicons.eye_outline : Typicons.eye,
//               color: Colors.grey,
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscureSecretKey = !_obscureSecretKey;
//               });
//             },
//             tooltip: _obscureSecretKey ? 'نمایش کلید' : 'مخفی کردن کلید',
//           )
//               : null,
//           border: const OutlineInputBorder(),
//           filled: true,
//           fillColor: Colors.grey.shade50,
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // Build
//   // ============================================================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: 'تنظیمات Arvan Cloud',
//         actions: [
//           IconButton(
//             icon: const Icon(Typicons.arrows_cw),
//             onPressed: _loadData,
//             tooltip: 'به‌روزرسانی',
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ============================================
//             // هدر با وضعیت
//             // ============================================
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: _hasApiBucket
//                     ? Colors.green.shade50
//                     : Colors.orange.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: _hasApiBucket
//                       ? Colors.green.shade300
//                       : Colors.orange.shade300,
//                 ),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     _hasApiBucket
//                         ? Typicons.check_outline
//                         : Typicons.warning,
//                     color: _hasApiBucket ? Colors.green : Colors.orange,
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       _hasApiBucket
//                           ? '✅ تنظیمات Arvan ذخیره شده است'
//                           : '⚠️ هنوز تنظیمات Arvan ذخیره نشده است',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: _hasApiBucket
//                             ? Colors.green.shade700
//                             : Colors.orange.shade700,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//
//             // ============================================
//             // توضیحات
//             // ============================================
//             Card(
//               color: Colors.blue.shade50,
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Row(
//                   children: [
//                     const Icon(Typicons.info_outline, color: Colors.blue),
//                     const SizedBox(width: 8),
//                     const Expanded(
//                       child: Text(
//                         'این تنظیمات برای آپلود تصاویر در Arvan Cloud Storage استفاده می‌شود.',
//                         style: TextStyle(fontSize: 13),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ============================================
//             // فرم ورودی
//             // ============================================
//             Card(
//               elevation: 2,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     // Access Key
//                     _buildTextField(
//                       controller: _accessKeyController,
//                       label: 'Access Key',
//                       icon: Typicons.key,
//                       hint: 'کلید دسترسی Arvan',
//                     ),
//                     const SizedBox(height: 8),
//
//                     // Secret Key (با دکمه نمایش)
//                     _buildTextField(
//                       controller: _secretKeyController,
//                       label: 'Secret Key',
//                       icon: Typicons.lock,
//                       hint: 'کلید مخفی Arvan',
//                       obscure: _obscureSecretKey,
//                       showVisibilityToggle: true,
//                     ),
//                     const SizedBox(height: 8),
// // بعد از فیلد Endpoint و قبل از Public URL اضافه کنید:
//
// // 🆕 API Key Panel
//                     _buildTextField(
//                       controller: _apiKeyPanelController,
//                       label: 'API Key Panel',
//                       icon: Typicons.key_outline,
//                       hint: 'کلید پنل API (اختیاری)',
//                       required: false,
//                     ),
//                     const SizedBox(height: 8),
//                     // Bucket
//                     _buildTextField(
//                       controller: _bucketController,
//                       label: 'Bucket Name',
//                       icon: Typicons.folder,
//                       hint: 'نام باکت',
//                     ),
//                     const SizedBox(height: 8),
//
//                     // Region
//                     _buildTextField(
//                       controller: _regionController,
//                       label: 'Region',
//                       icon: Typicons.globe,
//                       hint: 'مثال: default',
//                     ),
//                     const SizedBox(height: 8),
//
//                     // Endpoint
//                     _buildTextField(
//                       controller: _endpointController,
//                       label: 'Endpoint',
//                       icon: Typicons.link,
//                       hint: 'مثال: https://storage.iran.liara.space',
//                     ),
//                     const SizedBox(height: 8),
//
//                     // Public URL (اختیاری)
//                     _buildTextField(
//                       controller: _publicUrlController,
//                       label: 'Public Base URL',
//                       icon: Typicons.cloud,
//                       hint: 'مثال: https://cdn.yourdomain.com',
//                       required: false,
//                     ),
//                     const SizedBox(height: 8),
//
//                     // نمایش مقدار فعلی (در صورت وجود)
//                     if (_hasApiBucket) ...[
//                       const Divider(),
//                       Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade100,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               '📌 وضعیت فعلی:',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.grey.shade700,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               '🔑 Access Key: ${_accessKey.isNotEmpty ? '✅ تنظیم شده' : '❌ خالی'}',
//                             ),
//                             Text(
//                               '🔐 Secret Key: ${_secretKey.isNotEmpty ? '✅ تنظیم شده' : '❌ خالی'}',
//                             ),
//                             Text('📦 Bucket: $_bucket'),
//                             Text('🌍 Region: $_region'),
//                             Text('🔗 Endpoint: $_endpoint'),
//                             if (_publicUrl.isNotEmpty)
//                               Text('🌐 Public URL: $_publicUrl'),
//                             if (_apiKeyPanel.isNotEmpty) Text('🔑 API Key Panel: $_apiKeyPanel'), // 🆕 اضافه شد
//                           ],
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // ============================================
//             // دکمه‌های عملیات
//             // ============================================
//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: (_isSaving || _isDeleting)
//                         ? null
//                         : _saveApiBucket,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue.shade700,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: _isSaving
//                         ? const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                         strokeWidth: 2,
//                       ),
//                     )
//                         : Text(
//                       _hasApiBucket ? 'به‌روزرسانی' : 'ذخیره',
//                       style: const TextStyle(fontSize: 16),
//                     ),
//                   ),
//                 ),
//                 if (_hasApiBucket) ...[
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: (_isSaving || _isDeleting)
//                           ? null
//                           : _deleteApiBucket,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: _isDeleting
//                           ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           color: Colors.white,
//                           strokeWidth: 2,
//                         ),
//                       )
//                           : const Text(
//                         'حذف',
//                         style: TextStyle(fontSize: 16),
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//
//             const SizedBox(height: 16),
//
//             // ============================================
//             // راهنمایی
//             // ============================================
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade100,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     '📖 راهنما:',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                   ),
//                   SizedBox(height: 4),
//                   Text(
//                     '• Access Key و Secret Key را از پنل Arvan دریافت کنید.\n'
//                         '• Bucket نام فضای ذخیره‌سازی شماست.\n'
//                         '• Endpoint آدرس سرور Arvan است.\n'
//                         '• Public URL برای نمایش عمومی تصاویر استفاده می‌شود.',
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

enum EditFieldType {
  text,
  phone,
  multiline,
  switchField,
  chipSingle,
  chipMulti,
}

class EditFieldConfig {
  final String key;
  final String label;
  final String value;
  final IconData icon;
  final EditFieldType type;
  final int? maxLength;
  final String? hint;
  final List<String>? options;
  final bool? switchValue;

  EditFieldConfig({
    required this.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.type,
    this.maxLength,
    this.hint,
    this.options,
    this.switchValue,
  });

  String get displayValue {
    if (type == EditFieldType.switchField) {
      return switchValue == true ? 'فعال ✅' : 'غیرفعال ❌';
    }
    if (type == EditFieldType.chipSingle || type == EditFieldType.chipMulti) {
      return value.isNotEmpty ? value : 'انتخاب نشده';
    }
    return value.isNotEmpty ? value : 'خالی';
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;
  bool _isLoggedIn = false;

  String _userFullName = '';
  String _userBrandName = '';
  String _userPhone = '';
  String _userPathUrl = '';
  String _userLogoUrl = '';
  String _userBio = '';
  String _userDomainUrl = '';
  String _userFont = 'vazir';
  List<String> _userPageType = [];
  int _userVisit = 0;
  bool _userChangeLogoColor = false;
  bool _userSaveContact = false;
  bool _userViewPhoneNumber = false;
  String _userExpireDate = '';
  String _documentId = '';

  // کلیدهای فیلدها
  static const String _fieldFullname = 'fullname';
  static const String _fieldBrandName = 'brand_name';
  static const String _fieldPhone = 'phone';
  static const String _fieldBio = 'bio';
  static const String _fieldDomainUrl = 'domain_url';
  static const String _fieldFont = 'font';
  static const String _fieldChangeLogoColor = 'change_logo_color';
  static const String _fieldSaveContact = 'save_contact';
  static const String _fieldViewPhoneNumber = 'view_phone_number';

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    _refreshUserData();
  }

  void _checkLoginStatus() {
    setState(() {
      _isLoggedIn = SharedPrefManager.isLoggedIn;
      if (_isLoggedIn) {
        _loadUserData();
      }
    });
  }

  void _loadUserData() {
    setState(() {
      _userFullName = SharedPrefManager.userFullName;
      _userBrandName = SharedPrefManager.userBrandName;
      _userPhone = SharedPrefManager.userPhone;
      _userPathUrl = SharedPrefManager.userPathUrl;
      _userLogoUrl = SharedPrefManager.userLogoUrl;
      _userBio = SharedPrefManager.userBio;
      _userDomainUrl = SharedPrefManager.userDomainUrl;
      _userFont = SharedPrefManager.userFont;
      _userPageType = SharedPrefManager.userPageType;
      _userVisit = SharedPrefManager.userVisit;
      _userChangeLogoColor = SharedPrefManager.userChangeLogoColor;
      _userSaveContact = SharedPrefManager.userSaveContact;
      _userViewPhoneNumber = SharedPrefManager.userViewPhoneNumber;
      _userExpireDate = SharedPrefManager.userExpireDate;
      _documentId = SharedPrefManager.documentId;
    });
  }

  Future<void> _refreshUserData() async {
    try {
      final user = await AppwriteService.findUserByPathUrl(
        SharedPrefManager.userPathUrl,
      );
      if (user != null) {
        await AppwriteService.saveUserSession(
          userId: user['id'] ?? '',
          email: user['phone'] ?? '',
          fullName: user['fullname'] ?? '',
          phone: user['phone'] ?? '',
          pathUrl: user['path_url'] ?? '',
          documentId: user['document_id'] ?? '',
          brandName: user['brand_name'] ?? '',
          logoUrl: user['logo_url'] ?? '',
          bio: user['bio'] ?? '',
          domainUrl: user['domain_url'] ?? '',
          font: user['fonts']?.isNotEmpty == true ? user['fonts'][0] : 'vazir',
          pageType: user['page_type'] ?? [],
          visit: user['visit'] ?? 0,
          changeLogoColor: user['change_logo_color'] ?? false,
          saveContact: user['save_contact'] ?? false,
          viewPhoneNumber: user['view_phone_number'] ?? false,
          expireDate: user['expire_date'] ?? '',
        );
        _loadUserData();
        _showSnackbar('موفقیت', 'اطلاعات با موفقیت به‌روزرسانی شد');
      }
    } catch (e) {
      _showSnackbar('خطا', 'خطا در به‌روزرسانی اطلاعات', isError: true);
    }
  }

  Future<void> _logout() async {
    setState(() => _isLoading = true);
    await AppwriteService.clearSession();
    setState(() {
      _isLoggedIn = false;
      _isLoading = false;
    });
    _showSnackbar('موفقیت', 'خروج با موفقیت انجام شد');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),

        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // نحوه استفاده داخل _ProfileScreenState:
  //
  void _showEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hintText,
    bool isSwitch = false,
    bool switchValue = false,
    List<String>? chipOptions,
    List<String>? selectedChips,
    bool isMultiSelectChip = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditFieldBottomSheet(
        fieldKey: fieldKey,
        label: label,
        currentValue: currentValue,
        icon: icon,
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        hintText: hintText,
        isSwitch: isSwitch,
        switchValue: switchValue,
        chipOptions: chipOptions,
        selectedChips: selectedChips,
        isMultiSelectChip: isMultiSelectChip,
        chipDisplayName: _getFontDisplayName,
        // فقط برای chipSingle فونت لازمه
        onSave: _updateSingleField, // همون متد فعلی‌ات، بدون تغییر
      ),
    );
  }

  // ============================================================

  // void _showEditModal({
  //   required String fieldKey,
  //   required String label,
  //   required String currentValue,
  //   required IconData icon,
  //   TextInputType keyboardType = TextInputType.text,
  //   int maxLines = 1,
  //   int? maxLength,
  //   String? hintText,
  //   bool isSwitch = false,
  //   bool switchValue = false,
  //   List<String>? chipOptions,
  //   List<String>? selectedChips,
  //   bool isMultiSelectChip = false,
  // }) {
  //   // مقدارهای موقت
  //   bool tempSwitchValue = switchValue;
  //   String tempSingleChipValue = selectedChips?.isNotEmpty == true
  //       ? selectedChips!.first
  //       : (chipOptions?.isNotEmpty == true ? chipOptions!.first : '');
  //   List<String> tempMultiChipValues = List.from(selectedChips ?? []);
  //
  //   // کنترلر برای TextField
  //   final TextEditingController textController = TextEditingController(text: currentValue);
  //   final FocusNode focusNode = FocusNode();
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (modalContext) {
  //       return StatefulBuilder(
  //         builder: (context, setState) {
  //           return Padding(
  //             padding: EdgeInsets.only(
  //               bottom: MediaQuery.of(context).viewInsets.bottom,
  //             ),
  //             child: Container(
  //               padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
  //               decoration: const BoxDecoration(
  //                 color: Colors.white,
  //                 borderRadius: BorderRadius.vertical(
  //                   top: Radius.circular(24),
  //                 ),
  //               ),
  //               child: SafeArea(
  //                 top: false,
  //                 child: SingleChildScrollView(
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min,
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       // تایتل
  //                       Text(
  //                         'ویرایش $label',
  //                         style: const TextStyle(
  //                           fontSize: 20,
  //                           fontWeight: FontWeight.bold,
  //                         ),
  //                         textDirection: TextDirection.rtl,
  //                       ),
  //                       const SizedBox(height: 16),
  //
  //                       // ---------- SWITCH ----------
  //                       if (isSwitch) ...[
  //                         Container(
  //                           padding: const EdgeInsets.all(16),
  //                           decoration: BoxDecoration(
  //                             color: Colors.grey.shade50,
  //                             borderRadius: BorderRadius.circular(16),
  //                             border: Border.all(color: Colors.grey.shade200),
  //                           ),
  //                           child: Row(
  //                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                             children: [
  //                               Expanded(
  //                                 child: Column(
  //                                   crossAxisAlignment: CrossAxisAlignment.start,
  //                                   children: [
  //                                     Text(
  //                                       label,
  //                                       style: const TextStyle(
  //                                         fontSize: 16,
  //                                         fontWeight: FontWeight.w500,
  //                                       ),
  //                                     ),
  //                                     Text(
  //                                       tempSwitchValue ? '✅ فعال' : '❌ غیرفعال',
  //                                       style: TextStyle(
  //                                         fontSize: 14,
  //                                         color: tempSwitchValue ? Colors.green : Colors.red,
  //                                         fontWeight: FontWeight.w500,
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                               Switch(
  //                                 value: tempSwitchValue,
  //                                 onChanged: (value) {
  //                                   setState(() {
  //                                     tempSwitchValue = value;
  //                                   });
  //                                 },
  //                                 activeColor: Colors.blue,
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                         const SizedBox(height: 16),
  //                       ]
  //
  //                       // ---------- SINGLE CHIP ----------
  //                       else if (chipOptions != null &&
  //                           chipOptions.isNotEmpty &&
  //                           !isMultiSelectChip) ...[
  //                         Text(
  //                           'گزینه مورد نظر را انتخاب کنید:',
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             color: Colors.grey.shade600,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 12),
  //                         Wrap(
  //                           spacing: 10,
  //                           runSpacing: 10,
  //                           children: chipOptions.map((chip) {
  //                             final isSelected = tempSingleChipValue == chip;
  //                             return FilterChip(
  //                               label: Text(_getFontDisplayName(chip)),
  //                               selected: isSelected,
  //                               onSelected: (selected) {
  //                                 if (selected) {
  //                                   setState(() {
  //                                     tempSingleChipValue = chip;
  //                                   });
  //                                 }
  //                               },
  //                               selectedColor: Colors.blue.shade100,
  //                               backgroundColor: Colors.grey.shade50,
  //                               side: BorderSide(
  //                                 color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
  //                                 width: 1.5,
  //                               ),
  //                             );
  //                           }).toList(),
  //                         ),
  //                         const SizedBox(height: 16),
  //                       ]
  //
  //                       // ---------- MULTI CHIP ----------
  //                       else if (chipOptions != null &&
  //                             chipOptions.isNotEmpty &&
  //                             isMultiSelectChip) ...[
  //                           Text(
  //                             'گزینه‌های مورد نظر را انتخاب کنید:',
  //                             style: TextStyle(
  //                               fontSize: 14,
  //                               color: Colors.grey.shade600,
  //                             ),
  //                           ),
  //                           const SizedBox(height: 12),
  //                           Wrap(
  //                             spacing: 10,
  //                             runSpacing: 10,
  //                             children: chipOptions.map((chip) {
  //                               final isSelected = tempMultiChipValues.contains(chip);
  //                               return FilterChip(
  //                                 label: Text(chip),
  //                                 selected: isSelected,
  //                                 onSelected: (selected) {
  //                                   setState(() {
  //                                     if (selected) {
  //                                       if (!tempMultiChipValues.contains(chip)) {
  //                                         tempMultiChipValues.add(chip);
  //                                       }
  //                                     } else {
  //                                       tempMultiChipValues.remove(chip);
  //                                     }
  //                                   });
  //                                 },
  //                                 selectedColor: Colors.blue.shade100,
  //                                 backgroundColor: Colors.grey.shade50,
  //                                 side: BorderSide(
  //                                   color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
  //                                   width: 1.5,
  //                                 ),
  //                               );
  //                             }).toList(),
  //                           ),
  //                           const SizedBox(height: 16),
  //                         ]
  //
  //                         // ---------- TEXT FIELD ----------
  //                         else ...[
  //                             TextField(
  //                               controller: textController,
  //                               focusNode: focusNode,
  //                               autofocus: true,
  //                               decoration: InputDecoration(
  //                                 labelText: label,
  //                                 prefixIcon: Icon(icon, color: Colors.blue),
  //                                 border: const OutlineInputBorder(
  //                                   borderRadius: BorderRadius.all(Radius.circular(12)),
  //                                 ),
  //                                 hintText: hintText ?? 'لطفاً $label را وارد کنید',
  //                                 counterText: maxLength != null ? null : '',
  //                                 filled: true,
  //                                 fillColor: Colors.grey.shade50,
  //                               ),
  //                               keyboardType: keyboardType,
  //                               maxLines: maxLines,
  //                               maxLength: maxLength,
  //                               textDirection: TextDirection.rtl,
  //                             ),
  //                             const SizedBox(height: 16),
  //                           ],
  //
  //                       // ---------- BUTTON ذخیره و لغو ----------
  //                       Row(
  //                         children: [
  //                           Expanded(
  //                             child: ElevatedButton(
  //                               onPressed: () async {
  //                                 // بستن مودال
  //                                 Navigator.pop(context);
  //
  //                                 // ذخیره مقدار
  //                                 if (isSwitch) {
  //                                   await _updateSingleField(fieldKey, tempSwitchValue.toString());
  //                                 } else if (chipOptions != null && chipOptions.isNotEmpty) {
  //                                   if (!isMultiSelectChip) {
  //                                     await _updateSingleField(fieldKey, tempSingleChipValue);
  //                                   } else {
  //                                     await _updateSingleField(fieldKey, tempMultiChipValues);
  //                                   }
  //                                 } else {
  //                                   final newValue = textController.text.trim();
  //                                   if (newValue.isNotEmpty || fieldKey == _fieldBio) {
  //                                     await _updateSingleField(fieldKey, newValue);
  //                                   } else {
  //                                     _showSnackbar('خطا', 'لطفاً مقدار را وارد کنید', isError: true);
  //                                   }
  //                                 }
  //                               },
  //                               style: ElevatedButton.styleFrom(
  //                                 backgroundColor: Colors.blue,
  //                                 foregroundColor: Colors.white,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(12),
  //                                 ),
  //                                 elevation: 2,
  //                                 padding: const EdgeInsets.symmetric(vertical: 14),
  //                               ),
  //                               child: const Text(
  //                                 '💾 ذخیره',
  //                                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //                               ),
  //                             ),
  //                           ),
  //                           const SizedBox(width: 12),
  //                           Expanded(
  //                             child: OutlinedButton(
  //                               onPressed: () => Navigator.pop(context),
  //                               style: OutlinedButton.styleFrom(
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(12),
  //                                 ),
  //                                 padding: const EdgeInsets.symmetric(vertical: 14),
  //                               ),
  //                               child: const Text(
  //                                 'لغو',
  //                                 style: TextStyle(fontSize: 16),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //
  //                       const SizedBox(height: 12),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  //
  //   // بعد از نمایش مودال، فوکوس روی TextField
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     focusNode.requestFocus();
  //   });
  // }

  String _getFontDisplayName(String fontKey) {
    switch (fontKey) {
      case 'vazir':
        return 'وزیر (پیش‌فرض)';
      case 'dm':
        return 'Dana';
      case 'mh':
        return 'Mehr';
      case 'vb':
        return 'vb';
      default:
        return fontKey;
    }
  }

  Future<void> _updateSingleField(String fieldKey, dynamic newValue) async {
    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> updates = {
        'documentId': _documentId,
        'fullname': _userFullName,
        'brandName': _userBrandName,
        'phone': _userPhone,
        'pathUrl': _userPathUrl,
        'bio': _userBio,
        'logoUrl': _userLogoUrl,
        'domainUrl': _userDomainUrl,
        'font': _userFont,
        'pageType': _userPageType,
        'changeLogoColor': _userChangeLogoColor,
        'saveContact': _userSaveContact,
        'viewPhoneNumber': _userViewPhoneNumber,
        'expireDate': _userExpireDate,
      };

      switch (fieldKey) {
        case _fieldFullname:
          updates['fullname'] = newValue.toString();
          break;
        case _fieldBrandName:
          updates['brandName'] = newValue.toString();
          break;
        case _fieldPhone:
          updates['phone'] = newValue.toString();
          break;
        case _fieldBio:
          updates['bio'] = newValue.toString();
          break;
        case _fieldDomainUrl:
          updates['domainUrl'] = newValue.toString();
          break;
        case _fieldFont:
          updates['font'] = newValue.toString();
          break;
        case _fieldChangeLogoColor:
          updates['changeLogoColor'] = newValue == 'true';
          break;
        case _fieldSaveContact:
          updates['saveContact'] = newValue == 'true';
          break;
        case _fieldViewPhoneNumber:
          updates['viewPhoneNumber'] = newValue == 'true';
          break;
      }

      final success = await AppwriteService.updateUser(
        documentId: updates['documentId'],
        fullname: updates['fullname'],
        brandName: updates['brandName'],
        phone: updates['phone'],
        pathUrl: updates['pathUrl'],
        bio: updates['bio'],
        logoUrl: updates['logoUrl'],
        domainUrl: updates['domainUrl'],
        font: updates['font'],
        pageType: updates['pageType'],
        changeLogoColor: updates['changeLogoColor'],
        saveContact: updates['saveContact'],
        viewPhoneNumber: updates['viewPhoneNumber'],
        expireDate: updates['expireDate'],
      );

      if (success) {
        await AppwriteService.saveUserSession(
          userId: SharedPrefManager.userId,
          email: SharedPrefManager.userEmail,
          fullName: updates['fullname'],
          phone: updates['phone'],
          pathUrl: updates['pathUrl'],
          documentId: updates['documentId'],
          brandName: updates['brandName'],
          logoUrl: updates['logoUrl'],
          bio: updates['bio'],
          domainUrl: updates['domainUrl'],
          font: updates['font'],
          pageType: updates['pageType'],
          visit: _userVisit,
          changeLogoColor: updates['changeLogoColor'],
          saveContact: updates['saveContact'],
          viewPhoneNumber: updates['viewPhoneNumber'],
          expireDate: updates['expireDate'],
        );
        _loadUserData();
        _showSnackbar('موفقیت', 'اطلاعات با موفقیت به‌روزرسانی شد');
      } else {
        _showSnackbar('خطا', 'به‌روزرسانی ناموفق بود', isError: true);
      }
    } catch (e) {
      _showSnackbar('خطا', 'خطا در به‌روزرسانی: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildLogoPicker() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _userLogoUrl.isNotEmpty
                  ? Colors.green.shade400
                  : Colors.blue.shade300,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: ImagePickerWithUploadAppwrite(
              initialImageUrl: _userLogoUrl.isNotEmpty ? _userLogoUrl : null,
              onImageUploaded: (url) async {
                setState(() => _isLoading = true);
                final success = await AppwriteService.updateUserLogo(
                  documentId: _documentId,
                  logoUrl: url,
                );
                if (success) {
                  _userLogoUrl = url;
                  _showSnackbar(
                    'موفقیت',
                    'عکس پروفایل با موفقیت به‌روزرسانی شد',
                  );
                  await _refreshUserData();
                } else {
                  _showSnackbar('خطا', 'خطا در ذخیره عکس', isError: true);
                }
                if (mounted) setState(() => _isLoading = false);
              },
              onImageDeleted: () async {
                setState(() => _isLoading = true);
                final success = await AppwriteService.updateUserLogo(
                  documentId: _documentId,
                  logoUrl: '',
                );
                if (success) {
                  _userLogoUrl = '';
                  _showSnackbar('موفقیت', 'عکس پروفایل حذف شد');
                  await _refreshUserData();
                } else {
                  _showSnackbar('خطا', 'خطا در حذف عکس', isError: true);
                }
                if (mounted) setState(() => _isLoading = false);
              },
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              placeHolderIcon: Typicons.camera,
              uploadFolder: 'profile_images',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'برای تغییر عکس کلیک کنید',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'فقط JPG و PNG',
            style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  Widget _buildPageTypeInfo() {
    final types = SharedPrefManager.userPageType;
    String status = '';
    Color color = Colors.grey;

    if (types.contains('profile') && types.length == 1) {
      status = '🔒 پروفایل (محدود: ۲ لینک + ۱ کارت)';
      color = Colors.blue;
    } else if (types.contains('basic')) {
      status = '✅ بیسیک (دسترسی کامل)';
      color = Colors.green;
    } else {
      status = '📌 ${types.join(' - ')}';
      color = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Typicons.info_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showSnackbar('خطا', 'باز کردن لینک ناموفق بود', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: false,
        title: 'پروفایل',
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw),
            onPressed: _refreshUserData,
            tooltip: 'به‌روزرسانی اطلاعات',
          ),
        ],
      ),
      body: _isLoggedIn
          ? _buildProfileContent()
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildProfileContent() {
    String fontFamily = 'vazir';
    if (_userFont == 'dm')
      fontFamily = 'dm';
    else if (_userFont == 'mh')
      fontFamily = 'mh';
   else if (_userFont == 'vb')
      fontFamily = 'vb';

    // 📋 لیست فیلدهای قابل ویرایش
    final editableFields = [
      EditFieldConfig(
        key: _fieldFullname,
        label: 'نام کامل',
        value: _userFullName,
        icon: Typicons.user,
        type: EditFieldType.text,
      ),
      EditFieldConfig(
        key: _fieldBrandName,
        label: 'نام برند',
        value: _userBrandName,
        icon: Typicons.briefcase,
        type: EditFieldType.text,
      ),
      EditFieldConfig(
        key: _fieldPhone,
        label: 'شماره تماس',
        value: _userPhone,
        icon: Typicons.headphones,
        type: EditFieldType.phone,
      ),
      EditFieldConfig(
        key: _fieldBio,
        label: 'بیوگرافی',
        value: _userBio,
        icon: Typicons.pencil,
        type: EditFieldType.multiline,
        maxLength: 800,
      ),
      EditFieldConfig(
        key: _fieldDomainUrl,
        label: 'آدرس دامنه',
        value: _userDomainUrl,
        icon: Typicons.globe,
        type: EditFieldType.text,
        hint: 'مثال: mysite.com',
      ),
      EditFieldConfig(
        key: _fieldFont,
        label: 'فونت',
        value: _userFont,
        icon: Typicons.comment,
        type: EditFieldType.chipSingle,
        options: ['vazir', 'dm', 'mh','vb'],
      ),
      EditFieldConfig(
        key: _fieldChangeLogoColor,
        label: 'تغییر تم روی لوگو',
        value: _userChangeLogoColor ? 'فعال' : 'غیرفعال',
        icon: Typicons.bookmark,
        type: EditFieldType.switchField,
        switchValue: _userChangeLogoColor,
      ),
      EditFieldConfig(
        key: _fieldSaveContact,
        label: 'ذخیره در مخاطبین',
        value: _userSaveContact ? 'فعال' : 'غیرفعال',
        icon: Typicons.contacts,
        type: EditFieldType.switchField,
        switchValue: _userSaveContact,
      ),
      EditFieldConfig(
        key: _fieldViewPhoneNumber,
        label: 'نمایش شماره تماس',
        value: _userViewPhoneNumber ? 'فعال' : 'غیرفعال',
        icon: Typicons.eye,
        type: EditFieldType.switchField,
        switchValue: _userViewPhoneNumber,
      ),
    ];

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLogoPicker(),
              const SizedBox(height: 16),
              _buildPageTypeInfo(),
              Text(
                'پروفایل',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(fontFamily: fontFamily),
              ),
              const SizedBox(height: 4),
              Text(
                _userFullName,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontFamily: fontFamily),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  final url = 'https://tmlinks.ir/${_userPathUrl}';
                  _launchUrl(url);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Typicons.link, size: 16, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      'tmlinks.ir/${_userPathUrl}',
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Typicons.shuffle, size: 14, color: Colors.blue),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 📋 لیست فیلدها
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: editableFields.asMap().entries.map((entry) {
                      final index = entry.key;
                      final field = entry.value;
                      final isLast = index == editableFields.length - 1;

                      return Column(
                        children: [
                          ListTile(
                            leading: Icon(field.icon, color: Colors.blue),
                            title: Text(field.label),
                            subtitle: Text(
                              field.displayValue,
                              style: const TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(
                              Typicons.edit,
                              color: Colors.blue,
                            ),
                            onTap: () {
                              switch (field.type) {
                                case EditFieldType.switchField:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: '',
                                    icon: field.icon,
                                    isSwitch: true,
                                    switchValue: field.switchValue ?? false,
                                  );
                                  break;

                                case EditFieldType.chipSingle:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: '',
                                    icon: field.icon,
                                    chipOptions: field.options,
                                    selectedChips: [field.value],
                                    isMultiSelectChip: false,
                                  );
                                  break;

                                case EditFieldType.chipMulti:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: '',
                                    icon: field.icon,
                                    chipOptions: field.options,
                                    selectedChips: field.value.split(','),
                                    isMultiSelectChip: true,
                                  );
                                  break;

                                case EditFieldType.multiline:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: field.value,
                                    icon: field.icon,
                                    keyboardType: TextInputType.multiline,
                                    maxLines: 3,
                                    maxLength: field.maxLength,
                                    hintText: field.hint,
                                  );
                                  break;

                                case EditFieldType.phone:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: field.value,
                                    icon: field.icon,
                                    keyboardType: TextInputType.phone,
                                    hintText: field.hint,
                                  );
                                  break;

                                default:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: field.value,
                                    icon: field.icon,
                                    keyboardType: TextInputType.text,
                                    hintText: field.hint,
                                  );
                              }
                            },
                          ),
                          if (!isLast) const Divider(height: 1),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 🚪 دکمه خروج
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _logout,
                icon: const Icon(Typicons.power_outline),
                label: const Text('خروج از حساب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditFieldBottomSheet extends StatefulWidget {
  final String fieldKey;
  final String label;
  final String currentValue;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final String? hintText;
  final bool isSwitch;
  final bool switchValue;
  final List<String>? chipOptions;
  final List<String>? selectedChips;
  final bool isMultiSelectChip;

  /// برای نمایش نام فارسی گزینه‌های chipSingle (مثل فونت‌ها).
  /// اگه لازم نداری، ندش - پیش‌فرض همون مقدار خام رو نشون می‌ده.
  final String Function(String value)? chipDisplayName;

  /// همون امضای _updateSingleField فعلی‌ات - بدون هیچ تغییری
  final Future<void> Function(String fieldKey, dynamic newValue) onSave;

  const EditFieldBottomSheet({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.currentValue,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.hintText,
    this.isSwitch = false,
    this.switchValue = false,
    this.chipOptions,
    this.selectedChips,
    this.isMultiSelectChip = false,
    this.chipDisplayName,
    required this.onSave,
  });

  @override
  State<EditFieldBottomSheet> createState() => _EditFieldBottomSheetState();
}

class _EditFieldBottomSheetState extends State<EditFieldBottomSheet> {
  // ✅ ساخته می‌شن فقط یک بار، در initState
  late final TextEditingController textController;
  late final FocusNode focusNode;

  late bool _switchValue;
  late String _singleChipValue;
  late List<String> _multiChipValues;

  bool _isSaving = false;

  bool get _isSingleChip =>
      widget.chipOptions != null &&
      widget.chipOptions!.isNotEmpty &&
      !widget.isMultiSelectChip;

  bool get _isMultiChip =>
      widget.chipOptions != null &&
      widget.chipOptions!.isNotEmpty &&
      widget.isMultiSelectChip;

  bool get _isPlainTextField =>
      !widget.isSwitch && !_isSingleChip && !_isMultiChip;

  @override
  void initState() {
    super.initState();

    textController = TextEditingController(text: widget.currentValue);
    focusNode = FocusNode();

    _switchValue = widget.switchValue;

    _singleChipValue = widget.selectedChips?.isNotEmpty == true
        ? widget.selectedChips!.first
        : (widget.chipOptions?.isNotEmpty == true
              ? widget.chipOptions!.first
              : '');

    _multiChipValues = List.from(widget.selectedChips ?? []);

    // ✅ فوکوس رو از همینجا مدیریت می‌کنیم، بدون نیاز به
    // postFrameCallback بیرون از تابع show (که در نسخه‌ی قبلی بود)
    if (_isPlainTextField) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    // ✅ dispose واقعی - در نسخه‌ی قبلی FocusNode اصلاً dispose نمی‌شد
    textController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    dynamic valueToSave;

    if (widget.isSwitch) {
      valueToSave = _switchValue.toString();
    } else if (_isSingleChip) {
      valueToSave = _singleChipValue;
    } else if (_isMultiChip) {
      valueToSave = _multiChipValues;
    } else {
      final newValue = textController.text.trim();
      if (newValue.isEmpty && widget.fieldKey != 'bio') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('خطا: لطفاً مقدار را وارد کنید'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      valueToSave = newValue;
    }

    setState(() => _isSaving = true);

    Navigator.pop(context); // بستن بات‌شیت قبل از کار async روی صفحه‌ی اصلی
    await widget.onSave(widget.fieldKey, valueToSave);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ بدون Padding دستی viewInsets.bottom - showModalBottomSheet با
    // isScrollControlled:true خودش این کار رو با AnimatedPadding انجام می‌ده.
    // اضافه کردنش دوباره اینجا باعث جمع دوبرابر و گپ خالی زیر کیبورد می‌شه.
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ویرایش ${widget.label}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 16),

              if (widget.isSwitch)
                _buildSwitchField()
              else if (_isSingleChip)
                _buildSingleChipField()
              else if (_isMultiChip)
                _buildMultiChipField()
              else
                _buildTextField(),

              const SizedBox(height: 16),
              _buildActionButtons(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchField() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _switchValue ? '✅ فعال' : '❌ غیرفعال',
                      style: TextStyle(
                        fontSize: 14,
                        color: _switchValue ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _switchValue,
                onChanged: (value) => setState(() => _switchValue = value),
                activeColor: Colors.blue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSingleChipField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'گزینه مورد نظر را انتخاب کنید:',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.chipOptions!.map((chip) {
            final isSelected = _singleChipValue == chip;
            return FilterChip(
              label: Text(widget.chipDisplayName?.call(chip) ?? chip),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _singleChipValue = chip);
              },
              selectedColor: Colors.blue.shade100,
              backgroundColor: Colors.grey.shade50,
              side: BorderSide(
                color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                width: 1.5,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMultiChipField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'گزینه‌های مورد نظر را انتخاب کنید:',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.chipOptions!.map((chip) {
            final isSelected = _multiChipValues.contains(chip);
            return FilterChip(
              label: Text(chip),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    if (!_multiChipValues.contains(chip))
                      _multiChipValues.add(chip);
                  } else {
                    _multiChipValues.remove(chip);
                  }
                });
              },
              selectedColor: Colors.blue.shade100,
              backgroundColor: Colors.grey.shade50,
              side: BorderSide(
                color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                width: 1.5,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: textController,
      focusNode: focusNode,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon, color: Colors.blue),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        hintText: widget.hintText ?? 'لطفاً ${widget.label} را وارد کنید',
        counterText: widget.maxLength != null ? null : '',
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      textDirection: TextDirection.rtl,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              '💾 ذخیره',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('لغو', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }
}

class SeoProfileScreen extends StatefulWidget {
  const SeoProfileScreen({super.key});

  @override
  State<SeoProfileScreen> createState() => _SeoProfileScreenState();
}

class _SeoProfileScreenState extends State<SeoProfileScreen> {
  // ============================================================
  // 📦 بخش مدیریت فایل‌های سئو - آپلود و حذف
  // ============================================================

  // ============================================================
  // 📝 ویجت مدیریت فایل تأیید گوگل
  // ============================================================
  Widget _buildGoogleVerificationSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Typicons.archive, color: Colors.red.shade700),
                const SizedBox(width: 8),
                const Text(
                  '🔑 تأیید گوگل (Google Search Console)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'فایل تأیید گوگل را آپلود کنید تا بتوانید سایت خود را در Search Console ثبت کنید.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            // نمایش وضعیت فعلی
            if (_googleVerificationUrl.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✅ فایل تأیید آپلود شده است',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                          Text(
                            _googleVerificationUrl,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: _isGoogleFileUploading
                          ? null
                          : _deleteGoogleVerificationFile,
                      tooltip: 'حذف فایل',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // دکمه آپلود
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGoogleFileUploading
                    ? null
                    : _uploadGoogleVerificationFile,
                icon: _isGoogleFileUploading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file),
                label: Text(
                  _googleVerificationUrl.isNotEmpty
                      ? '🔄 جایگزینی فایل تأیید'
                      : '📤 آپلود فایل تأیید گوگل',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _googleVerificationUrl.isNotEmpty
                      ? Colors.orange
                      : Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Typicons.info, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '💡 نام فایل باید به صورت googledadb485b800783c0.html باشد',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 📝 ویجت مدیریت robots.txt
  // ============================================================
  Widget _buildRobotsSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Typicons.rss_outline, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  '🤖 robots.txt',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'این فایل به ربات‌های گوگل می‌گوید که کدام صفحات را ایندکس کنند.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            // نمایش محتوای robots.txt
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '📄 محتوای robots.txt:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      if (_robotsUrl.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: _isRobotsUploading
                              ? null
                              : _deleteRobotsFile,
                          tooltip: 'حذف فایل',
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: SelectableText(
                      _getRobotsContent(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (_robotsUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '✅ آپلود شده در: $_robotsUrl',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // دکمه‌ها
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRobotsUploading || _profileUrl.isEmpty
                        ? null
                        : _uploadRobotsFile,
                    icon: _isRobotsUploading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(
                      _robotsUrl.isNotEmpty
                          ? '🔄 به‌روزرسانی'
                          : '📤 آپلود robots.txt',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (_robotsUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(_robotsUrl),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('مشاهده'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            if (_profileUrl.isEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚠️ ابتدا آدرس پروفایل را وارد کنید تا sitemap ساخته شود.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 📝 ویجت مدیریت sitemap.xml
  // ============================================================
  Widget _buildSitemapSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Typicons.map, color: Colors.green.shade700),
                const SizedBox(width: 8),
                const Text(
                  '🗺️ sitemap.xml',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'این فایل به گوگل می‌گوید که چه صفحاتی در سایت شما وجود دارند.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            // نمایش محتوای sitemap.xml
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '📄 محتوای sitemap.xml:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      if (_sitemapUrl.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: _isSitemapUploading
                              ? null
                              : _deleteSitemapFile,
                          tooltip: 'حذف فایل',
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: SelectableText(
                      _getSitemapContent(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (_sitemapUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '✅ آپلود شده در: $_sitemapUrl',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            // دکمه‌ها
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSitemapUploading || _profileUrl.isEmpty
                        ? null
                        : _uploadSitemapFile,
                    icon: _isSitemapUploading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(
                      _sitemapUrl.isNotEmpty
                          ? '🔄 به‌روزرسانی'
                          : '📤 آپلود sitemap.xml',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (_sitemapUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(_sitemapUrl),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('مشاهده'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            if (_profileUrl.isEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚠️ ابتدا آدرس پروفایل را وارد کنید تا sitemap ساخته شود.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔧 متدهای تولید محتوا
  // ============================================================

  String _getRobotsContent() {
    final domain = _profileUrl.isNotEmpty ? _buildProfileUrl(_profileUrl) : '';
    return '''
User-agent: *
Allow: /

Sitemap: $domain/sitemap.xml''';
  }

  String _getSitemapContent() {
    final domain = _profileUrl.isNotEmpty ? _buildProfileUrl(_profileUrl) : '';
    return '''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
    <url>
        <loc>$domain/</loc>
    </url>
</urlset>''';
  }

  // ============================================================
  // 📤 متد آپلود فایل تأیید گوگل
  // ============================================================

  bool _isGoogleFileUploading = false;
  bool _isRobotsUploading = false;
  bool _isSitemapUploading = false;

  Future<void> _uploadGoogleVerificationFile() async {
    try {
      // انتخاب فایل
      final input = html.FileUploadInputElement()..accept = '.html';
      input.click();

      await input.onChange.first;
      final files = input.files;

      if (files == null || files.isEmpty) return;

      final file = files.first;
      final fileName = file.name;

      // بررسی نام فایل
      if (!fileName.startsWith('google') || !fileName.endsWith('.html')) {
        _showSnackbar(
          'خطا',
          'نام فایل باید به صورت googledadb485b800783c0.html باشد',
          isError: true,
        );
        return;
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      final bytes = Uint8List.fromList(reader.result as List<int>);

      setState(() {
        _isGoogleFileUploading = true;
      });

      // آپلود به Arvan
      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'text/html',
        config: config,
        folder: 'seo',
      );

      if (result != null) {
        final newUrl = result['publicUrl'] ?? '';

        // 🔥 اگر فایل قبلی وجود داشت، حذف کن
        if (_googleVerificationUrl.isNotEmpty &&
            _googleVerificationUrl != newUrl) {
          await _deleteFileFromArvan(_googleVerificationUrl);
        }

        setState(() {
          _googleVerificationUrl = newUrl;
          _isGoogleFileUploading = false;
        });

        // ذخیره در دیتابیس
        await _saveField(_fieldGoogleVerificationUrl, _googleVerificationUrl);

        _showSnackbar('موفقیت', '✅ فایل تأیید گوگل با موفقیت آپلود شد');
      } else {
        setState(() {
          _isGoogleFileUploading = false;
        });
        _showSnackbar('خطا', '❌ خطا در آپلود فایل', isError: true);
      }
    } catch (e) {
      setState(() {
        _isGoogleFileUploading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📤 متد آپلود robots.txt
  // ============================================================

  Future<void> _uploadRobotsFile() async {
    if (_profileUrl.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً ابتدا آدرس پروفایل را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() {
      _isRobotsUploading = true;
    });

    try {
      final content = _getRobotsContent();
      final bytes = utf8.encode(content);
      final fileName = 'robots.txt';

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: Uint8List.fromList(bytes),
        fileName: fileName,
        mimeType: 'text/plain',
        config: config,
        folder: 'seo',
      );

      if (result != null) {
        final newUrl = result['publicUrl'] ?? '';

        // 🔥 اگر فایل قبلی وجود داشت، حذف کن
        if (_robotsUrl.isNotEmpty && _robotsUrl != newUrl) {
          await _deleteFileFromArvan(_robotsUrl);
        }

        setState(() {
          _robotsUrl = newUrl;
          _isRobotsUploading = false;
        });

        await _saveField(_fieldRobotsUrl, _robotsUrl);
        _showSnackbar('موفقیت', '✅ robots.txt با موفقیت آپلود شد');
      } else {
        setState(() {
          _isRobotsUploading = false;
        });
        _showSnackbar('خطا', '❌ خطا در آپلود robots.txt', isError: true);
      }
    } catch (e) {
      setState(() {
        _isRobotsUploading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📤 متد آپلود sitemap.xml
  // ============================================================

  Future<void> _uploadSitemapFile() async {
    if (_profileUrl.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً ابتدا آدرس پروفایل را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSitemapUploading = true;
    });

    try {
      final content = _getSitemapContent();
      final bytes = utf8.encode(content);
      final fileName = 'sitemap.xml';

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: Uint8List.fromList(bytes),
        fileName: fileName,
        mimeType: 'application/xml',
        config: config,
        folder: 'seo',
      );

      if (result != null) {
        final newUrl = result['publicUrl'] ?? '';

        // 🔥 اگر فایل قبلی وجود داشت، حذف کن
        if (_sitemapUrl.isNotEmpty && _sitemapUrl != newUrl) {
          await _deleteFileFromArvan(_sitemapUrl);
        }

        setState(() {
          _sitemapUrl = newUrl;
          _isSitemapUploading = false;
        });

        await _saveField(_fieldSitemapUrl, _sitemapUrl);
        _showSnackbar('موفقیت', '✅ sitemap.xml با موفقیت آپلود شد');
      } else {
        setState(() {
          _isSitemapUploading = false;
        });
        _showSnackbar('خطا', '❌ خطا در آپلود sitemap.xml', isError: true);
      }
    } catch (e) {
      setState(() {
        _isSitemapUploading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 🗑️ متدهای حذف فایل‌ها
  // ============================================================

  Future<void> _deleteGoogleVerificationFile() async {
    final confirm = await _showDeleteConfirmDialog('فایل تأیید گوگل');
    if (confirm != true) return;

    setState(() {
      _isGoogleFileUploading = true;
    });

    try {
      final urlToDelete = _googleVerificationUrl;
      await _deleteFileFromArvan(urlToDelete);

      setState(() {
        _googleVerificationUrl = '';
        _isGoogleFileUploading = false;
      });

      // 🔥 حذف از دیتابیس
      await _saveField(_fieldGoogleVerificationUrl, '');
      _showSnackbar('موفقیت', '✅ فایل تأیید گوگل با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isGoogleFileUploading = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  Future<void> _deleteRobotsFile() async {
    final confirm = await _showDeleteConfirmDialog('robots.txt');
    if (confirm != true) return;

    setState(() {
      _isRobotsUploading = true;
    });

    try {
      final urlToDelete = _robotsUrl;
      await _deleteFileFromArvan(urlToDelete);

      setState(() {
        _robotsUrl = '';
        _isRobotsUploading = false;
      });

      await _saveField(_fieldRobotsUrl, '');
      _showSnackbar('موفقیت', '✅ robots.txt با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isRobotsUploading = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  Future<void> _deleteSitemapFile() async {
    final confirm = await _showDeleteConfirmDialog('sitemap.xml');
    if (confirm != true) return;

    setState(() {
      _isSitemapUploading = true;
    });

    try {
      final urlToDelete = _sitemapUrl;
      await _deleteFileFromArvan(urlToDelete);

      setState(() {
        _sitemapUrl = '';
        _isSitemapUploading = false;
      });

      await _saveField(_fieldSitemapUrl, '');
      _showSnackbar('موفقیت', '✅ sitemap.xml با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isSitemapUploading = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  // ============================================================
  // 🔧 متدهای کمکی Arvan
  // ============================================================

  Future<Map<String, String>> _getArvanConfig() async {
    return {
      'accessKey': SharedPrefManager.arvanAccessKey,
      'secretKey': SharedPrefManager.arvanSecretKey,
      'bucket': SharedPrefManager.arvanBucket,
      'region': SharedPrefManager.arvanRegion,
      'endpoint': SharedPrefManager.arvanEndpoint,
      'serverUrl': 'https://arvan-upload.tmapp.ir',
      'publicBaseUrl': SharedPrefManager.arvanPublicBaseUrl,
      'profileId': SharedPrefManager.arvanProfileId,
    };
  }

  Future<Map<String, dynamic>?> _uploadToArvan({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required Map<String, String> config,
    String folder = 'seo',
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final finalFileName = '$folder/$timestamp-$safeFileName';

      final response = await dio.post(
        '${config['serverUrl']}/api/get-upload-url',
        data: {
          'fileName': finalFileName,
          'mimeType': mimeType,
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'publicBaseUrl': config['publicBaseUrl'],
        },
      );

      if (response.statusCode != 200 || response.data['ok'] != true) {
        print('❌ Error getting upload URL: ${response.data}');
        return null;
      }

      final uploadUrl = response.data['data']['uploadUrl'];
      final publicUrl = response.data['data']['publicUrl'];

      final uploadDio = Dio(
        BaseOptions(
          headers: {'Content-Type': mimeType, 'x-amz-acl': 'public-read'},
          responseType: ResponseType.plain,
          connectTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
          validateStatus: (status) => status! < 500,
        ),
      );

      final uploadResponse = await uploadDio.put(uploadUrl, data: bytes);

      if (uploadResponse.statusCode == 200) {
        return {'publicUrl': publicUrl, 'key': response.data['data']['key']};
      }

      print('❌ Upload failed with status: ${uploadResponse.statusCode}');
      return null;
    } catch (e) {
      print('❌ Upload error: $e');
      return null;
    }
  }

  Future<void> _deleteFileFromArvan(String fileUrl) async {
    if (fileUrl.isEmpty) return;

    try {
      final uri = Uri.parse(fileUrl);
      final path = uri.path;
      final key = path.startsWith('/') ? path.substring(1) : path;

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final config = await _getArvanConfig();
      final response = await dio.delete(
        '${config['serverUrl']}/api/delete-file',
        data: {
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'objectKey': key,
        },
      );

      if (response.statusCode == 200) {
        print('✅ File deleted successfully: $key');
      } else {
        print('⚠️ Delete response: ${response.statusCode} - ${response.data}');
      }
    } catch (e) {
      print('❌ Error deleting file: $e');
      rethrow;
    }
  }

  // ============================================================
  // 🔧 دیالوگ تأیید حذف
  // ============================================================

  Future<bool?> _showDeleteConfirmDialog(String fileName) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('حذف $fileName'),
        content: Text('آیا از حذف $fileName اطمینان دارید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🔧 باز کردن لینک در تب جدید
  // ============================================================

  void _openUrl(String url) {
    try {
      html.window.open(url, '_blank');
    } catch (e) {
      _showSnackbar('خطا', 'خطا در باز کردن لینک', isError: true);
    }
  }

  // ============================================================
  // 🔧 متدهای کمکی برای ساخت URL
  // ============================================================

  /// 🔥 ساخت profileUrl: https://aliasghar.ir (بدون / در انتها)
  String _buildProfileUrl(String input) {
    String url = input.trim();
    if (url.isEmpty) return '';

    // حذف https:// یا http:// اگر وجود داشته باشه
    url = url.replaceFirst(RegExp(r'^https?://'), '');

    // حذف / از ابتدا و انتها
    url = url.replaceAll(RegExp(r'^/+|/+$'), '');

    // اضافه کردن https://
    return 'https://$url';
  }

  /// 🔥 ساخت canonicalUrl: https://aliasghar.ir/ (با / در انتها)
  String _buildCanonicalUrl(String profileUrl) {
    if (profileUrl.isEmpty) return '';

    // اول profileUrl رو درست کن
    String url = _buildProfileUrl(profileUrl);

    // اگر آخرش / نبود، اضافه کن
    if (!url.endsWith('/')) {
      url = '$url/';
    }

    return url;
  }

  // ============================================================
  // 📋 داده‌های تیبل seo_profiles
  // ============================================================
  String _documentId = '';

  // فیلدهای اصلی
  String _displayName = '';
  String _brandName = '';
  String _jobTitle = '';
  String _description = '';
  String _location = '';
  String _profileUrl = '';

  // فیلدهای سئو
  String _seoTitle = '';
  String _seoDescription = '';

  // 🔥 فیلدهای JSON (به صورت List)
  List<String> _alternateNames = [];
  List<String> _searchTerms = [];
  List<String> _knowsAbout = [];

  // فیلدهای تصاویر
  String _launcherIcon = '';
  String _splashLogoLight = '';
  String _splashLogoDark = '';

  // فیلد PWA
  bool _pwaEnabled = true;

  // فیلد ارتباطی
  String _profileId = '';

  // 🆕 فیلدهای مدیریت فایل‌های سئو
  String _googleVerificationUrl = '';
  String _robotsUrl = '';
  String _sitemapUrl = '';

  // ============================================================
  // 📋 داده‌های تیبل seo_profiles
  // ============================================================

  bool _isLoading = false;
  bool _isSaving = false;

  // ============================================================
  // 📋 کلیدهای فیلدها
  // ============================================================
  // 🆕 ستون‌های جدید
  static const String _fieldGoogleVerificationUrl = 'google_verification_url';
  static const String _fieldRobotsUrl = 'robots_url';
  static const String _fieldSitemapUrl = 'sitemap_url';
  static const String _fieldDisplayName = 'displayName';
  static const String _fieldBrandName = 'brandName';
  static const String _fieldJobTitle = 'jobTitle';
  static const String _fieldDescription = 'description';
  static const String _fieldLocation = 'location';
  static const String _fieldProfileUrl = 'profileUrl';
  static const String _fieldSeoTitle = 'seoTitle';
  static const String _fieldSeoDescription = 'seoDescription';
  static const String _fieldCanonicalUrl = 'canonicalUrl';
  static const String _fieldAlternateNames = 'alternateNames';
  static const String _fieldSearchTerms = 'searchTerms';
  static const String _fieldKnowsAbout = 'knowsAbout';
  static const String _fieldLauncherIcon = 'launcherIcon';
  static const String _fieldSplashLogoLight = 'splashLogoLight';
  static const String _fieldSplashLogoDark = 'splashLogoDark';
  static const String _fieldPwaEnabled = 'pwaEnabled';

  // ============================================================
  // 📋 راهنمای کامل فیلدها
  // ============================================================
  Map<String, String> _getFieldHelp() {
    return {
      _fieldDisplayName:
          '✅ نامی که در صفحه نمایش داده می‌شود.\n'
          '📌 این نام در بالای صفحه و در معرفی شما نمایش داده می‌شود.\n'
          '📝 مثال: "وحید کرمی" یا "شرکت طراحی نوین"\n'
          '⭐ این فیلد الزامی است و حتماً باید پر شود.',

      _fieldBrandName:
          '✅ نام برند یا نام تجاری شما.\n'
          '📌 این نام به عنوان برند شما در صفحه نمایش داده می‌شود.\n'
          '📝 مثال: "vahid.ink" یا "ali.design"\n'
          '⭐ این فیلد الزامی است و حتماً باید پر شود.',

      _fieldJobTitle:
          '✅ عنوان شغلی یا تخصص اصلی شما.\n'
          '📌 این عنوان به موتورهای جستجو می‌گوید شما چه کاری انجام می‌دهید.\n'
          '📝 مثال: "تتو آرتیست" یا "گرافیست" یا "توسعه‌دهنده فلاتر"\n'
          '💡 این فیلد اختیاری است اما برای سئو بسیار مفید است.',

      _fieldDescription:
          '✅ توضیحات کامل درباره شما، کسب‌وکار یا برندتان.\n'
          '📌 این متن در صفحه و همچنین در نتایج جستجو نمایش داده می‌شود.\n'
          '📝 شامل: سابقه کاری، تخصص‌ها، خدمات و هر آنچه کاربران باید بدانند.\n'
          '💡 این فیلد اختیاری است اما برای معرفی کامل شما ضروری است.',

      _fieldLocation:
          '✅ موقعیت مکانی شما (شهر، استان یا کشور).\n'
          '📌 به موتورهای جستجو کمک می‌کند شما را در جستجوهای محلی پیدا کنند.\n'
          '📝 مثال: "تهران" یا "اصفهان" یا "Los Angeles"\n'
          '💡 این فیلد اختیاری است اما برای سئو محلی مفید است.',

      _fieldProfileUrl:
          '✅ آدرس وب‌سایت یا پروفایل شما.\n'
          '📌 فقط نام دامنه را وارد کنید (بدون https:// و بدون /).\n'
          '📝 مثال: "vahidink.ir" یا "tmlinks.ir"\n'
          '⭐ این فیلد الزامی است.\n'
          '🔧 سیستم به صورت خودکار:\n'
          '   • profileUrl: https://vahidink.ir\n'
          '   • canonicalUrl: https://vahidink.ir/\n'
          '💡 نیازی به وارد کردن https:// یا / نیست، سیستم خودکار انجام می‌دهد.\n'
          '⚠️ توجه: با تغییر این آدرس، canonicalUrl نیز به‌روزرسانی می‌شود.',

      _fieldSeoTitle:
          '✅ عنوان صفحه برای موتورهای جستجو.\n'
          '📌 این عنوان در نتایج جستجوی گوگل به عنوان لینک اصلی نمایش داده می‌شود.\n'
          '📝 مثال: "وحید کرمی | Vahid Tattoo | تتو آرتیست تهران"\n'
          '⚠️ حداکثر ۶۰ کاراکتر - اگر بیشتر باشد، گوگل آن را کوتاه می‌کند.\n'
          '💡 اگر خالی بماند، از ترکیب نام و برند شما ساخته می‌شود.',

      _fieldSeoDescription:
          '✅ توضیحات متا برای موتورهای جستجو.\n'
          '📌 این توضیحات در نتایج جستجوی گوگل زیر عنوان نمایش داده می‌شود.\n'
          '📝 مثال: "وحید کرمی با برند vahid.ink، تتو آرتیست تهران..."\n'
          '⚠️ حداکثر ۱۵۰-۱۶۰ کاراکتر - مهم‌ترین بخش برای جذب کاربر.\n'
          '💡 اگر خالی بماند، از توضیحات اصلی شما ساخته می‌شود.\n'
          '🎯 این متن باید جذاب باشد تا کاربر روی لینک شما کلیک کند.',

      _fieldAlternateNames:
          '✅ نام‌های جایگزین و نام‌های مستعار شما.\n'
          '📌 نام‌هایی که دیگران با آنها شما را می‌شناسند.\n'
          '📝 مثال: "Vahid Karami", "vahidink", "وحید اینک"\n'
          '⚠️ حداکثر ۵ نام - با دکمه + اضافه کنید.\n'
          '💡 این نام‌ها در Schema.org ثبت می‌شوند و به شناسایی بهتر شما کمک می‌کنند.',

      _fieldSearchTerms:
          '✅ عباراتی که می‌خواهید در گوگل با آنها پیدا شوید.\n'
          '📌 عباراتی که کاربران برای پیدا کردن شما تایپ می‌کنند.\n'
          '📝 مثال: "وحید کرمی تتو", "Vahid Tattoo", "تتو آرتیست تهران"\n'
          '⚠️ حداکثر ۵ عبارت - واقعی و طبیعی باشد، نه اسپم.\n'
          '💡 این عبارات در عنوان و توضیحات شما به صورت طبیعی استفاده می‌شوند.\n'
          '🎯 هدف این است که گوگل بفهمد شما با چه عباراتی شناخته می‌شوید.',

      _fieldKnowsAbout:
          '✅ تخصص‌ها و مهارت‌های اصلی شما.\n'
          '📌 موضوعاتی که در آنها تخصص دارید.\n'
          '📝 مثال: "Full Color Tattoo", "Gray Wash Tattoo", "Dark Lettering"\n'
          '⚠️ حداکثر ۵-۷ مورد - فقط تخصص‌های اصلی را وارد کنید.\n'
          '💡 این موارد در Schema.org به عنوان knowsAbout ثبت می‌شوند.\n'
          '🔍 به گوگل کمک می‌کند بفهمد در چه زمینه‌هایی فعالیت دارید.',

      _fieldLauncherIcon:
          '✅ آیکون برنامه - تصویری که به عنوان آیکون برنامه نمایش داده می‌شود.\n'
          '📌 این تصویر در صفحه اصلی موبایل و دسکتاپ به عنوان آیکون برنامه دیده می‌شود.\n'
          '📐 تصویر باید با پس‌زمینه سفید و لوگو در مرکز باشد.\n'
          '📏 ابعاد پیشنهادی: ۵۱۲x۵۱۲ پیکسل\n'
          '💡 برای انتخاب تصویر، روی دکمه + کلیک کنید.\n'
          '⭐ این فیلد الزامی است - برای PWA و favicon استفاده می‌شود.',

      _fieldSplashLogoLight:
          '✅ لوگوی اسپلش برای تم روشن.\n'
          '📌 تصویری که هنگام لود برنامه در حالت روشن نمایش داده می‌شود.\n'
          '📐 تصویر باید بدون پس‌زمینه باشد (فقط خود لوگو).\n'
          '💡 اگر لوگوی شما رنگی است، از همین تصویر برای تم تاریک هم استفاده می‌شود.\n'
          '⭐ این فیلد الزامی است - برای اسپلش اسکرین استفاده می‌شود.',

      _fieldSplashLogoDark:
          '✅ لوگوی اسپلش برای تم تاریک.\n'
          '📌 تصویری که هنگام لود برنامه در حالت تاریک نمایش داده می‌شود.\n'
          '📐 تصویر باید بدون پس‌زمینه باشد (فقط خود لوگو).\n'
          '📝 اگر لوگوی شما مشکی است، لوگوی سفید برای تم تاریک قرار دهید.\n'
          '💡 اگر خالی بماند، از لوگوی تم روشن استفاده می‌شود.\n'
          '🔵 این فیلد اختیاری است - فقط در صورت نیاز پر کنید.',

      _fieldPwaEnabled:
          '✅ فعال یا غیرفعال کردن قابلیت PWA.\n'
          '📌 PWA به کاربران اجازه می‌دهد برنامه را روی موبایل نصب کنند.\n'
          '📱 وقتی فعال باشد، کاربر می‌تواند برنامه را به صفحه اصلی اضافه کند.\n'
          '💡 پیش‌فرض: فعال (روشن)\n'
          '🔵 این فیلد اختیاری است - می‌توانید آن را غیرفعال کنید.',
    };
  }

  // ============================================================
  // 🔥 تبدیل List به JSON String - نسخه Generic
  // ============================================================
  String _listToJson<T>(List<T> list) {
    final stringList = list.map((e) => e.toString()).toList();
    return jsonEncode(stringList);
  }

  // ============================================================
  // ۲. پارس کننده JSON Array
  // ============================================================
  List<String> _parseJsonArray(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        // اگر خطا بود، خالی برگردون
      }
    }
    return [];
  }

  // ============================================================
  // ۱. مقداردهی اولیه و بارگذاری داده
  // ============================================================
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profileId = SharedPrefManager.userId;
      _profileId = profileId;

      final response = await AppwriteService.databases.listDocuments(
        databaseId: AppwriteService.databaseId,
        collectionId: 'seo_profiles',
        queries: [Query.equal('profile_id', profileId), Query.limit(1)],
      );

      if (response.documents.isNotEmpty) {
        final doc = response.documents.first;
        _documentId = doc.$id;

        _displayName = doc.data[_fieldDisplayName]?.toString() ?? '';
        _brandName = doc.data[_fieldBrandName]?.toString() ?? '';
        _jobTitle = doc.data[_fieldJobTitle]?.toString() ?? '';
        _description = doc.data[_fieldDescription]?.toString() ?? '';
        _location = doc.data[_fieldLocation]?.toString() ?? '';
        _profileUrl = doc.data[_fieldProfileUrl]?.toString() ?? '';

        _seoTitle = doc.data[_fieldSeoTitle]?.toString() ?? '';
        _seoDescription = doc.data[_fieldSeoDescription]?.toString() ?? '';

        // 🔥 پارس کردن JSON Arrays
        _alternateNames = _parseJsonArray(doc.data[_fieldAlternateNames]);
        _searchTerms = _parseJsonArray(doc.data[_fieldSearchTerms]);
        _knowsAbout = _parseJsonArray(doc.data[_fieldKnowsAbout]);

        _launcherIcon = doc.data[_fieldLauncherIcon]?.toString() ?? '';
        _splashLogoLight = doc.data[_fieldSplashLogoLight]?.toString() ?? '';
        _splashLogoDark = doc.data[_fieldSplashLogoDark]?.toString() ?? '';

        _pwaEnabled = doc.data[_fieldPwaEnabled] ?? true;

        // 🆕 بارگذاری فیلدهای جدید
        _googleVerificationUrl =
            doc.data[_fieldGoogleVerificationUrl]?.toString() ?? '';
        _robotsUrl = doc.data[_fieldRobotsUrl]?.toString() ?? '';
        _sitemapUrl = doc.data[_fieldSitemapUrl]?.toString() ?? '';
      }
    } catch (e) {
      print('❌ Error loading SEO profile: $e');
      _showSnackbar('خطا', 'خطا در بارگذاری اطلاعات: $e', isError: true);
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveField(String fieldKey, dynamic value) async {
    setState(() {
      _isSaving = true;
    });

    try {
      // 🔥 اگر فیلد JSON هست، به String تبدیل کن
      dynamic finalValue = value;
      if (fieldKey == _fieldAlternateNames ||
          fieldKey == _fieldSearchTerms ||
          fieldKey == _fieldKnowsAbout) {
        if (value is List) {
          finalValue = _listToJson(value);
        }
      }

      final data = <String, dynamic>{fieldKey: finalValue};

      if (_documentId.isNotEmpty) {
        await AppwriteService.databases.updateDocument(
          databaseId: AppwriteService.databaseId,
          collectionId: 'seo_profiles',
          documentId: _documentId,
          data: data,
        );
      } else {
        data['profile_id'] = _profileId;
        final response = await AppwriteService.databases.createDocument(
          databaseId: AppwriteService.databaseId,
          collectionId: 'seo_profiles',
          documentId: ID.unique(),
          data: data,
        );
        _documentId = response.$id;
      }

      // ✅ به‌روزرسانی متغیر محلی با Type Casting صحیح
      switch (fieldKey) {
        case _fieldDisplayName:
          _displayName = value.toString();
          break;
        case _fieldBrandName:
          _brandName = value.toString();
          break;
        case _fieldJobTitle:
          _jobTitle = value.toString();
          break;
        case _fieldDescription:
          _description = value.toString();
          break;
        case _fieldLocation:
          _location = value.toString();
          break;
        case _fieldProfileUrl:
          _profileUrl = value.toString();
          break;
        case _fieldSeoTitle:
          _seoTitle = value.toString();
          break;
        case _fieldSeoDescription:
          _seoDescription = value.toString();
          break;
        case _fieldCanonicalUrl:
          // این فیلد فقط برای ذخیره خودکار استفاده میشه
          break;

        // 🔥 فیلدهای JSON - با Cast صریح به List<String>
        case _fieldAlternateNames:
          _alternateNames = (value is List) ? value.cast<String>() : [];
          break;

        case _fieldSearchTerms:
          _searchTerms = (value is List) ? value.cast<String>() : [];
          break;

        case _fieldKnowsAbout:
          _knowsAbout = (value is List) ? value.cast<String>() : [];
          break;

        case _fieldLauncherIcon:
          _launcherIcon = value.toString();
          break;
        case _fieldSplashLogoLight:
          _splashLogoLight = value.toString();
          break;
        case _fieldSplashLogoDark:
          _splashLogoDark = value.toString();
          break;
        case _fieldPwaEnabled:
          _pwaEnabled = value == 'true' || value == true;
          break;
        // در switch case اضافه کن:

        case _fieldGoogleVerificationUrl:
          _googleVerificationUrl = value.toString();
          break;
        case _fieldRobotsUrl:
          _robotsUrl = value.toString();
          break;
        case _fieldSitemapUrl:
          _sitemapUrl = value.toString();
          break;
      }

      _showSnackbar('موفقیت', '✅ اطلاعات با موفقیت ذخیره شد');
    } catch (e) {
      print('❌ Error saving field $fieldKey: $e');
      _showSnackbar('خطا', 'خطا در ذخیره: $e', isError: true);
    }

    setState(() {
      _isSaving = false;
    });
  }

  // ============================================================
  // ۵. دیالوگ افزودن آیتم به Chips
  // ============================================================
  void _showAddChipDialog(String fieldKey, String label, List<String> items) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('افزودن به $label'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'مقدار را وارد کنید...',
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                setState(() {
                  items.add(value.trim());
                });
                _saveField(fieldKey, items);
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('لغو'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  setState(() {
                    items.add(value);
                  });
                  _saveField(fieldKey, items);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo.shade700,
              ),
              child: const Text('افزودن'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // ۶. انتخابگر تصویر با Arvan
  // ============================================================
  void _showImagePicker(String fieldKey, String currentValue) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getFieldLabel(fieldKey),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ImagePickerWithUpload(
                  initialImageUrl: currentValue.isNotEmpty
                      ? currentValue
                      : null,
                  onImageUploaded: (url) async {
                    Navigator.pop(context);
                    await _saveField(fieldKey, url);
                  },
                  onImageDeleted: () async {
                    Navigator.pop(context);
                    await _saveField(fieldKey, '');
                  },
                  width: 200,
                  height: 200,
                  fit: BoxFit.contain,
                  placeHolderIcon: Typicons.picture,
                  uploadFolder: 'seo_profiles',
                ),
                const SizedBox(height: 16),
                Text(
                  'برای انتخاب یا آپلود تصویر کلیک کنید',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (currentValue.isNotEmpty)
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _saveField(fieldKey, '');
                    },
                    child: const Text(
                      '🗑️ حذف تصویر',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 📝 مودال ویرایش URL با پیش‌نمایش
  // ============================================================
  void _showUrlEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
  }) {
    final TextEditingController controller = TextEditingController(
      text: currentValue,
    );

    String previewProfileUrl = '';
    String previewCanonicalUrl = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // محاسبه پیش‌نمایش
            final input = controller.text.trim();
            if (input.isNotEmpty) {
              previewProfileUrl = _buildProfileUrl(input);
              previewCanonicalUrl = _buildCanonicalUrl(input);
            } else {
              previewProfileUrl = '';
              previewCanonicalUrl = '';
            }

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ویرایش $label',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'فقط نام دامنه را وارد کنید (مثل: tmlinks.ir)',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // فیلد ورودی
                      TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'آدرس دامنه',
                          prefixIcon: Icon(Typicons.link, color: Colors.indigo),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          hintText: 'مثال: tmlinks.ir',
                          filled: true,
                          fillColor: Colors.grey,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),

                      const SizedBox(height: 16),

                      // 🔥 پیش‌نمایش URLهای ساخته شده
                      if (controller.text.trim().isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '🔮 پیش‌نمایش آدرس‌های ساخته شده:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '📌 profileUrl:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      previewProfileUrl,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.indigo.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '📌 canonicalUrl:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      previewCanonicalUrl,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.indigo.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Typicons.info,
                                      size: 16,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '💡 با ذخیره، هر دو آدرس به صورت خودکار ساخته می‌شوند.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // دکمه‌ها
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final value = controller.text.trim();
                                if (value.isEmpty) {
                                  _showSnackbar(
                                    'خطا',
                                    'لطفاً آدرس را وارد کنید',
                                    isError: true,
                                  );
                                  return;
                                }

                                Navigator.pop(context);

                                // 🔥 ذخیره profileUrl
                                await _saveField(_fieldProfileUrl, value);

                                // 🔥 ساخت و ذخیره canonicalUrl
                                final canonical = _buildCanonicalUrl(value);
                                await _saveField(_fieldCanonicalUrl, canonical);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                '💾 ذخیره',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                'لغو',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ============================================================
  // ۷. مودال ویرایش متن
  // ============================================================
  void _showEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hintText,
    bool isSwitch = false,
    bool switchValue = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _EditFieldBottomSheetSeo(
          fieldKey: fieldKey,
          label: label,
          currentValue: currentValue,
          icon: icon,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          hintText: hintText,
          isSwitch: isSwitch,
          switchValue: switchValue,
          onSave: _saveField,
        );
      },
    );
  }

  // ============================================================
  // ۸. دریافت نام فیلد
  // ============================================================
  String _getFieldLabel(String key) {
    final labels = {
      _fieldDisplayName: 'نام نمایشی',
      _fieldBrandName: 'نام برند',
      _fieldJobTitle: 'عنوان شغلی',
      _fieldDescription: 'توضیحات',
      _fieldLocation: 'موقعیت مکانی',
      _fieldProfileUrl: 'آدرس پروفایل',
      _fieldSeoTitle: 'عنوان سئو',
      _fieldSeoDescription: 'توضیحات سئو',
      _fieldAlternateNames: 'نام‌های جایگزین',
      _fieldSearchTerms: 'عبارات جستجو',
      _fieldKnowsAbout: 'تخصص‌ها',
      _fieldLauncherIcon: 'آیکون لانچر',
      _fieldSplashLogoLight: 'لوگوی اسپلش (تم روشن)',
      _fieldSplashLogoDark: 'لوگوی اسپلش (تم تاریک)',
      _fieldPwaEnabled: 'فعال بودن PWA',
    };
    return labels[key] ?? key;
  }

  // ============================================================
  // ۹. نمایش پیام
  // ============================================================
  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // 📝 ویجت فیلد متنی با راهنمای کامل
  // ============================================================
  Widget _buildTextFieldTile({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // مقدار فعلی
              Text(
                value.isNotEmpty ? value : 'خالی',
                style: TextStyle(
                  color: value.isNotEmpty
                      ? Colors.black87
                      : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 6),
              // ✅ راهنمای کامل
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.indigo.shade200, width: 0.5),
                ),
                child: Text(
                  helpText,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
              color: Colors.indigo,
            ),
            onPressed: () => _showEditModal(
              fieldKey: fieldKey,
              label: label,
              currentValue: value,
              icon: icon,
              keyboardType: keyboardType,
              maxLines: maxLines,
              maxLength: maxLength,
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 📝 ویجت فیلد ProfileUrl با نمایش خودکار canonicalUrl
  // ============================================================
  Widget _buildProfileUrlTile({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    // محاسبه URLهای ساخته شده
    String builtProfileUrl = '';
    String builtCanonicalUrl = '';

    if (value.isNotEmpty) {
      builtProfileUrl = _buildProfileUrl(value);
      builtCanonicalUrl = _buildCanonicalUrl(value);
    }

    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // مقدار ورودی کاربر
              Text(
                value.isNotEmpty ? value : 'خالی',
                style: TextStyle(
                  color: value.isNotEmpty
                      ? Colors.black87
                      : Colors.grey.shade500,
                ),
              ),

              // 🔥 نمایش URLهای ساخته شده (فقط-خواندنی)
              if (value.isNotEmpty) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '✅ آدرس‌های ساخته شده (فقط-خواندنی):',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Text(
                            '🔗 profileUrl: ',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            builtProfileUrl,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.indigo.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text(
                            '🔗 canonicalUrl: ',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            builtCanonicalUrl,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.indigo.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 6),
              // راهنما
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.indigo.shade200, width: 0.5),
                ),
                child: Text(
                  helpText,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
              color: Colors.indigo,
            ),
            onPressed: () => _showUrlEditModal(
              fieldKey: fieldKey,
              label: label,
              currentValue: value,
              icon: icon,
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 📝 ویجت Chips Input با راهنما
  // ============================================================
  Widget _buildChipsField({
    required String fieldKey,
    required String label,
    required List<String> items,
    required IconData icon,
    String hint = 'مقدار را وارد کنید و Enter بزنید',
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              items.isEmpty
                  ? Text(
                      'هیچ آیتمی اضافه نشده',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    )
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: items.map((item) {
                        return Chip(
                          label: Text(
                            item,
                            style: const TextStyle(fontSize: 12),
                          ),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () {
                            setState(() {
                              items.remove(item);
                            });
                            _saveField(fieldKey, items);
                          },
                          backgroundColor: Colors.indigo.shade50,
                          side: BorderSide(color: Colors.indigo.shade200),
                        );
                      }).toList(),
                    ),
              const SizedBox(height: 4),
              Text(
                helpText,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  height: 1.3,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Typicons.plus_outline, color: Colors.indigo),
            onPressed: () => _showAddChipDialog(fieldKey, label, items),
            tooltip: 'افزودن آیتم',
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 🖼️ ویجت نمایش تصویر با راهنما
  // ============================================================
  Widget _buildImageField({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
    bool isDarkLogo = false,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              value.isEmpty
                  ? Text(
                      'تصویری انتخاب نشده',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    )
                  : Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            value,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Typicons.picture,
                                  color: Colors.grey.shade400,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isDarkLogo ? 'لوگوی تم تاریک' : 'تصویر',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
              const SizedBox(height: 4),
              Text(
                helpText,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  height: 1.3,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
              color: Colors.indigo,
            ),
            onPressed: () => _showImagePicker(fieldKey, value),
            tooltip: value.isNotEmpty ? 'ویرایش تصویر' : 'افزودن تصویر',
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // ⚙️ ویجت Switch با راهنما
  // ============================================================
  Widget _buildSwitchTile({
    required String fieldKey,
    required String label,
    required bool value,
    required IconData icon,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value ? 'فعال ✅' : 'غیرفعال ❌',
                style: TextStyle(color: value ? Colors.green : Colors.red),
              ),
              const SizedBox(height: 4),
              Text(
                helpText,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  height: 1.3,
                ),
              ),
            ],
          ),
          trailing: Switch(
            value: value,
            onChanged: (newValue) {
              _saveField(fieldKey, newValue);
            },
            activeColor: Colors.indigo,
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت سئو پروفایل'),
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw),
            onPressed: _loadData,
            tooltip: 'به‌روزرسانی',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== توضیحات =====
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.indigo.shade200),
                    ),
                    child: const Row(
                      children: [
                        Icon(Typicons.info_outline, color: Colors.indigo),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'این اطلاعات برای سئو و شخصی‌سازی صفحه شما استفاده می‌شود.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ===== تصاویر =====
                  const Text(
                    '📸 تصاویر',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _buildImageField(
                          fieldKey: _fieldLauncherIcon,
                          label: 'آیکون لانچر',
                          value: _launcherIcon,
                          icon: Typicons.export_icon,
                        ),
                        _buildImageField(
                          fieldKey: _fieldSplashLogoLight,
                          label: 'لوگوی اسپلش (تم روشن)',
                          value: _splashLogoLight,
                          icon: Typicons.sun,
                        ),
                        _buildImageField(
                          fieldKey: _fieldSplashLogoDark,
                          label: 'لوگوی اسپلش (تم تاریک)',
                          value: _splashLogoDark,
                          icon: Typicons.feather,
                          isDarkLogo: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ===== اطلاعات اصلی =====
                  const Text(
                    '📋 اطلاعات اصلی',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _buildTextFieldTile(
                          fieldKey: _fieldDisplayName,
                          label: 'نام نمایشی',
                          value: _displayName,
                          icon: Typicons.user,
                        ),
                        _buildTextFieldTile(
                          fieldKey: _fieldBrandName,
                          label: 'نام برند',
                          value: _brandName,
                          icon: Typicons.briefcase,
                        ),
                        _buildTextFieldTile(
                          fieldKey: _fieldJobTitle,
                          label: 'عنوان شغلی',
                          value: _jobTitle,
                          icon: Typicons.briefcase,
                        ),
                        _buildTextFieldTile(
                          fieldKey: _fieldDescription,
                          label: 'توضیحات',
                          value: _description,
                          icon: Typicons.pencil,
                          maxLines: 3,
                          maxLength: 5000,
                        ),
                        _buildTextFieldTile(
                          fieldKey: _fieldLocation,
                          label: 'موقعیت مکانی',
                          value: _location,
                          icon: Typicons.location,
                        ),
                        // 🔥 فیلد ProfileUrl با نمایش خودکار canonicalUrl
                        _buildProfileUrlTile(
                          fieldKey: _fieldProfileUrl,
                          label: 'آدرس پروفایل',
                          value: _profileUrl,
                          icon: Typicons.link,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ===== اطلاعات سئو =====
                  const Text(
                    '🔍 اطلاعات سئو',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _buildTextFieldTile(
                          fieldKey: _fieldSeoTitle,
                          label: 'عنوان سئو',
                          value: _seoTitle,
                          icon: Typicons.ticket,
                          maxLength: 200,
                        ),
                        _buildTextFieldTile(
                          fieldKey: _fieldSeoDescription,
                          label: 'توضیحات سئو',
                          value: _seoDescription,
                          icon: Typicons.doc_text,
                          maxLines: 2,
                          maxLength: 500,
                        ),
                        // ❌ _fieldCanonicalUrl حذف شد - کاربر آن را نمی‌بیند
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ===== اطلاعات تکمیلی (JSON Arrays) =====
                  const Text(
                    '📌 اطلاعات تکمیلی',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _buildChipsField(
                          fieldKey: _fieldAlternateNames,
                          label: 'نام‌های جایگزین',
                          items: _alternateNames,
                          icon: Typicons.user_add,
                        ),
                        _buildChipsField(
                          fieldKey: _fieldSearchTerms,
                          label: 'عبارات جستجو',
                          items: _searchTerms,
                          icon: Typicons.search,
                        ),
                        _buildChipsField(
                          fieldKey: _fieldKnowsAbout,
                          label: 'تخصص‌ها',
                          items: _knowsAbout,
                          icon: Typicons.flag,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ===== تنظیمات =====
                  const Text(
                    '⚙️ تنظیمات',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _buildSwitchTile(
                          fieldKey: _fieldPwaEnabled,
                          label: 'فعال بودن PWA',
                          value: _pwaEnabled,
                          icon: Typicons.mobile,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  if (_documentId.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Typicons.check_outline,
                            color: Colors.green,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'شناسه سند: $_documentId',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // در بخش build، بعد از تنظیمات (⚙️ تنظیمات) اضافه کن:
                  const SizedBox(height: 16),

                  // ===== مدیریت فایل‌های سئو =====
                  const Text(
                    '🌐 مدیریت فایل‌های سئو',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // ۱. فایل تأیید گوگل
                  _buildGoogleVerificationSection(),

                  // ۲. robots.txt
                  _buildRobotsSection(),

                  // ۳. sitemap.xml
                  _buildSitemapSection(),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// 📝 باتم‌شیت ویرایش فیلد
// ============================================================
class _EditFieldBottomSheetSeo extends StatefulWidget {
  final String fieldKey;
  final String label;
  final String currentValue;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final String? hintText;
  final bool isSwitch;
  final bool switchValue;
  final Future<void> Function(String key, dynamic value) onSave;

  const _EditFieldBottomSheetSeo({
    required this.fieldKey,
    required this.label,
    required this.currentValue,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.hintText,
    this.isSwitch = false,
    this.switchValue = false,
    required this.onSave,
  });

  @override
  State<_EditFieldBottomSheetSeo> createState() =>
      _EditFieldBottomSheetStateSeo();
}

class _EditFieldBottomSheetStateSeo extends State<_EditFieldBottomSheetSeo> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;
  late bool _switchValue;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.currentValue);
    _focusNode = FocusNode();
    _switchValue = widget.switchValue;

    if (!widget.isSwitch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ویرایش ${widget.label}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              if (widget.isSwitch) _buildSwitchField() else _buildTextField(),

              const SizedBox(height: 16),
              _buildActionButtons(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _switchValue ? '✅ فعال' : '❌ غیرفعال',
                  style: TextStyle(
                    fontSize: 14,
                    color: _switchValue ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _switchValue,
            onChanged: (value) => setState(() => _switchValue = value),
            activeColor: Colors.indigo,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: _textController,
      focusNode: _focusNode,
      autofocus: true,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon, color: Colors.indigo),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        hintText: widget.hintText ?? 'لطفاً ${widget.label} را وارد کنید',
        counterText: widget.maxLength != null ? null : '',
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving
                ? null
                : () async {
                    setState(() => _isSaving = true);
                    Navigator.pop(context);
                    if (widget.isSwitch) {
                      await widget.onSave(widget.fieldKey, _switchValue);
                    } else {
                      final value = _textController.text.trim();
                      if (value.isEmpty && widget.fieldKey != 'description') {
                        _showSnackbar(
                          'خطا',
                          'لطفاً مقدار را وارد کنید',
                          isError: true,
                        );
                        setState(() => _isSaving = false);
                        return;
                      }
                      await widget.onSave(widget.fieldKey, value);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              '💾 ذخیره',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('لغو', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// class SeoProfileScreen extends StatefulWidget {
//   const SeoProfileScreen({super.key});
//
//   @override
//   State<SeoProfileScreen> createState() => _SeoProfileScreenState();
// }
//
// class _SeoProfileScreenState extends State<SeoProfileScreen> {
// // ============================================================
// // 📋 راهنمای کامل فیلدها - نسخه نهایی
// // ============================================================
// // ============================================================
// // 📋 کلیدهای فیلدها
// // ============================================================
//
//   static const String _fieldDisplayName = 'displayName';
//   static const String _fieldBrandName = 'brandName';
//   static const String _fieldJobTitle = 'jobTitle';
//   static const String _fieldDescription = 'description';
//   static const String _fieldLocation = 'location';
//   static const String _fieldProfileUrl = 'profileUrl';
//   static const String _fieldSeoTitle = 'seoTitle';
//   static const String _fieldSeoDescription = 'seoDescription';
//   static const String _fieldCanonicalUrl = 'canonicalUrl';
//   static const String _fieldAlternateNames = 'alternateNames';
//   static const String _fieldSearchTerms = 'searchTerms';
//   static const String _fieldKnowsAbout = 'knowsAbout';
//   static const String _fieldLauncherIcon = 'launcherIcon';
//   static const String _fieldSplashLogoLight = 'splashLogoLight';
//   static const String _fieldSplashLogoDark = 'splashLogoDark';
//   static const String _fieldPwaEnabled = 'pwaEnabled';
//
// // ============================================================
// // 🔧 متدهای کمکی برای ساخت URL
// // ============================================================
//
//   /// 🔥 ساخت URL کامل با https://
//   String _buildProfileUrl(String input) {
//     String url = input.trim();
//
//     // اگر خالی بود، خالی برگردون
//     if (url.isEmpty) return '';
//
//     // حذف https:// یا http:// اگر وجود داشته باشه
//     url = url.replaceFirst(RegExp(r'^https?://'), '');
//
//     // حذف / انتها
//     url = url.replaceFirst(RegExp(r'/$'), '');
//
//     // اضافه کردن https://
//     return 'https://$url';
//   }
//
//   /// 🔥 ساخت Canonical URL با https:// و / در انتها
//   String _buildCanonicalUrl(String profileUrl) {
//     if (profileUrl.isEmpty) return '';
//
//     // از متد _buildProfileUrl استفاده کن تا مطمئن بشی درست هست
//     String url = _buildProfileUrl(profileUrl);
//
//     // اگر آخرش / نبود، اضافه کن
//     if (!url.endsWith('/')) {
//       url = '$url/';
//     }
//
//     return url;
//   }
//
//   /// 🔥 بررسی و نرمال‌سازی URL
//   String _normalizeUrl(String input) {
//     String url = input.trim();
//     if (url.isEmpty) return '';
//
//     // اگر با http:// یا https:// شروع نشده بود، اضافه کن
//     if (!url.startsWith('http://') && !url.startsWith('https://')) {
//       url = 'https://$url';
//     }
//
//     return url;
//   }
//
// // ============================================================
// // 📝 ویجت فیلد ProfileUrl با راهنمای ویژه
// // ============================================================
//
//   Widget _buildProfileUrlTile({
//     required String fieldKey,
//     required String label,
//     required String value,
//     required IconData icon,
//   }) {
//     final helpText = _getFieldHelp()[fieldKey] ?? '';
//
//     // محاسبه URLهای ساخته شده
//     String displayValue = value;
//     String builtProfileUrl = '';
//     String builtCanonicalUrl = '';
//
//     if (value.isNotEmpty) {
//       builtProfileUrl = _buildProfileUrl(value);
//       builtCanonicalUrl = _buildCanonicalUrl(value);
//     }
//
//     return Column(
//       children: [
//         ListTile(
//           leading: Icon(icon, color: Colors.indigo.shade700),
//           title: Text(
//             label,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           subtitle: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // مقدار ورودی کاربر
//               Text(
//                 value.isNotEmpty ? value : 'خالی',
//                 style: TextStyle(
//                   color: value.isNotEmpty ? Colors.black87 : Colors.grey.shade500,
//                 ),
//               ),
//
//               // 🔥 نمایش URLهای ساخته شده
//               if (value.isNotEmpty) ...[
//                 const SizedBox(height: 4),
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.green.shade200),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(Icons.check_circle, color: Colors.green, size: 14),
//                           const SizedBox(width: 4),
//                           Text(
//                             '✅ آدرس ساخته شده:',
//                             style: TextStyle(
//                               fontSize: 11,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.green.shade700,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         '🔗 profileUrl: $builtProfileUrl',
//                         style: TextStyle(
//                           fontSize: 11,
//                           color: Colors.green.shade600,
//                         ),
//                       ),
//                       Text(
//                         '🔗 canonicalUrl: $builtCanonicalUrl',
//                         style: TextStyle(
//                           fontSize: 11,
//                           color: Colors.green.shade600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//
//               const SizedBox(height: 6),
//               // راهنما
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.indigo.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.indigo.shade200, width: 0.5),
//                 ),
//                 child: Text(
//                   helpText,
//                   style: TextStyle(
//                     fontSize: 11,
//                     color: Colors.grey.shade700,
//                     height: 1.5,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           trailing: IconButton(
//             icon: Icon(
//               value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
//               color: Colors.indigo,
//             ),
//             onPressed: () => _showUrlEditModal(
//               fieldKey: fieldKey,
//               label: label,
//               currentValue: value,
//               icon: icon,
//             ),
//           ),
//         ),
//         const Divider(height: 1),
//       ],
//     );
//   }
//
// // ============================================================
// // 📝 مودال ویرایش URL با پیش‌نمایش
// // ============================================================
//
//   void _showUrlEditModal({
//     required String fieldKey,
//     required String label,
//     required String currentValue,
//     required IconData icon,
//   }) {
//     final TextEditingController controller = TextEditingController(
//       text: currentValue,
//     );
//
//     String previewProfileUrl = '';
//     String previewCanonicalUrl = '';
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             // محاسبه پیش‌نمایش
//             final input = controller.text.trim();
//             if (input.isNotEmpty) {
//               previewProfileUrl = _buildProfileUrl(input);
//               previewCanonicalUrl = _buildCanonicalUrl(input);
//             } else {
//               previewProfileUrl = '';
//               previewCanonicalUrl = '';
//             }
//
//             return Container(
//               padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//               ),
//               child: SafeArea(
//                 top: false,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'ویرایش $label',
//                         style: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'فقط نام دامنه را وارد کنید (مثل: tmlinks.ir)',
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//
//                       // فیلد ورودی
//                       TextField(
//                         controller: controller,
//                         autofocus: true,
//                         decoration: const InputDecoration(
//                           labelText: 'آدرس دامنه',
//                           prefixIcon: Icon(Typicons.link, color: Colors.indigo),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.all(Radius.circular(12)),
//                           ),
//                           hintText: 'مثال: tmlinks.ir',
//                           filled: true,
//                           fillColor: Colors.grey,
//                         ),
//                         onChanged: (_) => setState(() {}),
//                       ),
//
//                       const SizedBox(height: 16),
//
//                       // 🔥 پیش‌نمایش URLهای ساخته شده
//                       if (controller.text.trim().isNotEmpty) ...[
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.green.shade50,
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(color: Colors.green.shade200),
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 '🔮 پیش‌نمایش آدرس‌های ساخته شده:',
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       '📌 profileUrl:',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey.shade600,
//                                       ),
//                                     ),
//                                     Text(
//                                       previewProfileUrl,
//                                       style: TextStyle(
//                                         fontSize: 14,
//                                         color: Colors.indigo.shade700,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       '📌 canonicalUrl:',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey.shade600,
//                                       ),
//                                     ),
//                                     Text(
//                                       previewCanonicalUrl,
//                                       style: TextStyle(
//                                         fontSize: 14,
//                                         color: Colors.indigo.shade700,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: Colors.blue.shade50,
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Icon(
//                                       Typicons.info,
//                                       size: 16,
//                                       color: Colors.blue,
//                                     ),
//                                     const SizedBox(width: 8),
//                                     Expanded(
//                                       child: Text(
//                                         '💡 با ذخیره، هر دو آدرس به صورت خودکار ساخته می‌شوند.',
//                                         style: TextStyle(
//                                           fontSize: 11,
//                                           color: Colors.blue.shade700,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//
//                       const SizedBox(height: 16),
//
//                       // دکمه‌ها
//                       Row(
//                         children: [
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () async {
//                                 final value = controller.text.trim();
//                                 if (value.isEmpty) {
//                                   _showSnackbar('خطا', 'لطفاً آدرس را وارد کنید', isError: true);
//                                   return;
//                                 }
//
//                                 Navigator.pop(context);
//
//                                 // 🔥 ذخیره profileUrl
//                                 await _saveField(_fieldProfileUrl, value);
//
//                                 // 🔥 ساخت و ذخیره canonicalUrl
//                                 final canonical = _buildCanonicalUrl(value);
//                                 await _saveField(_fieldCanonicalUrl, canonical);
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.indigo.shade700,
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 elevation: 2,
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                               ),
//                               child: const Text(
//                                 '💾 ذخیره',
//                                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: OutlinedButton(
//                               onPressed: () => Navigator.pop(context),
//                               style: OutlinedButton.styleFrom(
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                               ),
//                               child: const Text('لغو', style: TextStyle(fontSize: 16)),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//   Map<String, String> _getFieldHelp() {
//     return {
//       // ============================================================
//       // 📋 فیلدهای اصلی (Essential)
//       // ============================================================
//
//       _fieldDisplayName:
//       '✅ نامی که در صفحه نمایش داده می‌شود.\n'
//           '📌 این نام در بالای صفحه و در معرفی شما نمایش داده می‌شود.\n'
//           '📝 مثال: "وحید کرمی" یا "شرکت طراحی نوین"\n'
//           '⭐ این فیلد الزامی است و حتماً باید پر شود.',
//
//       _fieldBrandName:
//       '✅ نام برند یا نام تجاری شما.\n'
//           '📌 این نام به عنوان برند شما در صفحه نمایش داده می‌شود.\n'
//           '📝 مثال: "vahid.ink" یا "ali.design"\n'
//           '⭐ این فیلد الزامی است و حتماً باید پر شود.',
//
//       _fieldJobTitle:
//       '✅ عنوان شغلی یا تخصص اصلی شما.\n'
//           '📌 این عنوان به موتورهای جستجو می‌گوید شما چه کاری انجام می‌دهید.\n'
//           '📝 مثال: "تتو آرتیست" یا "گرافیست" یا "توسعه‌دهنده فلاتر"\n'
//           '💡 این فیلد اختیاری است اما برای سئو بسیار مفید است.',
//
//       _fieldDescription:
//       '✅ توضیحات کامل درباره شما، کسب‌وکار یا برندتان.\n'
//           '📌 این متن در صفحه و همچنین در نتایج جستجو نمایش داده می‌شود.\n'
//           '📝 شامل: سابقه کاری، تخصص‌ها، خدمات و هر آنچه کاربران باید بدانند.\n'
//           '💡 این فیلد اختیاری است اما برای معرفی کامل شما ضروری است.',
//
//       _fieldLocation:
//       '✅ موقعیت مکانی شما (شهر، استان یا کشور).\n'
//           '📌 به موتورهای جستجو کمک می‌کند شما را در جستجوهای محلی پیدا کنند.\n'
//           '📝 مثال: "تهران" یا "اصفهان" یا "Los Angeles"\n'
//           '💡 این فیلد اختیاری است اما برای سئو محلی مفید است.',
//
//       _fieldProfileUrl:
//       '✅ آدرس کامل وب‌سایت یا پروفایل شما.\n'
//           '📌 این آدرس به عنوان آدرس اصلی صفحه شما در نظر گرفته می‌شود.\n'
//           '📝 مثال: "https://vahidink.ir" یا "https://ali.design"\n'
//           '⭐ این فیلد الزامی است و حتماً باید پر شود.',
//
//       // ============================================================
//       // 📋 فیلدهای سئو (SEO)
//       // ============================================================
//
//       _fieldSeoTitle:
//       '✅ عنوان صفحه برای موتورهای جستجو.\n'
//           '📌 این عنوان در نتایج جستجوی گوگل به عنوان لینک اصلی نمایش داده می‌شود.\n'
//           '📝 مثال: "وحید کرمی | Vahid Tattoo | تتو آرتیست تهران"\n'
//           '⚠️ حداکثر ۶۰ کاراکتر - اگر بیشتر باشد، گوگل آن را کوتاه می‌کند.\n'
//           '💡 اگر خالی بماند، از ترکیب نام و برند شما ساخته می‌شود.',
//
//       _fieldSeoDescription:
//       '✅ توضیحات متا برای موتورهای جستجو.\n'
//           '📌 این توضیحات در نتایج جستجوی گوگل زیر عنوان نمایش داده می‌شود.\n'
//           '📝 مثال: "وحید کرمی با برند vahid.ink، تتو آرتیست تهران..."\n'
//           '⚠️ حداکثر ۱۵۰-۱۶۰ کاراکتر - مهم‌ترین بخش برای جذب کاربر.\n'
//           '💡 اگر خالی بماند، از توضیحات اصلی شما ساخته می‌شود.\n'
//           '🎯 این متن باید جذاب باشد تا کاربر روی لینک شما کلیک کند.',
//
//       _fieldCanonicalUrl:
//       '✅ آدرس اصلی و یکتا برای جلوگیری از محتوای تکراری.\n'
//           '📌 به گوگل می‌گوید کدام نسخه از صفحه شما اصلی‌ترین است.\n'
//           '📝 مثال: "https://vahidink.ir/" (حتماً با / در انتها)\n'
//           '💡 اگر خالی بماند، از آدرس پروفایل شما استفاده می‌شود.\n'
//           '🔍 این فیلد از افت رتبه به دلیل محتوای تکراری جلوگیری می‌کند.',
//
//       // ============================================================
//       // 📋 فیلدهای تکمیلی (Recommended)
//       // ============================================================
//
//       _fieldAlternateNames:
//       '✅ نام‌های جایگزین و نام‌های مستعار شما.\n'
//           '📌 نام‌هایی که دیگران با آنها شما را می‌شناسند.\n'
//           '📝 مثال: "Vahid Karami", "vahidink", "وحید اینک"\n'
//           '⚠️ حداکثر ۵ نام - با دکمه + اضافه کنید.\n'
//           '💡 این نام‌ها در Schema.org ثبت می‌شوند و به شناسایی بهتر شما کمک می‌کنند.',
//
//       _fieldSearchTerms:
//       '✅ عباراتی که می‌خواهید در گوگل با آنها پیدا شوید.\n'
//           '📌 عباراتی که کاربران برای پیدا کردن شما تایپ می‌کنند.\n'
//           '📝 مثال: "وحید کرمی تتو", "Vahid Tattoo", "تتو آرتیست تهران"\n'
//           '⚠️ حداکثر ۵ عبارت - واقعی و طبیعی باشد، نه اسپم.\n'
//           '💡 این عبارات در عنوان و توضیحات شما به صورت طبیعی استفاده می‌شوند.\n'
//           '🎯 هدف این است که گوگل بفهمد شما با چه عباراتی شناخته می‌شوید.',
//
//       _fieldKnowsAbout:
//       '✅ تخصص‌ها و مهارت‌های اصلی شما.\n'
//           '📌 موضوعاتی که در آنها تخصص دارید.\n'
//           '📝 مثال: "Full Color Tattoo", "Gray Wash Tattoo", "Dark Lettering"\n'
//           '⚠️ حداکثر ۵-۷ مورد - فقط تخصص‌های اصلی را وارد کنید.\n'
//           '💡 این موارد در Schema.org به عنوان knowsAbout ثبت می‌شوند.\n'
//           '🔍 به گوگل کمک می‌کند بفهمد در چه زمینه‌هایی فعالیت دارید.',
//
//       // ============================================================
//       // 🎨 فیلدهای تصاویر (Images)
//       // ============================================================
//
//       _fieldLauncherIcon:
//       '✅ آیکون برنامه - تصویری که به عنوان آیکون برنامه نمایش داده می‌شود.\n'
//           '📌 این تصویر در صفحه اصلی موبایل و دسکتاپ به عنوان آیکون برنامه دیده می‌شود.\n'
//           '📐 تصویر باید با پس‌زمینه سفید و لوگو در مرکز باشد.\n'
//           '📏 ابعاد پیشنهادی: ۵۱۲x۵۱۲ پیکسل\n'
//           '💡 برای انتخاب تصویر، روی دکمه + کلیک کنید.\n'
//           '⭐ این فیلد الزامی است - برای PWA و favicon استفاده می‌شود.',
//
//       _fieldSplashLogoLight:
//       '✅ لوگوی اسپلش برای تم روشن.\n'
//           '📌 تصویری که هنگام لود برنامه در حالت روشن نمایش داده می‌شود.\n'
//           '📐 تصویر باید بدون پس‌زمینه باشد (فقط خود لوگو).\n'
//           '💡 اگر لوگوی شما رنگی است، از همین تصویر برای تم تاریک هم استفاده می‌شود.\n'
//           '⭐ این فیلد الزامی است - برای اسپلش اسکرین استفاده می‌شود.',
//
//       _fieldSplashLogoDark:
//       '✅ لوگوی اسپلش برای تم تاریک.\n'
//           '📌 تصویری که هنگام لود برنامه در حالت تاریک نمایش داده می‌شود.\n'
//           '📐 تصویر باید بدون پس‌زمینه باشد (فقط خود لوگو).\n'
//           '📝 اگر لوگوی شما مشکی است، لوگوی سفید برای تم تاریک قرار دهید.\n'
//           '💡 اگر خالی بماند، از لوگوی تم روشن استفاده می‌شود.\n'
//           '🔵 این فیلد اختیاری است - فقط در صورت نیاز پر کنید.',
//
//       // ============================================================
//       // 📱 فیلدهای PWA
//       // ============================================================
//
//       _fieldPwaEnabled:
//       '✅ فعال یا غیرفعال کردن قابلیت PWA.\n'
//           '📌 PWA به کاربران اجازه می‌دهد برنامه را روی موبایل نصب کنند.\n'
//           '📱 وقتی فعال باشد، کاربر می‌تواند برنامه را به صفحه اصلی اضافه کند.\n'
//           '💡 پیش‌فرض: فعال (روشن)\n'
//           '🔵 این فیلد اختیاری است - می‌توانید آن را غیرفعال کنید.',
//     };
//   }
//
//
//
// // ============================================================
// // 📝 ویجت فیلد متنی با راهنما
// // ============================================================
// // ============================================================
// // 📝 ویجت فیلد متنی با راهنمای کامل
// // ============================================================
//
//   Widget _buildTextFieldTile({
//     required String fieldKey,
//     required String label,
//     required String value,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     int? maxLength,
//   }) {
//     final helpText = _getFieldHelp()[fieldKey] ?? '';
//
//     return Column(
//       children: [
//         ListTile(
//           leading: Icon(icon, color: Colors.indigo.shade700),
//           title: Text(
//             label,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           subtitle: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // مقدار فعلی
//               Text(
//                 value.isNotEmpty ? value : 'خالی',
//                 style: TextStyle(
//                   color: value.isNotEmpty ? Colors.black87 : Colors.grey.shade500,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               // ✅ راهنمای کامل
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.indigo.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.indigo.shade200, width: 0.5),
//                 ),
//                 child: Text(
//                   helpText,
//                   style: TextStyle(
//                     fontSize: 11,
//                     color: Colors.grey.shade700,
//                     height: 1.5,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           trailing: IconButton(
//             icon: Icon(
//               value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
//               color: Colors.indigo,
//             ),
//             onPressed: () => _showEditModal(
//               fieldKey: fieldKey,
//               label: label,
//               currentValue: value,
//               icon: icon,
//               keyboardType: keyboardType,
//               maxLines: maxLines,
//               maxLength: maxLength,
//             ),
//           ),
//         ),
//         const Divider(height: 1),
//       ],
//     );
//   }
//
//
// // ============================================================
// // 📝 ویجت Chips Input با راهنما
// // ============================================================
//
//   Widget _buildChipsField({
//     required String fieldKey,
//     required String label,
//     required List<String> items,
//     required IconData icon,
//     String hint = 'مقدار را وارد کنید و Enter بزنید',
//   }) {
//     final helpText = _getFieldHelp()[fieldKey] ?? '';
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ListTile(
//           leading: Icon(icon, color: Colors.indigo.shade700),
//           title: Text(
//             label,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           subtitle: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               items.isEmpty
//                   ? Text(
//                 'هیچ آیتمی اضافه نشده',
//                 style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
//               )
//                   : Wrap(
//                 spacing: 6,
//                 runSpacing: 6,
//                 children: items.map((item) {
//                   return Chip(
//                     label: Text(
//                       item,
//                       style: const TextStyle(fontSize: 12),
//                     ),
//                     deleteIcon: const Icon(Icons.close, size: 16),
//                     onDeleted: () {
//                       setState(() {
//                         items.remove(item);
//                       });
//                       _saveField(fieldKey, items);
//                     },
//                     backgroundColor: Colors.indigo.shade50,
//                     side: BorderSide(color: Colors.indigo.shade200),
//                   );
//                 }).toList(),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 helpText,
//                 style: TextStyle(
//                   fontSize: 11,
//                   color: Colors.grey.shade500,
//                   height: 1.3,
//                 ),
//               ),
//             ],
//           ),
//           trailing: IconButton(
//             icon: const Icon(Typicons.plus_outline, color: Colors.indigo),
//             onPressed: () => _showAddChipDialog(fieldKey, label, items),
//             tooltip: 'افزودن آیتم',
//           ),
//         ),
//         const Divider(height: 1),
//       ],
//     );
//   }
//
// // ============================================================
// // 🖼️ ویجت نمایش تصویر با راهنما
// // ============================================================
//
//   Widget _buildImageField({
//     required String fieldKey,
//     required String label,
//     required String value,
//     required IconData icon,
//     bool isDarkLogo = false,
//   }) {
//     final helpText = _getFieldHelp()[fieldKey] ?? '';
//
//     return Column(
//       children: [
//         ListTile(
//           leading: Icon(icon, color: Colors.indigo.shade700),
//           title: Text(
//             label,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           subtitle: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               value.isEmpty
//                   ? Text(
//                 'تصویری انتخاب نشده',
//                 style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
//               )
//                   : Row(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(8),
//                     child: Image.network(
//                       value,
//                       width: 50,
//                       height: 50,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) {
//                         return Container(
//                           width: 50,
//                           height: 50,
//                           color: Colors.grey.shade200,
//                           child: Icon(Typicons.picture, color: Colors.grey.shade400),
//                         );
//                       },
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       isDarkLogo ? 'لوگوی تم تاریک' : 'تصویر',
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 helpText,
//                 style: TextStyle(
//                   fontSize: 11,
//                   color: Colors.grey.shade500,
//                   height: 1.3,
//                 ),
//               ),
//             ],
//           ),
//           trailing: IconButton(
//             icon: Icon(
//               value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
//               color: Colors.indigo,
//             ),
//             onPressed: () => _showImagePicker(fieldKey, value),
//             tooltip: value.isNotEmpty ? 'ویرایش تصویر' : 'افزودن تصویر',
//           ),
//         ),
//         const Divider(height: 1),
//       ],
//     );
//   }
//
// // ============================================================
// // ⚙️ ویجت Switch با راهنما
// // ============================================================
//
//   Widget _buildSwitchTile({
//     required String fieldKey,
//     required String label,
//     required bool value,
//     required IconData icon,
//   }) {
//     final helpText = _getFieldHelp()[fieldKey] ?? '';
//
//     return Column(
//       children: [
//         ListTile(
//           leading: Icon(icon, color: Colors.indigo.shade700),
//           title: Text(
//             label,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           subtitle: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 value ? 'فعال ✅' : 'غیرفعال ❌',
//                 style: TextStyle(
//                   color: value ? Colors.green : Colors.red,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 helpText,
//                 style: TextStyle(
//                   fontSize: 11,
//                   color: Colors.grey.shade500,
//                   height: 1.3,
//                 ),
//               ),
//             ],
//           ),
//           trailing: Switch(
//             value: value,
//             onChanged: (newValue) {
//               _saveField(fieldKey, newValue);
//             },
//             activeColor: Colors.indigo,
//           ),
//         ),
//         const Divider(height: 1),
//       ],
//     );
//   }
// // ============================================================
// // ۱. مقداردهی اولیه و بارگذاری داده
// // ============================================================
//
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   Future<void> _loadData() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       final profileId = SharedPrefManager.userId;
//       _profileId = profileId;
//
//       final response = await AppwriteService.databases.listDocuments(
//         databaseId: AppwriteService.databaseId,
//         collectionId: 'seo_profiles',
//         queries: [
//           Query.equal('profile_id', profileId),
//           Query.limit(1),
//         ],
//       );
//
//       if (response.documents.isNotEmpty) {
//         final doc = response.documents.first;
//         _documentId = doc.$id;
//
//         _displayName = doc.data[_fieldDisplayName]?.toString() ?? '';
//         _brandName = doc.data[_fieldBrandName]?.toString() ?? '';
//         _jobTitle = doc.data[_fieldJobTitle]?.toString() ?? '';
//         _description = doc.data[_fieldDescription]?.toString() ?? '';
//         _location = doc.data[_fieldLocation]?.toString() ?? '';
//         _profileUrl = doc.data[_fieldProfileUrl]?.toString() ?? '';
//
//         _seoTitle = doc.data[_fieldSeoTitle]?.toString() ?? '';
//         _seoDescription = doc.data[_fieldSeoDescription]?.toString() ?? '';
//         _canonicalUrl = doc.data[_fieldCanonicalUrl]?.toString() ?? '';
//
//         // 🔥 پارس کردن JSON Arrays
//         _alternateNames = _parseJsonArray(doc.data[_fieldAlternateNames]);
//         _searchTerms = _parseJsonArray(doc.data[_fieldSearchTerms]);
//         _knowsAbout = _parseJsonArray(doc.data[_fieldKnowsAbout]);
//
//         _launcherIcon = doc.data[_fieldLauncherIcon]?.toString() ?? '';
//         _splashLogoLight = doc.data[_fieldSplashLogoLight]?.toString() ?? '';
//         _splashLogoDark = doc.data[_fieldSplashLogoDark]?.toString() ?? '';
//
//         _pwaEnabled = doc.data[_fieldPwaEnabled] ?? true;
//       }
//     } catch (e) {
//       print('❌ Error loading SEO profile: $e');
//       _showSnackbar('خطا', 'خطا در بارگذاری اطلاعات: $e', isError: true);
//     }
//
//     setState(() {
//       _isLoading = false;
//     });
//   }
//
// // ============================================================
// // ۲. پارس کننده JSON Array
// // ============================================================
//
//   List<String> _parseJsonArray(dynamic value) {
//     if (value == null) return [];
//     if (value is List) {
//       return value.map((e) => e.toString()).toList();
//     }
//     if (value is String) {
//       try {
//         final decoded = jsonDecode(value);
//         if (decoded is List) {
//           return decoded.map((e) => e.toString()).toList();
//         }
//       } catch (_) {
//         // اگر خطا بود، خالی برگردون
//       }
//     }
//     return [];
//   }
//
//
// // ============================================================
// // 🔥 تبدیل List به JSON String - نسخه Generic
// // ============================================================
//   String _listToJson<T>(List<T> list) {
//     final stringList = list.map((e) => e.toString()).toList();
//     return jsonEncode(stringList);
//   }
//
// // ============================================================
// // ۴. ذخیره فیلد (نسخه نهایی با رفع خطا)
// // ============================================================
//
//   Future<void> _saveField(String fieldKey, dynamic value) async {
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       // 🔥 اگر فیلد JSON هست، به String تبدیل کن
//       dynamic finalValue = value;
//       if (fieldKey == _fieldAlternateNames ||
//           fieldKey == _fieldSearchTerms ||
//           fieldKey == _fieldKnowsAbout) {
//         if (value is List) {
//           finalValue = _listToJson(value);
//         }
//       }
//
//       final data = <String, dynamic>{fieldKey: finalValue};
//
//       if (_documentId.isNotEmpty) {
//         await AppwriteService.databases.updateDocument(
//           databaseId: AppwriteService.databaseId,
//           collectionId: 'seo_profiles',
//           documentId: _documentId,
//           data: data,
//         );
//       } else {
//         data['profile_id'] = _profileId;
//         final response = await AppwriteService.databases.createDocument(
//           databaseId: AppwriteService.databaseId,
//           collectionId: 'seo_profiles',
//           documentId: ID.unique(),
//           data: data,
//         );
//         _documentId = response.$id;
//       }
//
//       // ✅ به‌روزرسانی متغیر محلی با Type Casting صحیح
//       switch (fieldKey) {
//         case _fieldDisplayName:
//           _displayName = value.toString();
//           break;
//         case _fieldBrandName:
//           _brandName = value.toString();
//           break;
//         case _fieldJobTitle:
//           _jobTitle = value.toString();
//           break;
//         case _fieldDescription:
//           _description = value.toString();
//           break;
//         case _fieldLocation:
//           _location = value.toString();
//           break;
//         case _fieldProfileUrl:
//           _profileUrl = value.toString();
//           break;
//         case _fieldSeoTitle:
//           _seoTitle = value.toString();
//           break;
//         case _fieldSeoDescription:
//           _seoDescription = value.toString();
//           break;
//         case _fieldCanonicalUrl:
//           _canonicalUrl = value.toString();
//           break;
//
//       // 🔥 فیلدهای JSON - با Cast صریح به List<String>
//         case _fieldAlternateNames:
//           _alternateNames = (value is List) ? value.cast<String>() : [];
//           break;
//
//         case _fieldSearchTerms:
//           _searchTerms = (value is List) ? value.cast<String>() : [];
//           break;
//
//         case _fieldKnowsAbout:
//           _knowsAbout = (value is List) ? value.cast<String>() : [];
//           break;
//
//         case _fieldLauncherIcon:
//           _launcherIcon = value.toString();
//           break;
//         case _fieldSplashLogoLight:
//           _splashLogoLight = value.toString();
//           break;
//         case _fieldSplashLogoDark:
//           _splashLogoDark = value.toString();
//           break;
//         case _fieldPwaEnabled:
//           _pwaEnabled = value == 'true' || value == true;
//           break;
//       }
//
//       _showSnackbar('موفقیت', '✅ اطلاعات با موفقیت ذخیره شد');
//     } catch (e) {
//       print('❌ Error saving field $fieldKey: $e');
//       _showSnackbar('خطا', 'خطا در ذخیره: $e', isError: true);
//     }
//
//     setState(() {
//       _isSaving = false;
//     });
//   }
//
// // ============================================================
// // ۵. دیالوگ افزودن آیتم به Chips
// // ============================================================
//
//   void _showAddChipDialog(String fieldKey, String label, List<String> items) {
//     final TextEditingController controller = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('افزودن به $label'),
//           content: TextField(
//             controller: controller,
//             decoration: InputDecoration(
//               hintText: 'مقدار را وارد کنید...',
//               border: const OutlineInputBorder(),
//             ),
//             onSubmitted: (value) {
//               if (value.isNotEmpty) {
//                 setState(() {
//                   items.add(value.trim());
//                 });
//                 _saveField(fieldKey, items);
//                 Navigator.pop(context);
//               }
//             },
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('لغو'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 final value = controller.text.trim();
//                 if (value.isNotEmpty) {
//                   setState(() {
//                     items.add(value);
//                   });
//                   _saveField(fieldKey, items);
//                   Navigator.pop(context);
//                 }
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.indigo.shade700,
//               ),
//               child: const Text('افزودن'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
// // ============================================================
// // ۶. انتخابگر تصویر با Arvan
// // ============================================================
//
//   void _showImagePicker(String fieldKey, String currentValue) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return Container(
//           padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//           ),
//           child: SafeArea(
//             top: false,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   _getFieldLabel(fieldKey),
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 ImagePickerWithUpload(
//                   initialImageUrl: currentValue.isNotEmpty ? currentValue : null,
//                   onImageUploaded: (url) async {
//                     Navigator.pop(context);
//                     await _saveField(fieldKey, url);
//                   },
//                   onImageDeleted: () async {
//                     Navigator.pop(context);
//                     await _saveField(fieldKey, '');
//                   },
//                   width: 200,
//                   height: 200,
//                   fit: BoxFit.contain,
//                   placeHolderIcon: Typicons.picture,
//                   uploadFolder: 'seo_profiles',
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   'برای انتخاب یا آپلود تصویر کلیک کنید',
//                   style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                 ),
//                 if (currentValue.isNotEmpty)
//                   TextButton(
//                     onPressed: () async {
//                       Navigator.pop(context);
//                       await _saveField(fieldKey, '');
//                     },
//                     child: const Text(
//                       '🗑️ حذف تصویر',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                 const SizedBox(height: 16),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
// // ============================================================
// // ۷. مودال ویرایش متن
// // ============================================================
//
//   void _showEditModal({
//     required String fieldKey,
//     required String label,
//     required String currentValue,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     int? maxLength,
//     String? hintText,
//     bool isSwitch = false,
//     bool switchValue = false,
//   }) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return _EditFieldBottomSheetSeo(
//           fieldKey: fieldKey,
//           label: label,
//           currentValue: currentValue,
//           icon: icon,
//           keyboardType: keyboardType,
//           maxLines: maxLines,
//           maxLength: maxLength,
//           hintText: hintText,
//           isSwitch: isSwitch,
//           switchValue: switchValue,
//           onSave: _saveField,
//         );
//       },
//     );
//   }
//
// // ============================================================
// // ۸. دریافت نام فیلد
// // ============================================================
//
//   String _getFieldLabel(String key) {
//     final labels = {
//       _fieldDisplayName: 'نام نمایشی',
//       _fieldBrandName: 'نام برند',
//       _fieldJobTitle: 'عنوان شغلی',
//       _fieldDescription: 'توضیحات',
//       _fieldLocation: 'موقعیت مکانی',
//       _fieldProfileUrl: 'آدرس پروفایل',
//       _fieldSeoTitle: 'عنوان سئو',
//       _fieldSeoDescription: 'توضیحات سئو',
//       _fieldCanonicalUrl: 'آدرس Canonical',
//       _fieldAlternateNames: 'نام‌های جایگزین',
//       _fieldSearchTerms: 'عبارات جستجو',
//       _fieldKnowsAbout: 'تخصص‌ها',
//       _fieldLauncherIcon: 'آیکون لانچر',
//       _fieldSplashLogoLight: 'لوگوی اسپلش (تم روشن)',
//       _fieldSplashLogoDark: 'لوگوی اسپلش (تم تاریک)',
//       _fieldPwaEnabled: 'فعال بودن PWA',
//     };
//     return labels[key] ?? key;
//   }
//
// // ============================================================
// // ۹. نمایش پیام
// // ============================================================
//
//   void _showSnackbar(String title, String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$title: $message'),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }
//   bool _isLoading = false;
//   bool _isSaving = false;
//
//   // ============================================================
//   // 📋 داده‌های تیبل seo_profiles
//   // ============================================================
//   String _documentId = '';
//
//   // فیلدهای اصلی
//   String _displayName = '';
//   String _brandName = '';
//   String _jobTitle = '';
//   String _description = '';
//   String _location = '';
//   String _profileUrl = '';
//
//   // فیلدهای سئو
//   String _seoTitle = '';
//   String _seoDescription = '';
//   String _canonicalUrl = '';
//
//   // 🔥 فیلدهای JSON (به صورت List)
//   List<String> _alternateNames = [];
//   List<String> _searchTerms = [];
//   List<String> _knowsAbout = [];
//
//   // فیلدهای تصاویر
//   String _launcherIcon = '';
//   String _splashLogoLight = '';
//   String _splashLogoDark = '';
//
//   // فیلد PWA
//   bool _pwaEnabled = true;
//
//   // فیلد ارتباطی
//   String _profileId = '';
//
//
//
//   // ============================================================
//   // Build
//   // ============================================================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('مدیریت سئو پروفایل'),
//         backgroundColor: Colors.indigo.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Typicons.arrows_cw),
//             onPressed: _loadData,
//             tooltip: 'به‌روزرسانی',
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ===== توضیحات =====
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.indigo.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.indigo.shade200),
//               ),
//               child: const Row(
//                 children: [
//                   Icon(Typicons.info_outline, color: Colors.indigo),
//                   SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       'این اطلاعات برای سئو و شخصی‌سازی صفحه شما استفاده می‌شود.',
//                       style: TextStyle(fontSize: 13),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== تصاویر =====
//             const Text(
//               '📸 تصاویر',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: [
//                   _buildImageField(
//                     fieldKey: _fieldLauncherIcon,
//                     label: 'آیکون لانچر',
//                     value: _launcherIcon,
//                     icon: Typicons.export_icon,
//                   ),
//                   _buildImageField(
//                     fieldKey: _fieldSplashLogoLight,
//                     label: 'لوگوی اسپلش (تم روشن)',
//                     value: _splashLogoLight,
//                     icon: Typicons.sun,
//                   ),
//                   _buildImageField(
//                     fieldKey: _fieldSplashLogoDark,
//                     label: 'لوگوی اسپلش (تم تاریک)',
//                     value: _splashLogoDark,
//                     icon: Typicons.feather,
//                     isDarkLogo: true,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== اطلاعات اصلی =====
//             const Text(
//               '📋 اطلاعات اصلی',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: [
//                   _buildTextFieldTile(
//                     fieldKey: _fieldDisplayName,
//                     label: 'نام نمایشی',
//                     value: _displayName,
//                     icon: Typicons.user,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldBrandName,
//                     label: 'نام برند',
//                     value: _brandName,
//                     icon: Typicons.briefcase,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldJobTitle,
//                     label: 'عنوان شغلی',
//                     value: _jobTitle,
//                     icon: Typicons.briefcase,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldDescription,
//                     label: 'توضیحات',
//                     value: _description,
//                     icon: Typicons.pencil,
//                     maxLines: 3,
//                     maxLength: 5000,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldLocation,
//                     label: 'موقعیت مکانی',
//                     value: _location,
//                     icon: Typicons.location,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldProfileUrl,
//                     label: 'آدرس پروفایل',
//                     value: _profileUrl,
//                     icon: Typicons.link,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== اطلاعات سئو =====
//             const Text(
//               '🔍 اطلاعات سئو',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: [
//                   _buildTextFieldTile(
//                     fieldKey: _fieldSeoTitle,
//                     label: 'عنوان سئو',
//                     value: _seoTitle,
//                     icon: Typicons.ticket,
//                     maxLength: 200,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldSeoDescription,
//                     label: 'توضیحات سئو',
//                     value: _seoDescription,
//                     icon: Typicons.doc_text,
//                     maxLines: 2,
//                     maxLength: 500,
//                   ),
//                   _buildTextFieldTile(
//                     fieldKey: _fieldCanonicalUrl,
//                     label: 'آدرس Canonical',
//                     value: _canonicalUrl,
//                     icon: Typicons.link,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== اطلاعات تکمیلی (JSON Arrays) =====
//             const Text(
//               '📌 اطلاعات تکمیلی',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: [
//                   _buildChipsField(
//                     fieldKey: _fieldAlternateNames,
//                     label: 'نام‌های جایگزین',
//                     items: _alternateNames,
//                     icon: Typicons.user_add,
//                   ),
//                   _buildChipsField(
//                     fieldKey: _fieldSearchTerms,
//                     label: 'عبارات جستجو',
//                     items: _searchTerms,
//                     icon: Typicons.search,
//                   ),
//                   _buildChipsField(
//                     fieldKey: _fieldKnowsAbout,
//                     label: 'تخصص‌ها',
//                     items: _knowsAbout,
//                     icon: Typicons.flag,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== تنظیمات =====
//             const Text(
//               '⚙️ تنظیمات',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: [
//                   _buildSwitchTile(
//                     fieldKey: _fieldPwaEnabled,
//                     label: 'فعال بودن PWA',
//                     value: _pwaEnabled,
//                     icon: Typicons.mobile,
//                   ),
//                 ],
//               ),
//             ),
//
//             const SizedBox(height: 16),
//             if (_documentId.isNotEmpty)
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Typicons.check_outline, color: Colors.green, size: 16),
//                     const SizedBox(width: 8),
//                     Text(
//                       'شناسه سند: $_documentId',
//                       style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//
// }
//
// // ============================================================
// // 📝 باتم‌شیت ویرایش فیلد
// // ============================================================
// class _EditFieldBottomSheetSeo extends StatefulWidget {
//   final String fieldKey;
//   final String label;
//   final String currentValue;
//   final IconData icon;
//   final TextInputType keyboardType;
//   final int maxLines;
//   final int? maxLength;
//   final String? hintText;
//   final bool isSwitch;
//   final bool switchValue;
//   final Future<void> Function(String key, dynamic value) onSave;
//
//   const _EditFieldBottomSheetSeo({
//     required this.fieldKey,
//     required this.label,
//     required this.currentValue,
//     required this.icon,
//     this.keyboardType = TextInputType.text,
//     this.maxLines = 1,
//     this.maxLength,
//     this.hintText,
//     this.isSwitch = false,
//     this.switchValue = false,
//     required this.onSave,
//   });
//
//   @override
//   State<_EditFieldBottomSheetSeo> createState() => _EditFieldBottomSheetStateSeo();
// }
//
// class _EditFieldBottomSheetStateSeo extends State<_EditFieldBottomSheetSeo> {
//   late final TextEditingController _textController;
//   late final FocusNode _focusNode;
//   late bool _switchValue;
//   bool _isSaving = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _textController = TextEditingController(text: widget.currentValue);
//     _focusNode = FocusNode();
//     _switchValue = widget.switchValue;
//
//     if (!widget.isSwitch) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) _focusNode.requestFocus();
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _textController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: SafeArea(
//         top: false,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'ویرایش ${widget.label}',
//                 style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//
//               if (widget.isSwitch)
//                 _buildSwitchField()
//               else
//                 _buildTextField(),
//
//               const SizedBox(height: 16),
//               _buildActionButtons(),
//               const SizedBox(height: 12),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSwitchField() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   widget.label,
//                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//                 ),
//                 Text(
//                   _switchValue ? '✅ فعال' : '❌ غیرفعال',
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: _switchValue ? Colors.green : Colors.red,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Switch(
//             value: _switchValue,
//             onChanged: (value) => setState(() => _switchValue = value),
//             activeColor: Colors.indigo,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTextField() {
//     return TextField(
//       controller: _textController,
//       focusNode: _focusNode,
//       autofocus: true,
//       decoration: InputDecoration(
//         labelText: widget.label,
//         prefixIcon: Icon(widget.icon, color: Colors.indigo),
//         border: const OutlineInputBorder(
//           borderRadius: BorderRadius.all(Radius.circular(12)),
//         ),
//         hintText: widget.hintText ?? 'لطفاً ${widget.label} را وارد کنید',
//         counterText: widget.maxLength != null ? null : '',
//         filled: true,
//         fillColor: Colors.grey.shade50,
//       ),
//       keyboardType: widget.keyboardType,
//       maxLines: widget.maxLines,
//       maxLength: widget.maxLength,
//     );
//   }
//
//   Widget _buildActionButtons() {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton(
//             onPressed: _isSaving ? null : () async {
//               setState(() => _isSaving = true);
//               Navigator.pop(context);
//               if (widget.isSwitch) {
//                 await widget.onSave(widget.fieldKey, _switchValue);
//               } else {
//                 final value = _textController.text.trim();
//                 if (value.isEmpty && widget.fieldKey != 'description') {
//                   _showSnackbar('خطا', 'لطفاً مقدار را وارد کنید', isError: true);
//                   setState(() => _isSaving = false);
//                   return;
//                 }
//                 await widget.onSave(widget.fieldKey, value);
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.indigo.shade700,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               elevation: 2,
//               padding: const EdgeInsets.symmetric(vertical: 14),
//             ),
//             child: const Text(
//               '💾 ذخیره',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: OutlinedButton(
//             onPressed: () => Navigator.pop(context),
//             style: OutlinedButton.styleFrom(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               padding: const EdgeInsets.symmetric(vertical: 14),
//             ),
//             child: const Text('لغو', style: TextStyle(fontSize: 16)),
//           ),
//         ),
//       ],
//     );
//   }
//
//   void _showSnackbar(String title, String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$title: $message'),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }
// }

// class SeoProfileScreen extends StatefulWidget {
//   const SeoProfileScreen({super.key});
//
//   @override
//   State<SeoProfileScreen> createState() => _SeoProfileScreenState();
// }
//
// class _SeoProfileScreenState extends State<SeoProfileScreen> {
//   bool _isLoading = false;
//   bool _isSaving = false;
//
//   // ============================================================
//   // 📋 داده‌های تیبل seo_profiles
//   // ============================================================
//   String _documentId = '';
//
//   // فیلدهای اصلی
//   String _displayName = '';
//   String _brandName = '';
//   String _jobTitle = '';
//   String _description = '';
//   String _location = '';
//   String _profileUrl = '';
//
//   // فیلدهای سئو
//   String _seoTitle = '';
//   String _seoDescription = '';
//   String _canonicalUrl = '';
//
//   // فیلدهای تکمیلی
//   String _alternateNames = '';
//   String _searchTerms = '';
//   String _knowsAbout = '';
//
//   // فیلدهای تصاویر
//   String _launcherIcon = '';
//   String _splashLogoLight = '';
//   String _splashLogoDark = '';
//
//   // فیلد PWA
//   bool _pwaEnabled = true;
//
//   // فیلد ارتباطی
//   String _profileId = '';
//
//   // ============================================================
//   // کلیدهای فیلدها
//   // ============================================================
//   static const String _fieldDisplayName = 'displayName';
//   static const String _fieldBrandName = 'brandName';
//   static const String _fieldJobTitle = 'jobTitle';
//   static const String _fieldDescription = 'description';
//   static const String _fieldLocation = 'location';
//   static const String _fieldProfileUrl = 'profileUrl';
//   static const String _fieldSeoTitle = 'seoTitle';
//   static const String _fieldSeoDescription = 'seoDescription';
//   static const String _fieldCanonicalUrl = 'canonicalUrl';
//   static const String _fieldAlternateNames = 'alternateNames';
//   static const String _fieldSearchTerms = 'searchTerms';
//   static const String _fieldKnowsAbout = 'knowsAbout';
//   static const String _fieldLauncherIcon = 'launcherIcon';
//   static const String _fieldSplashLogoLight = 'splashLogoLight';
//   static const String _fieldSplashLogoDark = 'splashLogoDark';
//   static const String _fieldPwaEnabled = 'pwaEnabled';
//
//   // ============================================================
//   // مقداردهی اولیه
//   // ============================================================
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   Future<void> _loadData() async {
//     setState(() {
//       _isLoading = true;
//     });
//
//     try {
//       final profileId = SharedPrefManager.userId;
//       _profileId = profileId;
//
//       final response = await AppwriteService.databases.listDocuments(
//         databaseId: AppwriteService.databaseId,
//         collectionId: 'seo_profiles',
//         queries: [
//           Query.equal('profile_id', profileId),
//           Query.limit(1),
//         ],
//       );
//
//       if (response.documents.isNotEmpty) {
//         final doc = response.documents.first;
//         _documentId = doc.$id;
//
//         _displayName = doc.data[_fieldDisplayName]?.toString() ?? '';
//         _brandName = doc.data[_fieldBrandName]?.toString() ?? '';
//         _jobTitle = doc.data[_fieldJobTitle]?.toString() ?? '';
//         _description = doc.data[_fieldDescription]?.toString() ?? '';
//         _location = doc.data[_fieldLocation]?.toString() ?? '';
//         _profileUrl = doc.data[_fieldProfileUrl]?.toString() ?? '';
//
//         _seoTitle = doc.data[_fieldSeoTitle]?.toString() ?? '';
//         _seoDescription = doc.data[_fieldSeoDescription]?.toString() ?? '';
//         _canonicalUrl = doc.data[_fieldCanonicalUrl]?.toString() ?? '';
//
//         _alternateNames = doc.data[_fieldAlternateNames]?.toString() ?? '';
//         _searchTerms = doc.data[_fieldSearchTerms]?.toString() ?? '';
//         _knowsAbout = doc.data[_fieldKnowsAbout]?.toString() ?? '';
//
//         _launcherIcon = doc.data[_fieldLauncherIcon]?.toString() ?? '';
//         _splashLogoLight = doc.data[_fieldSplashLogoLight]?.toString() ?? '';
//         _splashLogoDark = doc.data[_fieldSplashLogoDark]?.toString() ?? '';
//
//         _pwaEnabled = doc.data[_fieldPwaEnabled] ?? true;
//       }
//     } catch (e) {
//       print('❌ Error loading SEO profile: $e');
//       _showSnackbar('خطا', 'خطا در بارگذاری اطلاعات: $e', isError: true);
//     }
//
//     setState(() {
//       _isLoading = false;
//     });
//   }
//
//   // ============================================================
//   // ذخیره فیلد (ایجاد یا به‌روزرسانی)
//   // ============================================================
//   Future<void> _saveField(String fieldKey, dynamic value) async {
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       final data = <String, dynamic>{fieldKey: value};
//
//       if (_documentId.isNotEmpty) {
//         // به‌روزرسانی
//         await AppwriteService.databases.updateDocument(
//           databaseId: AppwriteService.databaseId,
//           collectionId: 'seo_profiles',
//           documentId: _documentId,
//           data: data,
//         );
//       } else {
//         // ایجاد جدید
//         data['profile_id'] = _profileId;
//         final response = await AppwriteService.databases.createDocument(
//           databaseId: AppwriteService.databaseId,
//           collectionId: 'seo_profiles',
//           documentId: ID.unique(),
//           data: data,
//         );
//         _documentId = response.$id;
//       }
//
//       // به‌روزرسانی متغیر محلی
//       switch (fieldKey) {
//         case _fieldDisplayName: _displayName = value.toString(); break;
//         case _fieldBrandName: _brandName = value.toString(); break;
//         case _fieldJobTitle: _jobTitle = value.toString(); break;
//         case _fieldDescription: _description = value.toString(); break;
//         case _fieldLocation: _location = value.toString(); break;
//         case _fieldProfileUrl: _profileUrl = value.toString(); break;
//         case _fieldSeoTitle: _seoTitle = value.toString(); break;
//         case _fieldSeoDescription: _seoDescription = value.toString(); break;
//         case _fieldCanonicalUrl: _canonicalUrl = value.toString(); break;
//         case _fieldAlternateNames: _alternateNames = value.toString(); break;
//         case _fieldSearchTerms: _searchTerms = value.toString(); break;
//         case _fieldKnowsAbout: _knowsAbout = value.toString(); break;
//         case _fieldLauncherIcon: _launcherIcon = value.toString(); break;
//         case _fieldSplashLogoLight: _splashLogoLight = value.toString(); break;
//         case _fieldSplashLogoDark: _splashLogoDark = value.toString(); break;
//         case _fieldPwaEnabled: _pwaEnabled = value == 'true' || value == true; break;
//       }
//
//       _showSnackbar('موفقیت', '✅ اطلاعات با موفقیت ذخیره شد');
//     } catch (e) {
//       print('❌ Error saving field $fieldKey: $e');
//       _showSnackbar('خطا', 'خطا در ذخیره: $e', isError: true);
//     }
//
//     setState(() {
//       _isSaving = false;
//     });
//   }
//
//   // ============================================================
//   // ویجت نمایش فیلد با قابلیت ویرایش
//   // ============================================================
//   Widget _buildEditableField({
//     required String fieldKey,
//     required String label,
//     required String value,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     int? maxLength,
//     String? hint,
//     bool isSwitch = false,
//     bool switchValue = false,
//     bool isImage = false,
//     bool isDarkLogo = false,
//   }) {
//     return Column(
//       children: [
//         ListTile(
//           leading: Icon(icon, color: Colors.blue.shade700),
//           title: Text(
//             label,
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           subtitle: isImage
//               ? _buildImagePreview(value, isDarkLogo)
//               : Text(
//             value.isNotEmpty ? value : 'خالی',
//             style: TextStyle(
//               color: value.isNotEmpty ? Colors.black87 : Colors.grey.shade500,
//             ),
//           ),
//           trailing: isImage
//               ? IconButton(
//             icon: Icon(
//               value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
//               color: Colors.blue,
//             ),
//             onPressed: () => _showImagePicker(fieldKey, value),
//             tooltip: value.isNotEmpty ? 'ویرایش تصویر' : 'افزودن تصویر',
//           )
//               : IconButton(
//             icon: Icon(
//               value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
//               color: Colors.blue,
//             ),
//             onPressed: () => _showEditModal(
//               fieldKey: fieldKey,
//               label: label,
//               currentValue: value,
//               icon: icon,
//               keyboardType: keyboardType,
//               maxLines: maxLines,
//               maxLength: maxLength,
//               hintText: hint,
//               isSwitch: isSwitch,
//               switchValue: switchValue,
//             ),
//           ),
//         ),
//         const Divider(height: 1),
//       ],
//     );
//   }
//
//   // ============================================================
//   // پیش‌نمایش تصویر
//   // ============================================================
//   Widget _buildImagePreview(String imageUrl, bool isDarkLogo) {
//     if (imageUrl.isEmpty) {
//       return Row(
//         children: [
//           Icon(Typicons.picture, color: Colors.grey.shade400, size: 40),
//           const SizedBox(width: 8),
//           Text(
//             'تصویری انتخاب نشده',
//             style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
//           ),
//         ],
//       );
//     }
//
//     return Row(
//       children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(8),
//           child: Image.network(
//             imageUrl,
//             width: 50,
//             height: 50,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) {
//               return Container(
//                 width: 50,
//                 height: 50,
//                 color: Colors.grey.shade200,
//                 child: Icon(Typicons.picture, color: Colors.grey.shade400),
//               );
//             },
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             isDarkLogo ? 'لوگوی تم تاریک' : 'تصویر',
//             style: const TextStyle(fontSize: 12, color: Colors.grey),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
//
//   // ============================================================
//   // 📸 انتخابگر تصویر با Arvan (از کد خودت)
//   // ============================================================
//   void _showImagePicker(String fieldKey, String currentValue) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return Container(
//           padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//           ),
//           child: SafeArea(
//             top: false,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   _getFieldLabel(fieldKey),
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 ImagePickerWithUpload(
//                   initialImageUrl: currentValue.isNotEmpty ? currentValue : null,
//                   onImageUploaded: (url) async {
//                     Navigator.pop(context);
//                     await _saveField(fieldKey, url);
//                   },
//                   onImageDeleted: () async {
//                     Navigator.pop(context);
//                     await _saveField(fieldKey, '');
//                   },
//                   width: 200,
//                   height: 200,
//                   fit: BoxFit.contain,
//                   placeHolderIcon: Typicons.picture,
//                   uploadFolder: 'seo_profiles',
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   'برای انتخاب یا آپلود تصویر کلیک کنید',
//                   style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                 ),
//                 if (currentValue.isNotEmpty)
//                   TextButton(
//                     onPressed: () async {
//                       Navigator.pop(context);
//                       await _saveField(fieldKey, '');
//                     },
//                     child: const Text(
//                       '🗑️ حذف تصویر',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ),
//                 const SizedBox(height: 16),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // ============================================================
//   // 📝 مودال ویرایش متن (الگوبرداری از صفحه لینک‌ها)
//   // ============================================================
//   void _showEditModal({
//     required String fieldKey,
//     required String label,
//     required String currentValue,
//     required IconData icon,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     int? maxLength,
//     String? hintText,
//     bool isSwitch = false,
//     bool switchValue = false,
//   }) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return _EditFieldBottomSheetSeo(
//           fieldKey: fieldKey,
//           label: label,
//           currentValue: currentValue,
//           icon: icon,
//           keyboardType: keyboardType,
//           maxLines: maxLines,
//           maxLength: maxLength,
//           hintText: hintText,
//           isSwitch: isSwitch,
//           switchValue: switchValue,
//           onSave: _saveField,
//         );
//       },
//     );
//   }
//
//   // ============================================================
//   // 📋 لیست فیلدها
//   // ============================================================
//   List<Map<String, dynamic>> get _fields {
//     return [
//       {'key': _fieldDisplayName, 'label': 'نام نمایشی', 'icon': Typicons.user, 'value': _displayName},
//       {'key': _fieldBrandName, 'label': 'نام برند', 'icon': Typicons.briefcase, 'value': _brandName},
//       {'key': _fieldJobTitle, 'label': 'عنوان شغلی', 'icon': Typicons.briefcase, 'value': _jobTitle},
//       {'key': _fieldDescription, 'label': 'توضیحات', 'icon': Typicons.pencil, 'value': _description, 'maxLines': 3, 'maxLength': 5000},
//       {'key': _fieldLocation, 'label': 'موقعیت مکانی', 'icon': Typicons.location, 'value': _location},
//       {'key': _fieldProfileUrl, 'label': 'آدرس پروفایل', 'icon': Typicons.link, 'value': _profileUrl},
//       {'key': _fieldSeoTitle, 'label': 'عنوان سئو', 'icon': Typicons.flow_parallel, 'value': _seoTitle, 'maxLength': 200},
//       {'key': _fieldSeoDescription, 'label': 'توضیحات سئو', 'icon': Typicons.doc_text, 'value': _seoDescription, 'maxLines': 2, 'maxLength': 500},
//       {'key': _fieldCanonicalUrl, 'label': 'آدرس Canonical', 'icon': Typicons.link, 'value': _canonicalUrl},
//       {'key': _fieldAlternateNames, 'label': 'نام‌های جایگزین', 'icon': Typicons.user_add, 'value': _alternateNames, 'maxLines': 2, 'maxLength': 2000},
//       {'key': _fieldSearchTerms, 'label': 'عبارات جستجو', 'icon': Typicons.search, 'value': _searchTerms, 'maxLines': 2, 'maxLength': 2000},
//       {'key': _fieldKnowsAbout, 'label': 'تخصص‌ها', 'icon': Typicons.flag, 'value': _knowsAbout, 'maxLines': 2, 'maxLength': 2000},
//       {'key': _fieldPwaEnabled, 'label': 'فعال بودن PWA', 'icon': Typicons.mobile, 'value': _pwaEnabled ? 'فعال' : 'غیرفعال', 'isSwitch': true, 'switchValue': _pwaEnabled},
//     ];
//   }
//
//   String _getFieldLabel(String key) {
//     for (final field in _fields) {
//       if (field['key'] == key) return field['label'];
//     }
//     return key;
//   }
//
//   // ============================================================
//   // پیام
//   // ============================================================
//   void _showSnackbar(String title, String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$title: $message'),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }
//
//   // ============================================================
//   // Build
//   // ============================================================
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('مدیریت سئو پروفایل'),
//         backgroundColor: Colors.indigo.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Typicons.arrows_cw),
//             onPressed: _loadData,
//             tooltip: 'به‌روزرسانی',
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ===== توضیحات =====
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.indigo.shade50,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.indigo.shade200),
//               ),
//               child: const Row(
//                 children: [
//                   Icon(Typicons.info_outline, color: Colors.indigo),
//                   SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       'این اطلاعات برای سئو و شخصی‌سازی صفحه شما استفاده می‌شود.',
//                       style: TextStyle(fontSize: 13),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== فیلدهای تصاویر =====
//             const Text(
//               '📸 تصاویر',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: [
//                   _buildEditableField(
//                     fieldKey: _fieldLauncherIcon,
//                     label: 'آیکون لانچر',
//                     value: _launcherIcon,
//                     icon: Typicons.laptop,
//                     isImage: true,
//                   ),
//                   _buildEditableField(
//                     fieldKey: _fieldSplashLogoLight,
//                     label: 'لوگوی اسپلش (تم روشن)',
//                     value: _splashLogoLight,
//                     icon: Typicons.sun,
//                     isImage: true,
//                   ),
//                   _buildEditableField(
//                     fieldKey: _fieldSplashLogoDark,
//                     label: 'لوگوی اسپلش (تم تاریک)',
//                     value: _splashLogoDark,
//                     icon: Typicons.home,
//                     isImage: true,
//                     isDarkLogo: true,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // ===== فیلدهای اصلی =====
//             const Text(
//               '📋 اطلاعات اصلی',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Card(
//               child: Column(
//                 children: _fields
//                     .where((f) => !['PWA'].contains(f['label']))
//                     .map((field) => _buildEditableField(
//                   fieldKey: field['key'],
//                   label: field['label'],
//                   value: field['value'],
//                   icon: field['icon'],
//                   maxLines: field['maxLines'] ?? 1,
//                   maxLength: field['maxLength'],
//                   isSwitch: field['isSwitch'] ?? false,
//                   switchValue: field['switchValue'] ?? false,
//                 ))
//                     .toList(),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//             if (_documentId.isNotEmpty)
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.shade100,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Typicons.check_outline, color: Colors.green, size: 16),
//                     const SizedBox(width: 8),
//                     Text(
//                       'شناسه سند: $_documentId',
//                       style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }

//
// ============================================================
// 📝 باتم‌شیت ویرایش فیلد (الگوبرداری از صفحه لینک‌ها)
// ============================================================
// class _EditFieldBottomSheetSeo extends StatefulWidget {
//   final String fieldKey;
//   final String label;
//   final String currentValue;
//   final IconData icon;
//   final TextInputType keyboardType;
//   final int maxLines;
//   final int? maxLength;
//   final String? hintText;
//   final bool isSwitch;
//   final bool switchValue;
//   final Future<void> Function(String key, dynamic value) onSave;
//
//   const _EditFieldBottomSheetSeo({
//     required this.fieldKey,
//     required this.label,
//     required this.currentValue,
//     required this.icon,
//     this.keyboardType = TextInputType.text,
//     this.maxLines = 1,
//     this.maxLength,
//     this.hintText,
//     this.isSwitch = false,
//     this.switchValue = false,
//     required this.onSave,
//   });
//
//   @override
//   State<_EditFieldBottomSheetSeo> createState() => _EditFieldBottomSheetStateSeo();
// }
//
// class _EditFieldBottomSheetStateSeo extends State<_EditFieldBottomSheetSeo> {
//   late final TextEditingController _textController;
//   late final FocusNode _focusNode;
//   late bool _switchValue;
//   bool _isSaving = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _textController = TextEditingController(text: widget.currentValue);
//     _focusNode = FocusNode();
//     _switchValue = widget.switchValue;
//
//     if (!widget.isSwitch) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) _focusNode.requestFocus();
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     _textController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: SafeArea(
//         top: false,
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'ویرایش ${widget.label}',
//                 style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//
//               if (widget.isSwitch)
//                 _buildSwitchField()
//               else
//                 _buildTextField(),
//
//               const SizedBox(height: 16),
//               _buildActionButtons(),
//               const SizedBox(height: 12),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSwitchField() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey.shade200),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   widget.label,
//                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//                 ),
//                 Text(
//                   _switchValue ? '✅ فعال' : '❌ غیرفعال',
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: _switchValue ? Colors.green : Colors.red,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Switch(
//             value: _switchValue,
//             onChanged: (value) => setState(() => _switchValue = value),
//             activeColor: Colors.indigo,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTextField() {
//     return TextField(
//       controller: _textController,
//       focusNode: _focusNode,
//       autofocus: true,
//       decoration: InputDecoration(
//         labelText: widget.label,
//         prefixIcon: Icon(widget.icon, color: Colors.indigo),
//         border: const OutlineInputBorder(
//           borderRadius: BorderRadius.all(Radius.circular(12)),
//         ),
//         hintText: widget.hintText ?? 'لطفاً ${widget.label} را وارد کنید',
//         counterText: widget.maxLength != null ? null : '',
//         filled: true,
//         fillColor: Colors.grey.shade50,
//       ),
//       keyboardType: widget.keyboardType,
//       maxLines: widget.maxLines,
//       maxLength: widget.maxLength,
//     );
//   }
//
//   Widget _buildActionButtons() {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton(
//             onPressed: _isSaving ? null : () async {
//               setState(() => _isSaving = true);
//               Navigator.pop(context);
//               if (widget.isSwitch) {
//                 await widget.onSave(widget.fieldKey, _switchValue);
//               } else {
//                 final value = _textController.text.trim();
//                 if (value.isEmpty && widget.fieldKey != 'description') {
//                   _showSnackbar('خطا', 'لطفاً مقدار را وارد کنید', isError: true);
//                   setState(() => _isSaving = false);
//                   return;
//                 }
//                 await widget.onSave(widget.fieldKey, value);
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.indigo.shade700,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               elevation: 2,
//               padding: const EdgeInsets.symmetric(vertical: 14),
//             ),
//             child: const Text(
//               '💾 ذخیره',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: OutlinedButton(
//             onPressed: () => Navigator.pop(context),
//             style: OutlinedButton.styleFrom(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               padding: const EdgeInsets.symmetric(vertical: 14),
//             ),
//             child: const Text('لغو', style: TextStyle(fontSize: 16)),
//           ),
//         ),
//       ],
//     );
//   }
//
//   void _showSnackbar(String title, String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$title: $message'),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }
// }
