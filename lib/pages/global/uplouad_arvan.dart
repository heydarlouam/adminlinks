import 'dart:async';

import 'dart:typed_data';
import 'dart:html' as html;

import 'package:adminlinks/data/datasources/local/arvan_local_storage.dart';
import 'package:adminlinks/injection.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:heic_to_png_jpg/heic_to_png_jpg.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:dio/dio.dart';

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
      final arvan = getIt<ArvanLocalStorage>();
      final config = {
        'accessKey': arvan.arvanAccessKey,
        'secretKey': arvan.arvanSecretKey,
        'bucket': arvan.arvanBucket,
        'region': arvan.arvanRegion,
        'endpoint': arvan.arvanEndpoint,
        'serverUrl':
            'https://pjoxrnfxmelbkvlrnrdt.supabase.co/functions/v1/Upload_Api',
        'publicBaseUrl': arvan.arvanPublicBaseUrl,
        'profileId': arvan.arvanProfileId,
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
      // final response = await dio.post(
      //   '${config['serverUrl']}/api/get-upload-url',
      final response = await dio.post(
        '${config['serverUrl']}/get-upload-url',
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
        '${config['serverUrl']}/delete-file',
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
