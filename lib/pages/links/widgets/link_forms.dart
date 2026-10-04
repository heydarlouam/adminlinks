import 'package:adminlinks/pages/global/uplouad_arvan.dart';
import 'package:flutter/material.dart';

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
