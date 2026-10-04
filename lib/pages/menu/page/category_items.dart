import 'dart:async';

import 'package:adminlinks/pages/menu/bloc/category_item_bloc.dart';
import 'package:adminlinks/pages/global/app_bar.dart';

import 'package:adminlinks/pages/global/expired_account_guard.dart';

import 'package:adminlinks/pages/menu/widgets/item_forms.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  late final CategoryItemBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<CategoryItemBloc>();
    _bloc.add(const CategoryItemLoadRequested());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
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
                            _bloc.add(
                              CategoryItemCreated(
                                title: title,
                                description: description,
                                imageUrl: imageUrl,
                                price: price,
                                clickUrl: clickUrl,
                                isActive: isActive,
                              ),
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
                            _bloc.add(
                              CategoryItemUpdated(
                                documentId: item['id'],
                                title: title,
                                description: description,
                                imageUrl: imageUrl,
                                price: price,
                                clickUrl: clickUrl,
                                isActive: isActive,
                              ),
                            );
                          },
                      onDelete: () async {
                        _bloc.add(CategoryItemDeleted(item['id']));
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
            onPressed: () => _bloc.add(const CategoryItemLoadRequested()),
            tooltip: 'به‌روزرسانی',
          ),
        ],
      ),

      body: BlocConsumer<CategoryItemBloc, CategoryItemState>(
        listener: (context, state) {
          final message = state.message;
          if (message == null) return;
          if (state.status == CategoryItemStatus.failure) {
            _showErrorSnackbar(message);
          } else {
            _showSuccessSnackbar(message);
          }
        },
        builder: (context, state) {
          final items = state.items;
          if (state.status == CategoryItemStatus.loading && items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return items.isEmpty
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
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isActive = item['is_active'] ?? false;
                    final hasImage =
                        item['image_url'] != null &&
                        item['image_url']!.isNotEmpty;
                    final hasDescription =
                        item['description'] != null &&
                        item['description']!.isNotEmpty;
                    final hasPrice =
                        item['price'] != null && item['price']!.isNotEmpty;
                    final hasClickUrl =
                        item['click_url'] != null &&
                        item['click_url']!.isNotEmpty;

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
                                        isMenu
                                            ? Typicons.menu
                                            : Typicons.briefcase,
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
                                icon: const Icon(
                                  Typicons.link,
                                  color: Colors.blue,
                                ),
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
