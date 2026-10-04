import 'package:adminlinks/pages/global/multi_link_view.dart';
import 'package:adminlinks/pages/global/multi_links.dart';
import 'package:adminlinks/pages/global/uplouad_arvan.dart';
import 'package:flutter/material.dart';

import 'package:fluttericon/typicons_icons.dart';

class BannerForm extends StatefulWidget {
  final Map<String, dynamic>? banner;
  final bool hasArvanConfig;
  final Future<void> Function(
    String imageUrl,
    String? linkUrl,
    String? sortOrderInput, // 🆕 String? به جای int
    int isActive,
  )
  onSave;
  final Future<void> Function()? onDelete;

  const BannerForm({
    this.banner,
    required this.hasArvanConfig,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends State<BannerForm> {
  late final TextEditingController _imageUrlController;
  late final TextEditingController _sortOrderController;
  late String _uploadedImageUrl;
  late bool _isActive;
  bool _isSaving = false;
  late bool _useArvanUpload;

  // 🆕 لیست لینک‌ها
  late List<MultiLink> _links;

  @override
  void initState() {
    super.initState();

    _uploadedImageUrl = widget.banner?['image_url'] ?? '';
    _imageUrlController = TextEditingController(
      text: widget.banner?['image_url'] ?? '',
    );
    _sortOrderController = TextEditingController(
      text: (widget.banner?['sort_order'] ?? 0).toString(),
    );
    _isActive = (widget.banner?['is_active'] ?? 1) == 1;
    _useArvanUpload = widget.hasArvanConfig;

    // 🆕 پارس لینک‌های موجود
    _links = MultiLink.parseList(widget.banner?['link_url']);
  }

  @override
  void dispose() {
    _imageUrlController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final finalImageUrl = _useArvanUpload
        ? _uploadedImageUrl
        : _imageUrlController.text.trim();

    if (finalImageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _useArvanUpload
                ? 'خطا: لطفاً تصویر بنر را آپلود کنید'
                : 'خطا: لطفاً آدرس تصویر را وارد کنید',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    Navigator.pop(context);

    final linkUrlJson = MultiLink.encodeList(_links);

    // 🆕 sort_order رو به صورت String پاس بده (حتی اگه خالی باشه)
    final sortOrderInput = _sortOrderController.text.trim();

    await widget.onSave(
      finalImageUrl,
      linkUrlJson,
      sortOrderInput.isEmpty ? null : sortOrderInput, // 🆕
      _isActive ? 1 : 0,
    );
  }

  Future<void> _handleDelete() async {
    Navigator.pop(context);
    await widget.onDelete?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // 🆕 انتخاب منبع عکس
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.pink.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.pink.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _useArvanUpload ? Typicons.cloud : Typicons.link,
                    color: Colors.pink,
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
              if (widget.hasArvanConfig) ...[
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
                          // پاک کردن مقدار طرف مقابل
                          if (v) {
                            _imageUrlController.clear();
                          } else {
                            _uploadedImageUrl = '';
                          }
                        });
                      },
                      activeColor: Colors.pink,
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
        // بخش عکس (بر اساس حالت)
        // ============================================================
        if (_useArvanUpload && widget.hasArvanConfig) ...[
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
                  '🖼️ تصویر بنر *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'نسبت پیشنهادی: ۱۶:۹ (مثلاً ۱۲۰۰x۶۷۵)',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ImagePickerWithUpload(
                    initialImageUrl: _uploadedImageUrl.isNotEmpty
                        ? _uploadedImageUrl
                        : null,
                    onImageUploaded: (url) {
                      setState(() => _uploadedImageUrl = url);
                    },
                    onImageDeleted: () {
                      setState(() => _uploadedImageUrl = '');
                    },
                    width: 280,
                    height: 160,
                    fit: BoxFit.cover,
                    placeHolderIcon: Typicons.picture,
                    uploadFolder: 'banners',
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    _uploadedImageUrl.isEmpty
                        ? 'برای انتخاب و آپلود تصویر کلیک کنید'
                        : '✅ تصویر آپلود شد',
                    style: TextStyle(
                      fontSize: 11,
                      color: _uploadedImageUrl.isEmpty
                          ? Colors.grey.shade600
                          : Colors.green.shade700,
                      fontWeight: _uploadedImageUrl.isEmpty
                          ? FontWeight.normal
                          : FontWeight.bold,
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
                  '🔗 آدرس تصویر بنر *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Typicons.link, color: Colors.pink),
                    border: OutlineInputBorder(),
                    hintText: 'https://example.com/banner.jpg',
                  ),
                  keyboardType: TextInputType.url,
                  onChanged: (_) => setState(() {}),
                ),
                if (_imageUrlController.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _imageUrlController.text.trim(),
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
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: MultiLinkEditor(
            links: _links,
            primaryColor: Colors.pink.shade700,
            onChanged: (newLinks) {
              _links = newLinks;
            },
          ),
        ),
        const SizedBox(height: 12),

        // ترتیب نمایش
        TextField(
          controller: _sortOrderController,
          decoration: const InputDecoration(
            labelText: 'ترتیب نمایش',
            prefixIcon: Icon(Typicons.sort_numeric, color: Colors.purple),
            border: OutlineInputBorder(),
            hintText: 'خالی = آخر لیست',
            helperText: 'اگه خالی بذاری، خودکار میره آخر',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),

        // فعال/غیرفعال
        SwitchListTile(
          title: const Text('فعال'),
          subtitle: Text(_isActive ? 'فعال ✅' : 'غیرفعال ❌'),
          value: _isActive,
          onChanged: (v) => setState(() => _isActive = v),
          secondary: Icon(
            _isActive ? Icons.check_circle : Icons.cancel,
            color: _isActive ? Colors.green : Colors.red,
          ),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 16),

        // دکمه‌ها
        if (widget.banner == null)
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('افزودن بنر', style: TextStyle(fontSize: 16)),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
