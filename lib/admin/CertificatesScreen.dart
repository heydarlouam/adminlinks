import 'dart:async';

import 'package:adminlinks/admin/global/expired_account_guard.dart';
import 'package:adminlinks/core/models/certificate_model.dart';
import 'package:adminlinks/data/datasources/local/arvan_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/certificate_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/admin/service/uplouad_arvan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class CertificatesScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const CertificatesScreen({super.key, this.onMenuPressed});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  bool _isLoading = false;
  bool _hasArvanConfig = false;
  List<Map<String, dynamic>> _certificates = [];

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
      final certs = await getIt<CertificateRepository>()
          .getCertificates(getIt<UserLocalStorage>().userId)
          .then((r) => r.fold((_) => <CertificateModel>[], (c) => c));
      if (!mounted) return;
      setState(() {
        _certificates = certs.map((c) => c.toMap()).toList();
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
  // ➕ افزودن مجوز
  // ============================================================
  void _showAddCertificateSheet() {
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
                  colors: [Color(0xFF00897B), Color(0xFF004D40)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(
                  Typicons.certificate,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن مجوز جدید',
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
                    child: _CertificateForm(
                      hasArvanConfig: _hasArvanConfig,
                      onSave: (imageUrl, nameFa, linkUrl, isActive) async {
                        await _createCertificate(
                          imageUrl: imageUrl,
                          nameFa: nameFa,
                          linkUrl: linkUrl,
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
  // ✏️ ویرایش مجوز
  // ============================================================
  void _showEditCertificateSheet(Map<String, dynamic> cert) {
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
                  colors: [Color(0xFF00897B), Color(0xFF004D40)],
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
                'ویرایش مجوز',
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
                    child: _CertificateForm(
                      certificate: cert,
                      hasArvanConfig: _hasArvanConfig,
                      onSave: (imageUrl, nameFa, linkUrl, isActive) async {
                        await _updateCertificate(
                          documentId: cert['id'],
                          imageUrl: imageUrl,
                          nameFa: nameFa,
                          linkUrl: linkUrl,
                          isActive: isActive,
                        );
                      },
                      onDelete: () async {
                        await _deleteCertificate(cert['id']);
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
  Future<void> _createCertificate({
    required String imageUrl,
    required String nameFa,
    String? linkUrl,
    required int isActive,
  }) async {
    setState(() => _isLoading = true);
    try {
      final newCert = await getIt<CertificateRepository>().createCertificate(
        profileId: getIt<UserLocalStorage>().userId,
        imageUrl: imageUrl,
        nameFa: nameFa,
        linkUrl: linkUrl ?? '',
        isActive: isActive,
      );
      if (!mounted) return;
      newCert.fold(
        (_) {
          setState(() => _isLoading = false);
          _showErrorSnackbar('خطا در افزودن مجوز');
        },
        (cert) {
          setState(() {
            _certificates.insert(0, cert.toMap());
            _isLoading = false;
          });
          _showSuccessSnackbar('مجوز با موفقیت اضافه شد');
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _updateCertificate({
    required String documentId,
    required String imageUrl,
    required String nameFa,
    String? linkUrl,
    required int isActive,
  }) async {
    setState(() => _isLoading = true);
    try {
      final success = (await getIt<CertificateRepository>().updateCertificate(
        documentId: documentId,
        imageUrl: imageUrl,
        nameFa: nameFa,
        linkUrl: linkUrl,
        isActive: isActive,
      )).isRight();
      if (!mounted) return;
      if (success) {
        setState(() {
          final index = _certificates.indexWhere((c) => c['id'] == documentId);
          if (index != -1) {
            _certificates[index]['image_url'] = imageUrl;
            _certificates[index]['name_fa'] = nameFa;
            _certificates[index]['link_url'] = linkUrl;
            _certificates[index]['is_active'] = isActive;
          }
          _isLoading = false;
        });
        _showSuccessSnackbar('مجوز با موفقیت ویرایش شد');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در ویرایش مجوز');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _deleteCertificate(String documentId) async {
    setState(() => _isLoading = true);
    try {
      final success = (await getIt<CertificateRepository>().deleteCertificate(
        documentId,
      )).isRight();
      if (!mounted) return;
      if (success) {
        setState(() {
          _certificates.removeWhere((c) => c['id'] == documentId);
          _isLoading = false;
        });
        _showSuccessSnackbar('مجوز با موفقیت حذف شد');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در حذف مجوز');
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
        'مجوزها',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00897B), Color(0xFF004D40)],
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
          : _certificates.isEmpty
          ? _buildEmptyState()
          : _buildCertificatesList(),
      floatingActionButton: _hasArvanConfig
          ? FloatingActionButton.extended(
              onPressed: _showAddCertificateSheet,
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
                    colors: [Color(0xFF00897B), Color(0xFF004D40)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00897B).withOpacity(0.4),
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
                      'افزودن مجوز',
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
                color: const Color(0xFF00897B).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Typicons.cloud,
                size: 60,
                color: Color(0xFF00897B),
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
              'برای ساخت مجوز، ابتدا باید تنظیمات Arvan Cloud خود را در بخش پروفایل وارد کنید.',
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
                    const Color(0xFF00897B).withOpacity(0.08),
                    const Color(0xFF00897B).withOpacity(0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF00897B).withOpacity(0.2),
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
                        color: Color(0xFF00897B),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'راهنما',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF004D40),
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
              color: Color(0xFF00897B),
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
      color: const Color(0xFF00897B),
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
                    color: const Color(0xFF00897B).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Typicons.certificate,
                    size: 60,
                    color: Color(0xFF00897B),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'هنوز مجوزی اضافه نکرده‌ای',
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
  // 📋 لیست مجوزها
  // ============================================================
  Widget _buildCertificatesList() {
    final activeCount = _certificates.where((c) => c['is_active'] == 1).length;

    return RefreshIndicator(
      onRefresh: _checkArvanAndLoad,
      color: const Color(0xFF00897B),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // آمار
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Typicons.certificate,
                  label: 'کل مجوزها',
                  value: '${_certificates.length}',
                  color: const Color(0xFF00897B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Typicons.check_outline,
                  label: 'فعال',
                  value: '$activeCount',
                  color: const Color(0xFF3949AB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // لیست
          ..._certificates.map((cert) => _buildCertificateCard(cert)),
        ],
      ),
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

  Widget _buildCertificateCard(Map<String, dynamic> cert) {
    final isActive = cert['is_active'] == 1;
    final hasLink = (cert['link_url'] ?? '').toString().isNotEmpty;
    final nameFa = cert['name_fa']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          // لوگو مجوز
          Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFF00897B).withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF00897B).withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    cert['image_url'] ?? '',
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Icon(
                      Typicons.certificate,
                      size: 36,
                      color: Color(0xFF00897B),
                    ),
                  ),
                ),
              ),
              // badge وضعیت
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.green.shade600
                        : Colors.red.shade600,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    isActive ? Typicons.check_outline : Typicons.cancel,
                    color: Colors.white,
                    size: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),

          // اطلاعات
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nameFa.isNotEmpty ? nameFa : '—',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // وضعیت
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive
                          ? Colors.green.shade200
                          : Colors.red.shade200,
                    ),
                  ),
                  child: Text(
                    isActive ? 'فعال ✅' : 'غیرفعال ❌',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                ),

                // لینک
                if (hasLink) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Typicons.link,
                        size: 11,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          cert['link_url']?.toString() ?? '',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF3949AB),
                            decoration: TextDecoration.underline,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // دکمه ویرایش
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showEditCertificateSheet(cert),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF00897B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Typicons.pencil,
                  color: Color(0xFF00897B),
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// 📝 فرم مجوز (با ImagePickerWithUpload)
// ============================================================
class _CertificateForm extends StatefulWidget {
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

  const _CertificateForm({
    this.certificate,
    required this.hasArvanConfig, // 🆕
    required this.onSave,
    this.onDelete,
  });

  @override
  State<_CertificateForm> createState() => _CertificateFormState();
}

class _CertificateFormState extends State<_CertificateForm> {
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
