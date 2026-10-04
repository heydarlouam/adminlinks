import 'package:adminlinks/pages/global/uplouad_arvan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

class CertificateForm extends StatefulWidget {
  final Map<String, dynamic>? certificate;
  final bool hasArvanConfig; // 🆕
  final Future<void> Function(
    String imageUrl,
    String nameFa,
    String? linkUrl,
    int isActive,
  )
  onSave;
  final Future<void> Function()? onDelete;

  const CertificateForm({
    this.certificate,
    required this.hasArvanConfig, // 🆕
    required this.onSave,
    this.onDelete,
  });

  @override
  State<CertificateForm> createState() => _CertificateFormState();
}

class _CertificateFormState extends State<CertificateForm> {
  late final TextEditingController _nameFaController;
  late final TextEditingController _imageUrlController;
  late final TextEditingController _linkUrlController;
  late String _uploadedImageUrl;
  late bool _isActive;
  bool _isSaving = false;

  // 🆕 حالت آپلود: true = Arvan, false = URL دستی
  late bool _useArvanUpload;

  @override
  void initState() {
    super.initState();

    _uploadedImageUrl = widget.certificate?['image_url'] ?? '';
    _nameFaController = TextEditingController(
      text: widget.certificate?['name_fa'] ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.certificate?['image_url'] ?? '',
    );
    _linkUrlController = TextEditingController(
      text: widget.certificate?['link_url'] ?? '',
    );
    _isActive = (widget.certificate?['is_active'] ?? 1) == 1;

    _useArvanUpload = widget.hasArvanConfig;
  }

  @override
  void dispose() {
    _nameFaController.dispose();
    _imageUrlController.dispose();
    _linkUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final nameFa = _nameFaController.text.trim();

    if (nameFa.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً نام مجوز را وارد کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 🆕 عکس نهایی
    final finalImageUrl = _useArvanUpload
        ? _uploadedImageUrl
        : _imageUrlController.text.trim();

    if (finalImageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _useArvanUpload
                ? 'خطا: لطفاً تصویر مجوز را آپلود کنید'
                : 'خطا: لطفاً آدرس تصویر را وارد کنید',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    Navigator.pop(context);
    await widget.onSave(
      finalImageUrl,
      nameFa,
      _linkUrlController.text.trim(),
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
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.teal.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _useArvanUpload ? Typicons.cloud : Typicons.link,
                    color: Colors.teal,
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
                          if (v) {
                            _imageUrlController.clear();
                          } else {
                            _uploadedImageUrl = '';
                          }
                        });
                      },
                      activeColor: Colors.teal,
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
        // بخش عکس
        // ============================================================
        if (_useArvanUpload && widget.hasArvanConfig) ...[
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
                  '🖼️ تصویر مجوز *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'پس‌زمینه شفاف (PNG) پیشنهاد می‌شود',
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
                    width: 140,
                    height: 140,
                    fit: BoxFit.contain,
                    placeHolderIcon: Typicons.certificate,
                    uploadFolder: 'certificates',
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
                  '🔗 آدرس تصویر مجوز *',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _imageUrlController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Typicons.link, color: Colors.teal),
                    border: OutlineInputBorder(),
                    hintText: 'https://example.com/logo.png',
                  ),
                  keyboardType: TextInputType.url,
                  onChanged: (_) => setState(() {}),
                ),
                if (_imageUrlController.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _imageUrlController.text.trim(),
                          fit: BoxFit.contain,
                          errorBuilder: (c, e, s) => const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Typicons.warning, color: Colors.orange),
                                SizedBox(height: 4),
                                Text(
                                  'تصویر نامعتبر',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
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

        // نام مجوز
        TextField(
          controller: _nameFaController,
          decoration: const InputDecoration(
            labelText: 'نام مجوز *',
            prefixIcon: Icon(Typicons.pencil, color: Colors.teal),
            border: OutlineInputBorder(),
            hintText: 'مثال: اینماد',
          ),
        ),
        const SizedBox(height: 12),

        // لینک
        TextField(
          controller: _linkUrlController,
          decoration: const InputDecoration(
            labelText: 'لینک (اختیاری)',
            prefixIcon: Icon(Typicons.link, color: Colors.blue),
            border: OutlineInputBorder(),
            hintText: 'https://trustseal.enamad.ir/...',
          ),
          keyboardType: TextInputType.url,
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
        if (widget.certificate == null)
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('افزودن مجوز', style: TextStyle(fontSize: 16)),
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
