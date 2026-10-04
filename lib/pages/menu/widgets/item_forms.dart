import 'package:adminlinks/pages/global/multi_link_view.dart';
import 'package:adminlinks/pages/global/multi_links.dart';
import 'package:adminlinks/pages/global/pick_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  List<MultiLink> _links = [];

  bool isActive = true;
  bool _isSaving = false;

  late final TextEditingController clickUrlController;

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

    final linksJson = MultiLink.encodeList(_links);

    await widget.onSave(
      title: title,
      description: descriptionController.text.trim(),
      imageUrl: imageUrl,
      price: priceController.text.trim(),
      clickUrl: linksJson, // ← JSON String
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
        ImagePickerField(
          currentImageUrl: imageUrlController.text.isNotEmpty
              ? imageUrlController.text
              : null,
          uploadFolder: widget.uploadFolder,
          primaryColor: widget.primaryColor, // 🆕
          onImageUploaded: (url) =>
              setState(() => imageUrlController.text = url),
          onImageDeleted: () => setState(() => imageUrlController.clear()),
        ),
        // _ImagePickerField(
        //   currentImageUrl: imageUrlController.text.isNotEmpty
        //       ? imageUrlController.text
        //       : null,
        //   uploadFolder: widget.uploadFolder,
        //   onImageUploaded: (url) =>
        //       setState(() => imageUrlController.text = url),
        //   onImageDeleted: () => setState(() => imageUrlController.clear()),
        // ),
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
        // 🆕 جایگزین TextField «لینک (اختیاری)»:
        MultiLinkEditor(
          links: _links,
          primaryColor: widget.primaryColor,
          onChanged: (newLinks) => _links = newLinks,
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
  late List<MultiLink> _links;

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
    isActive = widget.item['is_active'] ?? false;

    // 🆕 پارس لینک‌های موجود
    _links = MultiLink.parseList(widget.item['click_url']);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
    priceController.dispose();

    super.dispose();
  }

  Future<void> _handleSave() async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final imageUrl = imageUrlController.text.trim();
    final price = priceController.text.trim();

    if (title.isEmpty &&
        description.isEmpty &&
        imageUrl.isEmpty &&
        price.isEmpty &&
        _links.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا: لطفاً حداقل یکی از فیلدها را پر کنید'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context);

    final linksJson = MultiLink.encodeList(_links);

    await widget.onSave(
      title: title,
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
      imageUrl: imageUrlController.text.trim().isEmpty
          ? null
          : imageUrlController.text.trim(),
      price: priceController.text.trim().isEmpty
          ? null
          : priceController.text.trim(),
      clickUrl: linksJson, // ← JSON String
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
        ImagePickerField(
          currentImageUrl: imageUrlController.text.isNotEmpty
              ? imageUrlController.text
              : null,
          uploadFolder: widget.uploadFolder,
          primaryColor: widget.primaryColor, // 🆕
          onImageUploaded: (url) =>
              setState(() => imageUrlController.text = url),
          onImageDeleted: () => setState(() => imageUrlController.clear()),
        ),
        // _ImagePickerField(
        //   currentImageUrl: imageUrlController.text.isNotEmpty
        //       ? imageUrlController.text
        //       : null,
        //   uploadFolder: widget.uploadFolder,
        //   onImageUploaded: (url) =>
        //       setState(() => imageUrlController.text = url),
        //   onImageDeleted: () => setState(() => imageUrlController.clear()),
        // ),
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

        MultiLinkEditor(
          links: _links,
          primaryColor: widget.primaryColor,
          onChanged: (newLinks) => _links = newLinks,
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
