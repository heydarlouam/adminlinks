import 'package:adminlinks/admin/service/offline.dart';

import 'package:adminlinks/admin/service/uplouad_arvan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

class ImagePickerField extends StatefulWidget {
  final String? currentImageUrl;
  final String uploadFolder;
  final ValueChanged<String> onImageUploaded;
  final VoidCallback onImageDeleted;
  final Color primaryColor;

  const ImagePickerField({
    required this.currentImageUrl,
    required this.uploadFolder,
    required this.onImageUploaded,
    required this.onImageDeleted,
    this.primaryColor = Colors.blue,
  });

  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  late bool _useArvanUpload;
  late bool _hasArvanConfig;
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _hasArvanConfig = _checkArvanConfig();
    _useArvanUpload = _hasArvanConfig;
    _urlController = TextEditingController(text: widget.currentImageUrl ?? '');
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  bool _checkArvanConfig() {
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
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage =
        widget.currentImageUrl != null && widget.currentImageUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🆕 انتخاب منبع عکس
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.primaryColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: widget.primaryColor.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _useArvanUpload ? Typicons.cloud : Typicons.link,
                    color: widget.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _useArvanUpload
                          ? '📤 آپلود از Arvan Cloud'
                          : '🔗 وارد کردن لینک عکس',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              if (_hasArvanConfig) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'استفاده از آپلود Arvan',
                      style: TextStyle(fontSize: 13),
                    ),
                    Switch(
                      value: _useArvanUpload,
                      onChanged: (v) {
                        setState(() {
                          _useArvanUpload = v;
                          if (v) {
                            // رفتن به حالت آپلود → URL رو پاک کن
                            _urlController.clear();
                            widget.onImageDeleted();
                          } else {
                            // رفتن به حالت URL → آپلود رو پاک کن
                          }
                        });
                      },
                      activeColor: widget.primaryColor,
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 4),
                Text(
                  '⚠️ تنظیمات Arvan یافت نشد — لینک عکس را دستی وارد کنید',
                  style: TextStyle(fontSize: 11, color: Colors.orange.shade700),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ============================================================
        // بخش عکس بر اساس حالت
        // ============================================================
        if (_useArvanUpload && _hasArvanConfig) ...[
          // آپلود با ImagePickerWithUpload
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🖼️ تصویر',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ImagePickerWithUpload(
                    initialImageUrl: widget.currentImageUrl,
                    onImageUploaded: widget.onImageUploaded,
                    onImageDeleted: widget.onImageDeleted,
                    width: 160,
                    height: 160,
                    fit: BoxFit.cover,
                    placeHolderIcon: Typicons.picture,
                    uploadFolder: widget.uploadFolder,
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    hasImage
                        ? '✅ تصویر آپلود شد'
                        : 'برای انتخاب و آپلود تصویر کلیک کنید',
                    style: TextStyle(
                      fontSize: 11,
                      color: hasImage
                          ? Colors.green.shade700
                          : Colors.grey.shade600,
                      fontWeight: hasImage
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          // TextField برای URL دستی
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🔗 آدرس تصویر',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Typicons.link, color: widget.primaryColor),
                    border: const OutlineInputBorder(),
                    hintText: 'https://example.com/image.jpg',
                  ),
                  keyboardType: TextInputType.url,
                  onChanged: (value) {
                    widget.onImageUploaded(value.trim());
                    setState(() {});
                  },
                ),
                if (_urlController.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _urlController.text.trim(),
                      width: double.infinity,
                      height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        height: 140,
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Typicons.warning, color: Colors.orange),
                              SizedBox(height: 4),
                              Text(
                                'تصویر قابل بارگذاری نیست',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
