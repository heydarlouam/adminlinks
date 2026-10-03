import 'dart:async';

import 'package:adminlinks/pages/global/app_bar.dart';

import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:adminlinks/pages/global/multi_link_view.dart';
import 'package:adminlinks/pages/global/multi_links.dart';

import 'package:adminlinks/core/models/category_item_model.dart';
import 'package:adminlinks/data/repositories/category_item_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/pages/global/pick_file.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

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
      final items = await getIt<CategoryItemRepository>()
          .getCategoryItems(widget.categoryId)
          .then((r) => r.fold((_) => <CategoryItemModel>[], (i) => i));

      setState(() {
        _items = items.map((i) => i.toMap()).toList();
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

  void _showAddItemBottomSheet() {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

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

  void _showEditItemBottomSheet(Map<String, dynamic> item) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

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
      final newItem = await getIt<CategoryItemRepository>().createCategoryItem(
        profileCategoryId: widget.categoryId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        price: price,
        clickUrl: clickUrl,
        isActive: isActive,
      );

      newItem.fold(
        (_) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در افزودن آیتم'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (item) {
          setState(() {
            _items.add(item.toMap());
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ آیتم با موفقیت اضافه شد'),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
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
      final success = (await getIt<CategoryItemRepository>().updateCategoryItem(
        documentId: documentId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        price: price,
        clickUrl: clickUrl,
        isActive: isActive,
      )).isRight();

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
      final success = (await getIt<CategoryItemRepository>().deleteCategoryItem(
        documentId,
      )).isRight();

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
