import 'package:adminlinks/pages/banners/bloc/banners_bloc.dart';
import 'package:adminlinks/pages/banners/bloc/banners_event.dart';
import 'package:adminlinks/pages/banners/bloc/banners_state.dart';
import 'package:adminlinks/pages/banners/widgets/banner_form.dart';
import 'package:adminlinks/pages/global/multi_links.dart';
import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class BannersScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const BannersScreen({super.key, this.onMenuPressed});

  @override
  State<BannersScreen> createState() => _BannersScreenState();
}

class _BannersScreenState extends State<BannersScreen> {
  late final BannersBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<BannersBloc>();
    _bloc.add(const BannersLoadRequested());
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

  // ============================================================
  // ➕ افزودن بنر
  // ============================================================
  void _showAddBannerSheet() {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    if (!_bloc.state.hasArvanConfig) {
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
                    child: BannerForm(
                      hasArvanConfig: _bloc.state.hasArvanConfig,
                      onSave:
                          (imageUrl, linkUrl, sortOrderInput, isActive) async {
                            _bloc.add(
                              BannerCreated(
                                imageUrl: imageUrl,
                                linkUrl: linkUrl,
                                sortOrderInput: sortOrderInput,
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
                    child: BannerForm(
                      banner: banner,
                      hasArvanConfig: _bloc.state.hasArvanConfig,
                      onSave:
                          (imageUrl, linkUrl, sortOrderInput, isActive) async {
                            _bloc.add(
                              BannerUpdated(
                                documentId: banner['id'],
                                imageUrl: imageUrl,
                                linkUrl: linkUrl,
                                sortOrderInput: sortOrderInput,
                                isActive: isActive,
                              ),
                            );
                          },
                      onDelete: () async {
                        _bloc.add(BannerDeleted(documentId: banner['id']));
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
            onPressed: () => _bloc.add(const BannersLoadRequested()),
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
    return BlocConsumer<BannersBloc, BannersState>(
      listener: (context, state) {
        if (state.message == null) return;
        if (state.status == BannersStatus.failure) {
          _showErrorSnackbar(state.message!);
        } else if (state.status == BannersStatus.success) {
          _showSuccessSnackbar(state.message!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FB),
          appBar: _buildAppBar(),
          body: state.status == BannersStatus.loading
              ? const Center(child: CircularProgressIndicator())
              : !state.hasArvanConfig
              ? _buildNoArvanState()
              : state.banners.isEmpty
              ? _buildEmptyState()
              : _buildBannersList(),
          floatingActionButton: state.hasArvanConfig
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
                        Icon(
                          Typicons.plus_outline,
                          color: Colors.white,
                          size: 20,
                        ),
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
      },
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
      onRefresh: () async {
        _bloc.add(const BannersLoadRequested());
      },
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
    final sortedBanners = List<Map<String, dynamic>>.from(_bloc.state.banners)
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
            onRefresh: () async {
              _bloc.add(const BannersLoadRequested());
            },
            color: const Color(0xFFD81B60),
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: sortedBanners.length,
              onReorder: (oldIndex, newIndex) {
                _bloc.add(
                  BannersReordered(oldIndex: oldIndex, newIndex: newIndex),
                );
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
}
