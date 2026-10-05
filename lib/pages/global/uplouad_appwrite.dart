import 'dart:async';

import 'dart:typed_data';
import 'dart:html' as html;

import 'package:adminlinks/data/repositories/storage_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

class ImagePickerWithUploadAppwrite extends StatefulWidget {
  final String? initialImageUrl;
  final Function(String) onImageUploaded;
  final Function()? onImageDeleted;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final IconData? placeHolderIcon;
  final String? uploadFolder;

  /// 🚫 اگر حساب منقضی شده باشد، انتخاب/آپلود/حذف تصویر مسدود می‌شود
  /// و به‌جای آن دیالوگِ «اعتبار حساب به پایان رسیده» نمایش داده می‌شود.
  final bool isExpired;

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
    this.isExpired = false,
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
  // انتخاب و آپلود عکس به Supabase Storage
  // ============================================================
  Future<void> _pickAndUploadImage() async {
    // 🚫 حساب منقضی: اجازهٔ آپلود تصویر جدید را نده
    if (widget.isExpired) {
      if (!mounted) return;
      ExpiredAccountGuard.blockIfExpired(context);
      return;
    }

    try {
      final input = html.FileUploadInputElement()
        ..accept = 'image/jpeg,image/png,image/webp,image/svg+xml';
      input.click();

      await input.onChange.first;
      final files = input.files;
      if (files == null || files.isEmpty) return;

      final file = files.first;
      final String fileType = file.type.toLowerCase();
      final String fileName = file.name.toLowerCase();

      final bool isValidFormat =
          fileType.contains('jpeg') ||
          fileType.contains('jpg') ||
          fileType.contains('png') ||
          fileType.contains('webp') ||
          fileType.contains('svg') ||
          fileName.endsWith('.jpg') ||
          fileName.endsWith('.jpeg') ||
          fileName.endsWith('.png') ||
          fileName.endsWith('.webp') ||
          fileName.endsWith('.svg');

      if (!isValidFormat) {
        _showSnack(
          '❌ فقط فرمت‌های JPG، PNG، WEBP و SVG پشتیبانی می‌شوند',
          Colors.red,
        );
        return;
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      final bytes = Uint8List.fromList(reader.result as List<int>);
      final String mimeType = file.type.isNotEmpty
          ? file.type
          : _getMimeType(file.name);

      if (bytes.isEmpty) {
        _showSnack('❌ خطا در خواندن فایل', Colors.red);
        return;
      }

      setState(() => _isUploading = true);

      // ✅ آپلود به Supabase Storage
      final result = await getIt<StorageRepository>().uploadFile(
        bytes: bytes,
        fileName: file.name,
        mimeType: mimeType,
      );

      result.fold(
        (_) {
          setState(() => _isUploading = false);
          _showSnack('❌ خطا در آپلود تصویر', Colors.red);
        },
        (r) async {
          // حذف عکس قدیمی
          if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
            final oldPath = getIt<StorageRepository>().extractFilePath(
              _currentImageUrl!,
            );
            if (oldPath != null) {
              await getIt<StorageRepository>().deleteFiles(paths: [oldPath]);
            }
          }

          setState(() {
            _currentImageUrl = r.publicUrl;
            _isUploading = false;
          });

          widget.onImageUploaded(r.publicUrl);
          _showSnack('✅ تصویر با موفقیت آپلود شد', Colors.green);
        },
      );
    } catch (e) {
      setState(() => _isUploading = false);
      _showSnack('❌ خطا: ${e.toString()}', Colors.red);
    }
  }

  // ============================================================
  // حذف عکس
  // ============================================================
  Future<void> _deleteCurrentImage() async {
    if (_currentImageUrl == null || _currentImageUrl!.isEmpty) return;

    // 🚫 حساب منقضی: اجازهٔ حذف تصویر را نده
    if (widget.isExpired) {
      if (!mounted) return;
      ExpiredAccountGuard.blockIfExpired(context);
      return;
    }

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

    setState(() => _isDeleting = true);

    try {
      final path = getIt<StorageRepository>().extractFilePath(
        _currentImageUrl!,
      );
      if (path != null) {
        await getIt<StorageRepository>().deleteFiles(paths: [path]);
      }

      setState(() {
        _currentImageUrl = null;
        _isDeleting = false;
      });

      widget.onImageUploaded('');
      widget.onImageDeleted?.call();
      _showSnack('✅ تصویر با موفقیت حذف شد', Colors.green);
    } catch (e) {
      setState(() => _isDeleting = false);
      _showSnack('❌ خطا در حذف: $e', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  String _getMimeType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'svg':
        return 'image/svg+xml';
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
                      errorBuilder: (_, __, ___) => _buildPlaceholder(),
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
                child: const Icon(
                  Typicons.camera,
                  size: 18,
                  color: Colors.white,
                ),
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
