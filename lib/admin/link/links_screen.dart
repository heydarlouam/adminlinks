import 'dart:async';

import 'package:adminlinks/admin/link/address/address.dart';

import 'package:adminlinks/admin/global/expired_account_guard.dart';
import 'package:adminlinks/core/models/link_catalog_model.dart';
import 'package:adminlinks/core/models/link_model.dart';
import 'package:adminlinks/data/datasources/local/access_local_storage.dart';
import 'package:adminlinks/data/datasources/local/arvan_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/category_repository.dart';
import 'package:adminlinks/data/repositories/link_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/admin/service/uplouad_arvan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class LinksScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const LinksScreen({super.key, this.onMenuPressed});

  @override
  State<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends State<LinksScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _userLinks = [];
  List<Map<String, dynamic>> _categories = [];

  final List<String> _types = [
    'social',
    'audio',
    'video',
    'messenger',
    'custom',
    'address',
  ];

  final Map<String, String> _typeLabels = {
    'social': 'شبکه‌های اجتماعی',
    'audio': 'صوتی',
    'video': 'ویدیویی',
    'messenger': 'پیام‌رسان',
    'custom': 'سفارشی',
    'address': 'مکان‌یاب',
  };

  final Map<String, IconData> _typeIcons = {
    'social': Typicons.users,
    'audio': Typicons.music,
    'video': Typicons.video,
    'messenger': Typicons.chat,
    'custom': Typicons.cog,
    'address': Typicons.location,
  };

  final Map<String, Color> _typeColors = {
    'social': const Color(0xFF7B1FA2),
    'audio': const Color(0xFFF57C00),
    'video': const Color(0xFFE53935),
    'messenger': const Color(0xFF00897B),
    'custom': const Color(0xFF3949AB),
    'address': const Color(0xFF00897B),
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final links = await getIt<LinkRepository>()
          .getProfileLinks(getIt<UserLocalStorage>().userId)
          .then((r) => r.fold((_) => <LinkModel>[], (l) => l));

      final allCategories = <Map<String, dynamic>>[];
      for (final type in _types) {
        final cats = await getIt<CategoryRepository>()
            .getCategoriesByType(type)
            .then((r) => r.fold((_) => <LinkCatalogModel>[], (c) => c));
        allCategories.addAll(cats.map((c) => c.toMap()));
      }

      if (!mounted) return;
      setState(() {
        _userLinks = links.map((l) => l.toMap()).toList();
        _categories = allCategories;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا در بارگذاری: $e');
    }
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

  void _showSnackbar(String title, String message, {bool isError = false}) {
    if (isError) {
      _showErrorSnackbar(message);
    } else {
      _showSuccessSnackbar(message);
    }
  }

  // 🛡 دسترسی‌ها بر اساس page_type
  bool get _canAccessLink => getIt<AccessLocalStorage>().canAccessLink;
  bool get _canAccessAddress => getIt<AccessLocalStorage>().canAccessAddress;
  bool get _canAccessDedicatedLink =>
      getIt<AccessLocalStorage>().canAccessDedicatedLink;

  /// 🛡 دسترسی لازم برای نوع لینک:
  /// - custom (لینک اختصاصی) → dedicatedlink
  /// - address (آدرس)        → address
  /// - سایر انواع            → link
  bool _canAccessType(String type) {
    switch (type) {
      case 'custom':
        return _canAccessDedicatedLink;
      case 'address':
        return _canAccessAddress;
      default:
        return _canAccessLink;
    }
  }

  /// 🛡 پیام مناسب برای نوع لینک
  String _accessMessage(String type) {
    switch (type) {
      case 'custom':
        return 'برای لینک اختصاصی به دسترسی dedicatedlink نیاز دارید';
      case 'address':
        return 'برای ثبت آدرس به دسترسی address نیاز دارید';
      default:
        return 'برای ثبت لینک جدید به دسترسی link نیاز دارید';
    }
  }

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

  // ============================================================
  // ➕ افزودن لینک جدید
  // ============================================================
  void _showAddLinkBottomSheet() {
    // � اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    // �🛡 برای ثبت هر نوع لینکی نیاز به دسترسی link است
    if (!_canAccessLink) {
      _showErrorSnackbar('برای ثبت لینک جدید به دسترسی link نیاز دارید');
      return;
    }

    final Map<String, List<Map<String, dynamic>>> groupedCategories = {};
    for (final category in _categories) {
      final type = category['type'] as String;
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
              height: 90,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.link, size: 48, color: Colors.white),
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
                        ..._types.map((type) {
                          final categories = groupedCategories[type] ?? [];
                          if (categories.isEmpty)
                            return const SizedBox.shrink();

                          // 🛡 نوع‌هایی که کاربر به آن‌ها دسترسی ندارد را نشان نده
                          if (!_canAccessType(type))
                            return const SizedBox.shrink();

                          return _buildTypeCategorySection(
                            type: type,
                            categories: categories,
                            modalSheetContext: modalSheetContext,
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

  Widget _buildTypeCategorySection({
    required String type,
    required List<Map<String, dynamic>> categories,
    required BuildContext modalSheetContext,
  }) {
    final typeColor = _typeColors[type] ?? Colors.blue;
    final typeIcon = _typeIcons[type] ?? Typicons.link;
    final typeLabel = _typeLabels[type] ?? type;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(typeIcon, size: 18, color: typeColor),
              ),
              const SizedBox(width: 10),
              Text(
                typeLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${categories.length}',
                  style: TextStyle(
                    fontSize: 11,
                    color: typeColor,
                    fontWeight: FontWeight.bold,
                  ),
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
                      link['icon_url'] == category['icon_url'] &&
                      link['type'] == category['type'],
                )
                .length;
            final isUsed = linkCount > 0;

            return GestureDetector(
              onTap: () {
                Navigator.of(modalSheetContext).pop();
                _showCreateLinkBottomSheet(category);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isUsed ? typeColor.withOpacity(0.08) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isUsed
                        ? typeColor.withOpacity(0.5)
                        : Colors.grey.shade200,
                    width: isUsed ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        category['icon_url'] ?? '',
                        height: 26,
                        width: 26,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 26,
                            width: 26,
                            decoration: BoxDecoration(
                              color: typeColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(typeIcon, size: 16, color: typeColor),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      category['name_fa'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: isUsed ? typeColor : const Color(0xFF1A237E),
                        fontWeight: isUsed ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    if (isUsed) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: typeColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$linkCount',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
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
  }

  // ============================================================
  // ➕ ایجاد لینک جدید
  // ============================================================
  void _showCreateLinkBottomSheet(Map<String, dynamic> category) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    final categoryType = category['type'] as String? ?? 'custom';

    // 🛡 بررسی دسترسی بر اساس نوع لینک
    if (!_canAccessType(categoryType)) {
      _showErrorSnackbar(_accessMessage(categoryType));
      return;
    }

    final existingCount = _userLinks
        .where(
          (link) =>
              link['icon_url'] == category['icon_url'] &&
              link['type'] == category['type'],
        )
        .length;

    final typeColor = _typeColors[category['type']] ?? Colors.blue;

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
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [typeColor, typeColor.withOpacity(0.7)],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      category['icon_url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          _typeIcons[category['type']] ?? Typicons.link,
                          size: 32,
                          color: typeColor,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ایجاد لینک جدید',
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
                    child: category['type'] == 'address'
                        ? CreateAddressForm(
                            category: category,
                            existingCount: existingCount,
                            onSave:
                                ({
                                  required String nameFa,
                                  required String linkUrl,
                                  required String iconUrl,
                                }) async {
                                  await _createLink(
                                    profileId: getIt<UserLocalStorage>().userId,
                                    iconUrl: iconUrl,
                                    nameFa: nameFa,
                                    linkUrl: linkUrl,
                                    type: 'address',
                                  );
                                },
                          )
                        : CreateLinkForm(
                            category: category,
                            existingCount: existingCount,
                            typeLabel:
                                _typeLabels[category['type']] ??
                                category['type'],
                            checkArvanConfig: _checkArvanConfig,
                            onSave:
                                ({
                                  required String nameFa,
                                  required String linkUrl,
                                  required String iconUrl,
                                }) async {
                                  await _createLink(
                                    profileId: getIt<UserLocalStorage>().userId,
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

  // ============================================================
  // ✏️ ویرایش لینک
  // ============================================================
  void _showEditLinkBottomSheet(Map<String, dynamic> link) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    final linkType = link['type'] as String? ?? 'custom';

    // 🛡 بررسی دسترسی بر اساس نوع لینک
    if (!_canAccessType(linkType)) {
      _showErrorSnackbar(_accessMessage(linkType));
      return;
    }

    final defaultCustomIcon = _categories.firstWhere(
      (cat) => cat['type'] == 'custom',
      orElse: () => {'icon_url': ''},
    );

    final typeColor = _typeColors[linkType] ?? Colors.blue;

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
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [typeColor, typeColor.withOpacity(0.7)],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      link['icon_url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          _typeIcons[linkType] ?? Typicons.link,
                          size: 32,
                          color: typeColor,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش لینک',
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
                    child: link['type'] == 'address'
                        ? EditAddressForm(
                            address: link,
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
                          )
                        : EditLinkForm(
                            link: link,
                            defaultCustomIconUrl:
                                defaultCustomIcon['icon_url'] ?? '',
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

  Future<bool> _checkArvanConfig() async {
    try {
      return getIt<ArvanLocalStorage>().hasConfig;
    } catch (e) {
      return false;
    }
  }

  Future<void> _createLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) async {
    // 🛡 بررسی دسترسی بر اساس نوع لینک
    if (!_canAccessType(type)) {
      _showErrorSnackbar(_accessMessage(type));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newLink = await getIt<LinkRepository>().createProfileLink(
        profileId: profileId,
        iconUrl: iconUrl,
        nameFa: nameFa,
        linkUrl: linkUrl,
        type: type,
      );

      newLink.fold(
        (_) {
          if (!mounted) return;
          setState(() => _isLoading = false);
          _showErrorSnackbar('خطا در افزودن لینک');
        },
        (link) {
          if (!mounted) return;
          setState(() {
            _userLinks.add(link.toMap());
            _isLoading = false;
          });
          _showSuccessSnackbar('لینک با موفقیت اضافه شد');
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _updateLinkWithImage({
    required String documentId,
    required String nameFa,
    required String linkUrl,
    required String iconUrl,
  }) async {
    final existing = _userLinks.firstWhere(
      (link) => link['id'] == documentId,
      orElse: () => <String, dynamic>{},
    );
    final type = existing['type']?.toString() ?? 'custom';
    if (!_canAccessType(type)) {
      _showErrorSnackbar(_accessMessage(type));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = (await getIt<LinkRepository>().updateProfileLink(
        documentId: documentId,
        nameFa: nameFa,
        linkUrl: linkUrl,
        iconUrl: iconUrl,
      )).isRight();

      if (success) {
        if (!mounted) return;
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
        _showSuccessSnackbar('لینک با موفقیت ویرایش شد');
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در ویرایش لینک');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _deleteLink(String documentId) async {
    final existing = _userLinks.firstWhere(
      (link) => link['id'] == documentId,
      orElse: () => <String, dynamic>{},
    );
    final type = existing['type']?.toString() ?? 'custom';
    if (!_canAccessType(type)) {
      _showErrorSnackbar(_accessMessage(type));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final success = (await getIt<LinkRepository>().deleteProfileLink(
        documentId,
      )).isRight();

      if (success) {
        if (!mounted) return;
        setState(() {
          _userLinks.removeWhere((link) => link['id'] == documentId);
          _isLoading = false;
        });
        _showSuccessSnackbar('لینک با موفقیت حذف شد');
      } else {
        if (!mounted) return;
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در حذف لینک');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  // ============================================================
  // 🎨 AppBar
  // ============================================================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Typicons.menu),
        onPressed: widget.onMenuPressed,
        tooltip: 'منو',
      ),
      title: const Text(
        'لینک‌ها',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3949AB), Color(0xFF1A237E)],
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Typicons.arrows_cw, size: 20),
            onPressed: _loadData,
            tooltip: 'به‌روزرسانی',
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ============================================================
  // 🎯 Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildLinksBody(),
      floatingActionButton: _canAccessLink
          ? FloatingActionButton.extended(
              onPressed: _showAddLinkBottomSheet,
              backgroundColor: Colors.transparent,
              elevation: 0,
              extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
              label: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF3949AB).withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Typicons.plus_outline, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'افزودن لینک',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildLinksBody() {
    final groupedLinks = _getGroupedUserLinks();
    final totalUsed = groupedLinks.values.fold<int>(
      0,
      (sum, list) => sum + list.length,
    );
    final usedTypes = groupedLinks.entries
        .where((e) => e.value.isNotEmpty)
        .toList();

    if (_userLinks.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadData,
        color: const Color(0xFF3949AB),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _buildLimitInfo(),
            const SizedBox(height: 40),
            _buildEmptyState(),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF3949AB),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _buildLimitInfo(),
          const SizedBox(height: 8),
          _buildStatsRow(totalUsed, usedTypes.length),
          const SizedBox(height: 16),
          ...usedTypes.map((entry) {
            return _buildLinkSection(entry.key, entry.value);
          }),
        ],
      ),
    );
  }

  // ============================================================
  // 📊 ردیف آمار
  // ============================================================
  Widget _buildStatsRow(int totalLinks, int activeTypes) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Typicons.link,
            label: 'کل لینک‌ها',
            value: '$totalLinks',
            color: const Color(0xFF3949AB),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Typicons.th_list,
            label: 'دسته‌بندی‌ها',
            value: '$activeTypes',
            color: const Color(0xFF00897B),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📌 کارت سطح دسترسی
  // ============================================================
  Widget _buildLimitInfo() {
    final accessItems = <Map<String, dynamic>>[
      {'label': 'لینک', 'granted': _canAccessLink, 'icon': Typicons.link},
      {
        'label': 'آدرس',
        'granted': _canAccessAddress,
        'icon': Typicons.location,
      },
      {
        'label': 'لینک اختصاصی',
        'granted': _canAccessDedicatedLink,
        'icon': Typicons.star,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100.withOpacity(0.5)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade300, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Typicons.lock, color: Colors.blue.shade700, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: accessItems.map((item) {
                final granted = item['granted'] as bool;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: granted
                        ? Colors.green.shade100
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: granted
                          ? Colors.green.shade300
                          : Colors.grey.shade400,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 13,
                        color: granted
                            ? Colors.green.shade700
                            : Colors.grey.shade600,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: granted
                              ? Colors.green.shade800
                              : Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        granted ? Typicons.check_outline : Typicons.cancel,
                        size: 12,
                        color: granted
                            ? Colors.green.shade700
                            : Colors.grey.shade600,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎯 خالی
  // ============================================================
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF3949AB).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Typicons.link,
              size: 60,
              color: Color(0xFF3949AB),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'هنوز لینکی اضافه نکرده‌ای',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'برای شروع، روی دکمه پایین کلیک کن',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📋 بخش لینک‌ها
  // ============================================================
  Widget _buildLinkSection(String type, List<Map<String, dynamic>> links) {
    final typeColor = _typeColors[type] ?? Colors.blue;
    final typeIcon = _typeIcons[type] ?? Typicons.link;
    final typeLabel = _typeLabels[type] ?? type;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // هدر بخش
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [typeColor, typeColor.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(typeIcon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      typeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${links.length} لینک',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${links.length}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: typeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // گرید لینک‌ها
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: links.length,
            itemBuilder: (context, index) {
              final link = links[index];
              return _buildLinkCard(link, type, typeColor);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLinkCard(
    Map<String, dynamic> link,
    String type,
    Color typeColor,
  ) {
    return GestureDetector(
      onTap: () => _showEditLinkBottomSheet(link),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: typeColor.withOpacity(0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: typeColor.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // محتوا
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // آیکون
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: typeColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        link['icon_url'] ?? '',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            _typeIcons[type] ?? Typicons.link,
                            size: 24,
                            color: typeColor,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // نام
                  Text(
                    link['name_fa'] ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // بازدید
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Typicons.eye, size: 11, color: Colors.grey.shade500),
                      const SizedBox(width: 3),
                      Text(
                        '${link['visit'] ?? 0}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // badge ویرایش
            Positioned(
              top: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: typeColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Typicons.pencil,
                  size: 8,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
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
