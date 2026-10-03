import 'dart:async';

import 'package:adminlinks/admin/global/multi_link_view.dart';
import 'package:adminlinks/admin/global/multi_links.dart';

import 'package:adminlinks/admin/global/expired_account_guard.dart';
import 'package:adminlinks/data/datasources/local/arvan_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/admin/service/uplouad_arvan.dart';
import 'package:adminlinks/core/models/banner_model.dart';
import 'package:adminlinks/data/repositories/banner_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class BannersScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const BannersScreen({super.key, this.onMenuPressed});

  @override
  State<BannersScreen> createState() => _BannersScreenState();
}

class _BannersScreenState extends State<BannersScreen> {
  bool _isLoading = false;
  bool _hasArvanConfig = false;
  List<Map<String, dynamic>> _banners = [];

  Future<void> _shiftSortOrders({
    required int fromOrder,
    String? excludeBannerId,
  }) async {
    final toShift =
        _banners
            .where(
              (b) =>
                  (b['sort_order'] ?? 0) >= fromOrder &&
                  b['id'] != excludeBannerId,
            )
            .toList()
          ..sort(
            (a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0),
          );

    for (final banner in toShift) {
      final newOrder = ((banner['sort_order'] ?? 0) as int) + 1;
      banner['sort_order'] = newOrder;

      await getIt<BannerRepository>().updateBanner(
        documentId: banner['id'].toString(),
        imageUrl: banner['image_url']?.toString() ?? '',
        linkUrl: banner['link_url'].toString(),
        sortOrder: newOrder,
        isActive: (banner['is_active'] ?? 1) as int,
      );
    }
  }

  int _calculateSortOrder(String? inputSortOrder) {
    if (inputSortOrder == null || inputSortOrder.trim().isEmpty) {
      if (_banners.isEmpty) return 1;

      final maxOrder = _banners
          .map((b) => (b['sort_order'] ?? 0) as int)
          .fold<int>(0, (prev, curr) => curr > prev ? curr : prev);

      return maxOrder + 1;
    }

    final parsed = int.tryParse(inputSortOrder.trim());
    if (parsed == null || parsed < 1) return 1;

    return parsed;
  }

  @override
  void initState() {
    super.initState();
    _checkArvanAndLoad();
  }

  Future<void> _checkArvanAndLoad() async {
    setState(() => _isLoading = true);

    try {
      final hasArvan = await _checkArvanConfig();
      if (!mounted) return;

      setState(() {
        _hasArvanConfig = hasArvan;
      });

      if (hasArvan) {
        await _loadData();
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<bool> _checkArvanConfig() async {
    try {
      return getIt<ArvanLocalStorage>().hasConfig;
    } catch (e) {
      return false;
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final banners = await getIt<BannerRepository>()
          .getBanners(getIt<UserLocalStorage>().userId)
          .then((r) => r.fold((_) => <BannerModel>[], (b) => b));
      if (!mounted) return;
      setState(() {
        _banners = banners.map((b) => b.toMap()).toList();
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

  // ============================================================
  // ➕ افزودن بنر
  // ============================================================
  void _showAddBannerSheet() {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    if (!_hasArvanConfig) {
      _showErrorSnackbar('ابتدا تنظیمات Arvan را در پروفایل وارد کنید');
      return;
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
                  colors: [Color(0xFFD81B60), Color(0xFF880E4F)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.picture, size: 48, color: Colors.white),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن بنر جدید',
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
                    child: _BannerForm(
                      hasArvanConfig: _hasArvanConfig,
                      onSave:
                          (imageUrl, linkUrl, sortOrderInput, isActive) async {
                            await _createBanner(
                              imageUrl: imageUrl,
                              linkUrl: linkUrl,
                              sortOrderInput: sortOrderInput,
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

  // ============================================================
  // ✏️ ویرایش بنر
  // ============================================================
  void _showEditBannerSheet(Map<String, dynamic> banner) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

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
                  colors: [Color(0xFFD81B60), Color(0xFF880E4F)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.pencil, size: 48, color: Colors.white),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش بنر',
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
                    child: _BannerForm(
                      banner: banner,
                      hasArvanConfig: _hasArvanConfig,
                      onSave:
                          (imageUrl, linkUrl, sortOrderInput, isActive) async {
                            await _updateBanner(
                              documentId: banner['id'],
                              imageUrl: imageUrl,
                              linkUrl: linkUrl,
                              sortOrderInput: sortOrderInput,
                              isActive: isActive,
                            );
                          },
                      onDelete: () async {
                        await _deleteBanner(banner['id']);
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
  // 💾 CRUD
  // ============================================================
  Future<void> _createBanner({
    required String imageUrl,
    String? linkUrl,
    required String? sortOrderInput,
    required int isActive,
  }) async {
    setState(() => _isLoading = true);

    try {
      final sortOrder = _calculateSortOrder(sortOrderInput);

      final isDuplicate = _banners.any(
        (b) => (b['sort_order'] ?? 0) == sortOrder,
      );

      if (isDuplicate) {
        await _shiftSortOrders(fromOrder: sortOrder);
      }

      final newBanner = await getIt<BannerRepository>().createBanner(
        profileId: getIt<UserLocalStorage>().userId,
        imageUrl: imageUrl,
        linkUrl: linkUrl ?? '',
        sortOrder: sortOrder,
        isActive: isActive,
      );

      if (!mounted) return;

      newBanner.fold(
        (_) {
          setState(() => _isLoading = false);
          _showErrorSnackbar('خطا در افزودن بنر');
        },
        (_) async {
          await _loadData();

          if (!mounted) return;
          _showSuccessSnackbar(
            isDuplicate
                ? 'بنر اضافه شد و ترتیب‌ها به‌روزرسانی شد'
                : 'بنر با موفقیت اضافه شد',
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _updateBanner({
    required String documentId,
    required String imageUrl,
    String? linkUrl,
    required String? sortOrderInput,
    required int isActive,
  }) async {
    setState(() => _isLoading = true);

    try {
      final oldBanner = _banners.firstWhere(
        (b) => b['id'] == documentId,
        orElse: () => {},
      );
      final oldOrder = (oldBanner['sort_order'] ?? 0) as int;

      final sortOrder = _calculateSortOrder(sortOrderInput);

      final isDuplicate = _banners.any(
        (b) => b['id'] != documentId && (b['sort_order'] ?? 0) == sortOrder,
      );

      if (isDuplicate) {
        await _shiftSortOrders(
          fromOrder: sortOrder,
          excludeBannerId: documentId,
        );
      }

      final success = (await getIt<BannerRepository>().updateBanner(
        documentId: documentId,
        imageUrl: imageUrl,
        linkUrl: linkUrl,
        sortOrder: sortOrder,
        isActive: isActive,
      )).isRight();

      if (!mounted) return;

      if (success) {
        await _loadData();

        if (!mounted) return;
        _showSuccessSnackbar(
          isDuplicate
              ? 'بنر ویرایش شد و ترتیب‌ها به‌روزرسانی شد'
              : 'بنر با موفقیت ویرایش شد',
        );
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در ویرایش بنر');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _deleteBanner(String documentId) async {
    setState(() => _isLoading = true);
    try {
      final success = (await getIt<BannerRepository>().deleteBanner(
        documentId,
      )).isRight();
      if (!mounted) return;
      if (success) {
        setState(() {
          _banners.removeWhere((b) => b['id'] == documentId);
          _isLoading = false;
        });
        _showSuccessSnackbar('بنر با موفقیت حذف شد');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در حذف بنر');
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
        'بنرها',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD81B60), Color(0xFF880E4F)],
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
            onPressed: _checkArvanAndLoad,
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
          : !_hasArvanConfig
          ? _buildNoArvanState()
          : _banners.isEmpty
          ? _buildEmptyState()
          : _buildBannersList(),
      floatingActionButton: _hasArvanConfig
          ? FloatingActionButton.extended(
              onPressed: _showAddBannerSheet,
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
                    colors: [Color(0xFFD81B60), Color(0xFF880E4F)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD81B60).withOpacity(0.4),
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
                      'افزودن بنر',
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

  // ============================================================
  // 🚫 بدون Arvan
  // ============================================================
  Widget _buildNoArvanState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFFD81B60).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Typicons.cloud,
                size: 60,
                color: Color(0xFFD81B60),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'تنظیمات Arvan یافت نشد',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'برای ساخت بنر، ابتدا باید تنظیمات Arvan Cloud خود را در بخش پروفایل وارد کنید.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFD81B60).withOpacity(0.08),
                    const Color(0xFFD81B60).withOpacity(0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFD81B60).withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Typicons.info_outline,
                        color: Color(0xFFD81B60),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'راهنما',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF880E4F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildStepRow('۱', 'به منو بروید'),
                  _buildStepRow('۲', 'روی "Arvan" کلیک کنید'),
                  _buildStepRow('۳', 'Access Key و Secret Key را وارد کنید'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow(String num, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFD81B60),
              shape: BoxShape.circle,
            ),
            child: Text(
              num,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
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
    return RefreshIndicator(
      onRefresh: _checkArvanAndLoad,
      color: const Color(0xFFD81B60),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 60),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD81B60).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Typicons.picture,
                    size: 60,
                    color: Color(0xFFD81B60),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'هنوز بنری اضافه نکرده‌ای',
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
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📋 لیست بنرها
  // ============================================================
  Widget _buildBannersList() {
    final sortedBanners = List<Map<String, dynamic>>.from(_banners)
      ..sort((a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0));

    final activeCount = sortedBanners.where((b) => b['is_active'] == 1).length;

    return Column(
      children: [
        // آمار
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Typicons.picture,
                  label: 'کل بنرها',
                  value: '${sortedBanners.length}',
                  color: const Color(0xFFD81B60),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Typicons.check_outline,
                  label: 'فعال',
                  value: '$activeCount',
                  color: const Color(0xFF00897B),
                ),
              ),
            ],
          ),
        ),

        // راهنما
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF3949AB).withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF3949AB).withOpacity(0.15),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Typicons.info_outline,
                color: Color(0xFF3949AB),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'برای تغییر ترتیب، بنر را بکش و جابجا کن',
                  style: TextStyle(fontSize: 11, color: Colors.blue.shade800),
                ),
              ),
            ],
          ),
        ),

        // لیست
        Expanded(
          child: RefreshIndicator(
            onRefresh: _checkArvanAndLoad,
            color: const Color(0xFFD81B60),
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: sortedBanners.length,
              onReorder: (oldIndex, newIndex) {
                _handleReorder(oldIndex, newIndex, sortedBanners);
              },
              itemBuilder: (context, index) {
                final banner = sortedBanners[index];
                return _buildBannerCard(banner, index);
              },
            ),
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

  Widget _buildBannerCard(Map<String, dynamic> banner, int index) {
    final isActive = banner['is_active'] == 1;

    return Container(
      key: ValueKey(banner['id']),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? Colors.green.shade300 : Colors.red.shade200,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // تصویر بنر
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.network(
                  banner['image_url'] ?? '',
                  width: double.infinity,
                  height: 160,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    width: double.infinity,
                    height: 160,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFD81B60).withOpacity(0.1),
                          const Color(0xFFD81B60).withOpacity(0.05),
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Typicons.picture,
                            size: 40,
                            color: Color(0xFFD81B60),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'تصویر بارگذاری نشد',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFFD81B60),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // badge شماره ترتیب
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFD81B60), Color(0xFF880E4F)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD81B60).withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Typicons.sort_numeric,
                        size: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // badge وضعیت
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green.shade600
                        : Colors.red.shade600,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: (isActive ? Colors.green : Colors.red)
                            .withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive ? Typicons.check_outline : Typicons.cancel,
                        size: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isActive ? 'فعال' : 'غیرفعال',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // دستگیره drag
              Positioned(
                bottom: 10,
                right: 10,
                child: ReorderableDragStartListener(
                  index: index,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Typicons.th_list,
                      color: Color(0xFFD81B60),
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // اطلاعات
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Typicons.sort_numeric,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'ترتیب: ${banner['sort_order'] ?? index + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Typicons.link,
                            size: 12,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _getLinksPreview(banner['link_url']),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // دکمه ویرایش
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showEditBannerSheet(banner),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD81B60).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Typicons.pencil,
                        color: Color(0xFFD81B60),
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getLinksPreview(String? linkUrl) {
    if (linkUrl == null || linkUrl.isEmpty) return 'بدون لینک';

    try {
      final links = MultiLink.parseList(linkUrl);
      if (links.isEmpty) return 'بدون لینک';
      if (links.length == 1) {
        return links.first.name.isNotEmpty ? links.first.name : links.first.url;
      }
      return '${links.length} لینک';
    } catch (_) {
      return linkUrl;
    }
  }

  // ============================================================
  // 🔄 جابجایی
  // ============================================================
  Future<void> _handleReorder(
    int oldIndex,
    int newIndex,
    List<Map<String, dynamic>> sortedBanners,
  ) async {
    if (newIndex > oldIndex) newIndex -= 1;

    final movedItem = sortedBanners.removeAt(oldIndex);
    sortedBanners.insert(newIndex, movedItem);

    setState(() {
      for (int i = 0; i < sortedBanners.length; i++) {
        sortedBanners[i]['sort_order'] = i + 1;
      }
      _banners = List.from(sortedBanners);
    });

    try {
      for (int i = 0; i < sortedBanners.length; i++) {
        final banner = sortedBanners[i];
        await getIt<BannerRepository>().updateBanner(
          documentId: banner['id'].toString(),
          imageUrl: banner['image_url']?.toString() ?? '',
          linkUrl: banner['link_url'].toString(),
          sortOrder: i + 1,
          isActive: (banner['is_active'] ?? 1) as int,
        );
      }
      debugPrint('✅ ترتیب جدید ذخیره شد');
    } catch (e) {
      debugPrint('❌ Error saving order: $e');
      _showErrorSnackbar('خطا در ذخیره ترتیب');
      await _loadData();
    }
  }
}

class _BannerForm extends StatefulWidget {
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

  const _BannerForm({
    this.banner,
    required this.hasArvanConfig,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends State<_BannerForm> {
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
