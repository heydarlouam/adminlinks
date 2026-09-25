import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:html' as html;

import 'package:adminlinks/admin/global/expired_account_guard.dart';
import 'package:adminlinks/admin/service/offline.dart';
import 'package:adminlinks/admin/service/online.dart';
import 'package:adminlinks/admin/service/uplouad_arvan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:dio/dio.dart';

class SeoProfileScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const SeoProfileScreen({super.key, this.onMenuPressed});

  @override
  State<SeoProfileScreen> createState() => _SeoProfileScreenState();
}

class _SeoProfileScreenState extends State<SeoProfileScreen> {
  // ============================================================
  // 🎨 رنگ‌ها
  // ============================================================
  static const Color _primaryIndigo = Color(0xFF3F51B5);
  static const Color _darkIndigo = Color(0xFF1A237E);
  static const Color _lightIndigo = Color(0xFF5C6BC0);

  // ============================================================
  // 📋 داده‌ها
  // ============================================================
  String _documentId = '';
  String _profileId = '';

  String _displayName = '';
  String _brandName = '';
  String _jobTitle = '';
  String _description = '';
  String _location = '';
  String _profileUrl = '';
  String _seoTitle = '';
  String _seoDescription = '';

  List<String> _alternateNames = [];
  List<String> _searchTerms = [];
  List<String> _knowsAbout = [];

  String _launcherIcon = '';
  String _splashLogoLight = '';
  String _splashLogoDark = '';

  bool _pwaEnabled = true;

  String _googleVerificationUrl = '';
  String _robotsUrl = '';
  String _sitemapUrl = '';

  bool _isLoading = false;
  bool _isSaving = false;

  bool _isGoogleFileUploading = false;
  bool _isRobotsUploading = false;
  bool _isSitemapUploading = false;

  // ============================================================
  // 📋 کلیدهای فیلدها
  // ============================================================
  static const String _fieldGoogleVerificationUrl = 'google_verification_url';
  static const String _fieldRobotsUrl = 'robots_url';
  static const String _fieldSitemapUrl = 'sitemap_url';
  static const String _fieldDisplayName = 'displayName';
  static const String _fieldBrandName = 'brandName';
  static const String _fieldJobTitle = 'jobTitle';
  static const String _fieldDescription = 'description';
  static const String _fieldLocation = 'location';
  static const String _fieldProfileUrl = 'profileUrl';
  static const String _fieldSeoTitle = 'seoTitle';
  static const String _fieldSeoDescription = 'seoDescription';
  static const String _fieldCanonicalUrl = 'canonicalUrl';
  static const String _fieldAlternateNames = 'alternateNames';
  static const String _fieldSearchTerms = 'searchTerms';
  static const String _fieldKnowsAbout = 'knowsAbout';
  static const String _fieldLauncherIcon = 'launcherIcon';
  static const String _fieldSplashLogoLight = 'splashLogoLight';
  static const String _fieldSplashLogoDark = 'splashLogoDark';
  static const String _fieldPwaEnabled = 'pwaEnabled';

  // ============================================================
  // 📋 راهنما
  // ============================================================
  Map<String, String> _getFieldHelp() {
    return {
      _fieldDisplayName:
          '✅ نامی که در صفحه نمایش داده می‌شود.\n📌 این نام در بالای صفحه و در معرفی شما نمایش داده می‌شود.\n📝 مثال: "وحید کرمی" یا "شرکت طراحی نوین"\n⭐ این فیلد الزامی است.',
      _fieldBrandName:
          '✅ نام برند یا نام تجاری شما.\n📌 این نام به عنوان برند شما در صفحه نمایش داده می‌شود.\n📝 مثال: "vahid.ink" یا "ali.design"\n⭐ این فیلد الزامی است.',
      _fieldJobTitle:
          '✅ عنوان شغلی یا تخصص اصلی شما.\n📌 به موتورهای جستجو می‌گوید شما چه کاری انجام می‌دهید.\n📝 مثال: "تتو آرتیست" یا "گرافیست"\n💡 اختیاری ولی برای سئو مفید.',
      _fieldDescription:
          '✅ توضیحات کامل درباره شما، کسب‌وکار یا برندتان.\n📌 در صفحه و نتایج جستجو نمایش داده می‌شود.\n📝 شامل: سابقه کاری، تخصص‌ها، خدمات\n💡 اختیاری ولی برای معرفی کامل ضروری.',
      _fieldLocation:
          '✅ موقعیت مکانی شما (شهر، استان یا کشور).\n📌 به موتورهای جستجو کمک می‌کند شما را در جستجوهای محلی پیدا کنند.\n📝 مثال: "تهران" یا "اصفهان"\n💡 اختیاری ولی برای سئو محلی مفید.',
      _fieldProfileUrl:
          '✅ آدرس وب‌سایت یا پروفایل شما.\n📌 فقط نام دامنه را وارد کنید (بدون https:// و بدون /).\n📝 مثال: "vahidink.ir" یا "tmlinks.ir"\n⭐ الزامی.\n🔧 سیستم به صورت خودکار canonicalUrl را می‌سازد.',
      _fieldSeoTitle:
          '✅ عنوان صفحه برای موتورهای جستجو.\n📌 در نتایج جستجوی گوگل به عنوان لینک اصلی نمایش داده می‌شود.\n📝 مثال: "وحید کرمی | Vahid Tattoo | تتو آرتیست تهران"\n⚠️ حداکثر ۶۰ کاراکتر.',
      _fieldSeoDescription:
          '✅ توضیحات متا برای موتورهای جستجو.\n📌 در نتایج جستجو زیر عنوان نمایش داده می‌شود.\n📝 مثال: "وحید کرمی با برند vahid.ink، تتو آرتیست تهران..."\n⚠️ حداکثر ۱۵۰-۱۶۰ کاراکتر.',
      _fieldAlternateNames:
          '✅ نام‌های جایگزین و نام‌های مستعار شما.\n📝 مثال: "Vahid Karami", "vahidink", "وحید اینک"\n⚠️ حداکثر ۵ نام.\n💡 در Schema.org ثبت می‌شوند.',
      _fieldSearchTerms:
          '✅ عباراتی که می‌خواهید در گوگل با آنها پیدا شوید.\n📝 مثال: "وحید کرمی تتو", "Vahid Tattoo"\n⚠️ حداکثر ۵ عبارت.',
      _fieldKnowsAbout:
          '✅ تخصص‌ها و مهارت‌های اصلی شما.\n📝 مثال: "Full Color Tattoo", "Gray Wash Tattoo"\n⚠️ حداکثر ۵-۷ مورد.',
      _fieldLauncherIcon:
          '✅ آیکون برنامه.\n📌 در صفحه اصلی موبایل و دسکتاپ به عنوان آیکون برنامه دیده می‌شود.\n📐 پس‌زمینه سفید و لوگو در مرکز.\n📏 ابعاد پیشنهادی: ۵۱۲x۵۱۲ پیکسل\n⭐ الزامی.',
      _fieldSplashLogoLight:
          '✅ لوگوی اسپلش برای تم روشن.\n📌 هنگام لود برنامه در حالت روشن نمایش داده می‌شود.\n📐 بدون پس‌زمینه.\n⭐ الزامی.',
      _fieldSplashLogoDark:
          '✅ لوگوی اسپلش برای تم تاریک.\n📌 هنگام لود برنامه در حالت تاریک نمایش داده می‌شود.\n📐 بدون پس‌زمینه.\n💡 اگر خالی بماند، از لوگوی روشن استفاده می‌شود.',
      _fieldPwaEnabled:
          '✅ فعال یا غیرفعال کردن قابلیت PWA.\n📌 PWA به کاربران اجازه می‌دهد برنامه را روی موبایل نصب کنند.\n💡 پیش‌فرض: فعال.',
    };
  }

  // ============================================================
  // 🔧 Helperها
  // ============================================================
  String _listToJson<T>(List<T> list) {
    final stringList = list.map((e) => e.toString()).toList();
    return jsonEncode(stringList);
  }

  List<String> _parseJsonArray(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    return [];
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final profileId = SharedPrefManager.userId;
      _profileId = profileId;

      final doc = await AppwriteService.getSeoProfile(profileId);

      if (doc != null) {
        _documentId = doc['id']?.toString() ?? '';

        _displayName = doc[_fieldDisplayName]?.toString() ?? '';
        _brandName = doc[_fieldBrandName]?.toString() ?? '';
        _jobTitle = doc[_fieldJobTitle]?.toString() ?? '';
        _description = doc[_fieldDescription]?.toString() ?? '';
        _location = doc[_fieldLocation]?.toString() ?? '';
        _profileUrl = doc[_fieldProfileUrl]?.toString() ?? '';

        _seoTitle = doc[_fieldSeoTitle]?.toString() ?? '';
        _seoDescription = doc[_fieldSeoDescription]?.toString() ?? '';

        _alternateNames = _parseJsonArray(doc[_fieldAlternateNames]);
        _searchTerms = _parseJsonArray(doc[_fieldSearchTerms]);
        _knowsAbout = _parseJsonArray(doc[_fieldKnowsAbout]);

        _launcherIcon = doc[_fieldLauncherIcon]?.toString() ?? '';
        _splashLogoLight = doc[_fieldSplashLogoLight]?.toString() ?? '';
        _splashLogoDark = doc[_fieldSplashLogoDark]?.toString() ?? '';

        _pwaEnabled = doc[_fieldPwaEnabled] ?? true;

        _googleVerificationUrl =
            doc[_fieldGoogleVerificationUrl]?.toString() ?? '';
        _robotsUrl = doc[_fieldRobotsUrl]?.toString() ?? '';
        _sitemapUrl = doc[_fieldSitemapUrl]?.toString() ?? '';
      }
    } catch (e) {
      debugPrint('❌ Error loading SEO profile: $e');
      if (!mounted) return;
      _showErrorSnackbar('خطا در بارگذاری: $e');
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _saveField(String fieldKey, dynamic value) async {
    setState(() => _isSaving = true);

    try {
      dynamic finalValue = value;
      if (fieldKey == _fieldAlternateNames ||
          fieldKey == _fieldSearchTerms ||
          fieldKey == _fieldKnowsAbout) {
        if (value is List) {
          finalValue = _listToJson(value);
        }
      }

      final data = <String, dynamic>{fieldKey: finalValue};

      if (_documentId.isNotEmpty) {
        await AppwriteService.updateSeoProfile(
          data: data,
          documentId: _documentId,
        );
      } else {
        data['profiles_id'] = _profileId;
        final newDoc = await AppwriteService.createSeoProfile(
          profileId: _profileId,
          data: data,
        );
        if (newDoc != null) {
          _documentId = newDoc['id']?.toString() ?? '';
        }
      }

      if (!mounted) return;
      _showSuccessSnackbar('اطلاعات با موفقیت ذخیره شد');
    } catch (e) {
      debugPrint('❌ Error saving field $fieldKey: $e');
      if (!mounted) return;
      _showErrorSnackbar('خطا در ذخیره: $e');
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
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
        'سئو پروفایل',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryIndigo, _darkIndigo],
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
  // 🎨 Section Header
  // ============================================================
  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.12), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Field Card (مشترک)
  // ============================================================
  Widget _buildFieldCard({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
    required Color accentColor,
    VoidCallback? onTap,
    Widget? customPreview,
    Widget? trailing,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';
    final hasValue = value.isNotEmpty;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // هدر
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasValue ? value : 'خالی',
                      style: TextStyle(
                        fontSize: 12,
                        color: hasValue
                            ? Colors.grey.shade800
                            : Colors.grey.shade400,
                        fontWeight: hasValue
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              trailing ??
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          hasValue ? Typicons.pencil : Typicons.plus_outline,
                          color: accentColor,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
            ],
          ),
          // راهنما
          if (helpText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accentColor.withOpacity(0.12)),
              ),
              child: Text(
                helpText,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                  height: 1.6,
                ),
              ),
            ),
          ],
          // پیش‌نمایش
          if (customPreview != null) ...[
            const SizedBox(height: 10),
            customPreview,
          ],
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Image Field
  // ============================================================
  Widget _buildImageField({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
    bool isDarkLogo = false,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';
    final hasImage = value.isNotEmpty;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasImage
              ? Colors.green.shade200
              : _primaryIndigo.withOpacity(0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryIndigo.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: _primaryIndigo, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showImagePicker(fieldKey, value),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _primaryIndigo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      hasImage ? Typicons.pencil : Typicons.plus_outline,
                      color: _primaryIndigo,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // پیش‌نمایش تصویر
          if (hasImage)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDarkLogo ? Colors.grey.shade900 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    value,
                    height: 100,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 100,
                        child: Center(
                          child: Icon(Typicons.warning, color: Colors.orange),
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _primaryIndigo.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _primaryIndigo.withOpacity(0.15),
                  style: BorderStyle.solid,
                ),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Typicons.picture,
                      size: 40,
                      color: _primaryIndigo.withOpacity(0.4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'تصویری انتخاب نشده',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // راهنما
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _primaryIndigo.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _primaryIndigo.withOpacity(0.12)),
            ),
            child: Text(
              helpText,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade700,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Chips Field
  // ============================================================
  Widget _buildChipsField({
    required String fieldKey,
    required String label,
    required List<String> items,
    required IconData icon,
    required Color accentColor,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${items.length}',
                  style: TextStyle(
                    fontSize: 10,
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showAddChipDialog(fieldKey, label, items),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Typicons.plus_outline,
                      color: accentColor,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // chips
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentColor.withOpacity(0.15)),
              ),
              child: Center(
                child: Text(
                  'هنوز آیتمی اضافه نشده',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: items.map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accentColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item,
                        style: TextStyle(
                          fontSize: 11,
                          color: accentColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () {
                          setState(() => items.remove(item));
                          _saveField(fieldKey, items);
                        },
                        child: Icon(Icons.close, size: 13, color: accentColor),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          // راهنما
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accentColor.withOpacity(0.12)),
            ),
            child: Text(
              helpText,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade700,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Switch Field
  // ============================================================
  Widget _buildSwitchField({
    required String fieldKey,
    required String label,
    required bool value,
    required IconData icon,
    required Color accentColor,
  }) {
    final helpText = _getFieldHelp()[fieldKey] ?? '';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: value ? accentColor.withOpacity(0.4) : Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value ? '✅ فعال' : '❌ غیرفعال',
                      style: TextStyle(
                        fontSize: 11,
                        color: value
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: value,
                onChanged: (newValue) {
                  _saveField(fieldKey, newValue);
                },
                activeColor: accentColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accentColor.withOpacity(0.12)),
            ),
            child: Text(
              helpText,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade700,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 SEO Files Section
  // ============================================================
  Widget _buildSeoFilesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(
          icon: Typicons.globe,
          title: '🌐 مدیریت فایل‌های سئو',
          color: const Color(0xFF00897B),
        ),
        _buildGoogleVerificationCard(),
        _buildRobotsCard(),
        _buildSitemapCard(),
      ],
    );
  }

  // ============================================================
  // 🎨 Google Verification Card
  // ============================================================
  Widget _buildGoogleVerificationCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE53935).withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Typicons.archive,
                  color: Color(0xFFE53935),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'تأیید گوگل',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              if (_isGoogleFileUploading)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // وضعیت
          if (_googleVerificationUrl.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'فایل تأیید آپلود شده',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _googleVerificationUrl,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: Colors.red.shade600,
                      size: 20,
                    ),
                    onPressed: _isGoogleFileUploading
                        ? null
                        : _deleteGoogleVerificationFile,
                    tooltip: 'حذف فایل',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935).withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFE53935).withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Typicons.info_outline,
                    size: 16,
                    color: Colors.red.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'هنوز فایلی آپلود نشده',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),

          // دکمه آپلود
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isGoogleFileUploading
                  ? null
                  : _uploadGoogleVerificationFile,
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(
                _googleVerificationUrl.isNotEmpty
                    ? 'جایگزینی فایل'
                    : 'آپلود فایل تأیید',
                style: const TextStyle(fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
              ),
            ),
          ),

          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Typicons.info, size: 14, color: Colors.red.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'نام فایل باید با google شروع شده و به .html ختم شود',
                    style: TextStyle(fontSize: 10, color: Colors.red.shade700),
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
  // 🎨 Robots Card
  // ============================================================
  Widget _buildRobotsCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF0288D1).withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0288D1).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Typicons.rss_outline,
                  color: Color(0xFF0288D1),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'robots.txt',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              if (_robotsUrl.isNotEmpty)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                  onPressed: _isRobotsUploading ? null : _deleteRobotsFile,
                  tooltip: 'حذف فایل',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // محتوای فایل
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0288D1).withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF0288D1).withOpacity(0.15),
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                _getRobotsContent(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: Color(0xFF01579B),
                  height: 1.6,
                ),
              ),
            ),
          ),

          if (_robotsUrl.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 12,
                  color: Colors.green.shade700,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'آپلود شده: $_robotsUrl',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green.shade700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // دکمه‌ها
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: _isRobotsUploading || _profileUrl.isEmpty
                        ? null
                        : _uploadRobotsFile,
                    icon: _isRobotsUploading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload, size: 16),
                    label: Text(
                      _robotsUrl.isNotEmpty ? 'به‌روزرسانی' : 'آپلود',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0288D1),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
              ),
              if (_robotsUrl.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () => _openUrl(_robotsUrl),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text(
                        'مشاهده',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0288D1),
                        side: const BorderSide(
                          color: Color(0xFF0288D1),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          if (_profileUrl.isEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Typicons.warning,
                    color: Colors.orange.shade700,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ابتدا آدرس پروفایل را وارد کنید',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Sitemap Card
  // ============================================================
  Widget _buildSitemapCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00897B).withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00897B).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Typicons.map,
                  color: Color(0xFF00897B),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'sitemap.xml',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              if (_sitemapUrl.isNotEmpty)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: Colors.red.shade600,
                    size: 20,
                  ),
                  onPressed: _isSitemapUploading ? null : _deleteSitemapFile,
                  tooltip: 'حذف فایل',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // محتوای فایل
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF00897B).withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00897B).withOpacity(0.15),
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                _getSitemapContent(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: Color(0xFF004D40),
                  height: 1.6,
                ),
              ),
            ),
          ),

          if (_sitemapUrl.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 12,
                  color: Colors.green.shade700,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'آپلود شده: $_sitemapUrl',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.green.shade700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // دکمه‌ها
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: _isSitemapUploading || _profileUrl.isEmpty
                        ? null
                        : _uploadSitemapFile,
                    icon: _isSitemapUploading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.cloud_upload, size: 16),
                    label: Text(
                      _sitemapUrl.isNotEmpty ? 'به‌روزرسانی' : 'آپلود',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00897B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
              ),
              if (_sitemapUrl.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () => _openUrl(_sitemapUrl),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text(
                        'مشاهده',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF00897B),
                        side: const BorderSide(
                          color: Color(0xFF00897B),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          if (_profileUrl.isEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Typicons.warning,
                    color: Colors.orange.shade700,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ابتدا آدرس پروفایل را وارد کنید',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 ProfileUrl Card (با پیش‌نمایش canonicalUrl)
  // ============================================================
  Widget _buildProfileUrlCard() {
    final helpText = _getFieldHelp()[_fieldProfileUrl] ?? '';
    final hasValue = _profileUrl.isNotEmpty;

    String builtProfileUrl = '';
    String builtCanonicalUrl = '';

    if (hasValue) {
      builtProfileUrl = _buildProfileUrl(_profileUrl);
      builtCanonicalUrl = _buildCanonicalUrl(_profileUrl);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _primaryIndigo.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _primaryIndigo.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Typicons.link,
                  color: _primaryIndigo,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'آدرس پروفایل',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasValue ? _profileUrl : 'خالی',
                      style: TextStyle(
                        fontSize: 12,
                        color: hasValue
                            ? Colors.grey.shade800
                            : Colors.grey.shade400,
                        fontWeight: hasValue
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showUrlEditModal(
                    fieldKey: _fieldProfileUrl,
                    label: 'آدرس پروفایل',
                    currentValue: _profileUrl,
                    icon: Typicons.link,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _primaryIndigo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      hasValue ? Typicons.pencil : Typicons.plus_outline,
                      color: _primaryIndigo,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // پیش‌نمایش
          if (hasValue) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'آدرس‌های ساخته شده',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildUrlRow('profileUrl', builtProfileUrl),
                  const SizedBox(height: 4),
                  _buildUrlRow('canonicalUrl', builtCanonicalUrl),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _primaryIndigo.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _primaryIndigo.withOpacity(0.12)),
            ),
            child: Text(
              helpText,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade700,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUrlRow(String label, String url) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              url,
              style: TextStyle(
                fontSize: 11,
                color: _primaryIndigo,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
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
          : RefreshIndicator(
              onRefresh: _loadData,
              color: _primaryIndigo,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // توضیحات
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _primaryIndigo.withOpacity(0.1),
                            _primaryIndigo.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _primaryIndigo.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: _primaryIndigo,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Typicons.info_outline,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'این اطلاعات برای سئو و شخصی‌سازی صفحه شما استفاده می‌شود.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.indigo.shade800,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 📸 تصاویر
                    _buildSectionHeader(
                      icon: Typicons.camera,
                      title: '📸 تصاویر',
                      color: const Color(0xFF7B1FA2),
                    ),
                    _buildImageField(
                      fieldKey: _fieldLauncherIcon,
                      label: 'آیکون لانچر',
                      value: _launcherIcon,
                      icon: Typicons.export_icon,
                    ),
                    _buildImageField(
                      fieldKey: _fieldSplashLogoLight,
                      label: 'لوگوی اسپلش (تم روشن)',
                      value: _splashLogoLight,
                      icon: Typicons.sun,
                    ),
                    _buildImageField(
                      fieldKey: _fieldSplashLogoDark,
                      label: 'لوگوی اسپلش (تم تاریک)',
                      value: _splashLogoDark,
                      icon: Typicons.feather,
                      isDarkLogo: true,
                    ),

                    // 📋 اطلاعات اصلی
                    _buildSectionHeader(
                      icon: Typicons.user,
                      title: '📋 اطلاعات اصلی',
                      color: _primaryIndigo,
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldDisplayName,
                      label: 'نام نمایشی',
                      value: _displayName,
                      icon: Typicons.user,
                      accentColor: _primaryIndigo,
                      onTap: () => _showEditModal(
                        fieldKey: _fieldDisplayName,
                        label: 'نام نمایشی',
                        currentValue: _displayName,
                        icon: Typicons.user,
                      ),
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldBrandName,
                      label: 'نام برند',
                      value: _brandName,
                      icon: Typicons.briefcase,
                      accentColor: _primaryIndigo,
                      onTap: () => _showEditModal(
                        fieldKey: _fieldBrandName,
                        label: 'نام برند',
                        currentValue: _brandName,
                        icon: Typicons.briefcase,
                      ),
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldJobTitle,
                      label: 'عنوان شغلی',
                      value: _jobTitle,
                      icon: Typicons.briefcase,
                      accentColor: _primaryIndigo,
                      onTap: () => _showEditModal(
                        fieldKey: _fieldJobTitle,
                        label: 'عنوان شغلی',
                        currentValue: _jobTitle,
                        icon: Typicons.briefcase,
                      ),
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldDescription,
                      label: 'توضیحات',
                      value: _description,
                      icon: Typicons.pencil,
                      accentColor: _primaryIndigo,
                      onTap: () => _showEditModal(
                        fieldKey: _fieldDescription,
                        label: 'توضیحات',
                        currentValue: _description,
                        icon: Typicons.pencil,
                        maxLines: 3,
                        maxLength: 5000,
                      ),
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldLocation,
                      label: 'موقعیت مکانی',
                      value: _location,
                      icon: Typicons.location,
                      accentColor: _primaryIndigo,
                      onTap: () => _showEditModal(
                        fieldKey: _fieldLocation,
                        label: 'موقعیت مکانی',
                        currentValue: _location,
                        icon: Typicons.location,
                      ),
                    ),
                    _buildProfileUrlCard(),

                    // 🔍 سئو
                    _buildSectionHeader(
                      icon: Typicons.search,
                      title: '🔍 اطلاعات سئو',
                      color: const Color(0xFF00897B),
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldSeoTitle,
                      label: 'عنوان سئو',
                      value: _seoTitle,
                      icon: Typicons.ticket,
                      accentColor: const Color(0xFF00897B),
                      onTap: () => _showEditModal(
                        fieldKey: _fieldSeoTitle,
                        label: 'عنوان سئو',
                        currentValue: _seoTitle,
                        icon: Typicons.ticket,
                        maxLength: 200,
                      ),
                    ),
                    _buildFieldCard(
                      fieldKey: _fieldSeoDescription,
                      label: 'توضیحات سئو',
                      value: _seoDescription,
                      icon: Typicons.doc_text,
                      accentColor: const Color(0xFF00897B),
                      onTap: () => _showEditModal(
                        fieldKey: _fieldSeoDescription,
                        label: 'توضیحات سئو',
                        currentValue: _seoDescription,
                        icon: Typicons.doc_text,
                        maxLines: 2,
                        maxLength: 500,
                      ),
                    ),

                    // 📌 تکمیلی
                    _buildSectionHeader(
                      icon: Typicons.flag,
                      title: '📌 اطلاعات تکمیلی',
                      color: const Color(0xFFF57C00),
                    ),
                    _buildChipsField(
                      fieldKey: _fieldAlternateNames,
                      label: 'نام‌های جایگزین',
                      items: _alternateNames,
                      icon: Typicons.user_add,
                      accentColor: const Color(0xFFF57C00),
                    ),
                    _buildChipsField(
                      fieldKey: _fieldSearchTerms,
                      label: 'عبارات جستجو',
                      items: _searchTerms,
                      icon: Typicons.search,
                      accentColor: const Color(0xFFF57C00),
                    ),
                    _buildChipsField(
                      fieldKey: _fieldKnowsAbout,
                      label: 'تخصص‌ها',
                      items: _knowsAbout,
                      icon: Typicons.flag,
                      accentColor: const Color(0xFFF57C00),
                    ),

                    // ⚙️ تنظیمات
                    _buildSectionHeader(
                      icon: Typicons.cog,
                      title: '⚙️ تنظیمات',
                      color: const Color(0xFF7B1FA2),
                    ),
                    _buildSwitchField(
                      fieldKey: _fieldPwaEnabled,
                      label: 'فعال بودن PWA',
                      value: _pwaEnabled,
                      icon: Typicons.mobile,
                      accentColor: const Color(0xFF7B1FA2),
                    ),

                    // 🌐 فایل‌های سئو
                    _buildSeoFilesSection(),

                    // شناسه سند
                    if (_documentId.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Typicons.check_outline,
                              color: Colors.green.shade700,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'شناسه سند: $_documentId',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                  fontFamily: 'monospace',
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  // ============================================================
  // 🔧 متدهای موجود (بدون تغییر)
  // ============================================================

  void _showAddChipDialog(String fieldKey, String label, List<String> items) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text('افزودن به $label'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'مقدار را وارد کنید...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                setState(() {
                  items.add(value.trim());
                });
                _saveField(fieldKey, items);
                Navigator.pop(context);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('لغو'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  setState(() {
                    items.add(value);
                  });
                  _saveField(fieldKey, items);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryIndigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('افزودن'),
            ),
          ],
        );
      },
    );
  }

  void _showImagePicker(String fieldKey, String currentValue) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _getFieldLabel(fieldKey),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ImagePickerWithUpload(
                  initialImageUrl: currentValue.isNotEmpty
                      ? currentValue
                      : null,
                  onImageUploaded: (url) async {
                    Navigator.pop(context);
                    await _saveField(fieldKey, url);
                    await _loadData();
                  },
                  onImageDeleted: () async {
                    Navigator.pop(context);
                    await _saveField(fieldKey, '');
                    await _loadData();
                  },
                  width: 200,
                  height: 200,
                  fit: BoxFit.contain,
                  placeHolderIcon: Typicons.picture,
                  uploadFolder: 'seo_profiles',
                ),
                const SizedBox(height: 16),
                Text(
                  'برای انتخاب یا آپلود تصویر کلیک کنید',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (currentValue.isNotEmpty)
                  TextButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _saveField(fieldKey, '');
                      await _loadData();
                    },
                    icon: const Icon(
                      Typicons.trash,
                      color: Colors.red,
                      size: 16,
                    ),
                    label: const Text(
                      'حذف تصویر',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showUrlEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
  }) {
    final TextEditingController controller = TextEditingController(
      text: currentValue,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final input = controller.text.trim();
            final previewProfileUrl = input.isNotEmpty
                ? _buildProfileUrl(input)
                : '';
            final previewCanonicalUrl = input.isNotEmpty
                ? _buildCanonicalUrl(input)
                : '';

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'ویرایش $label',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'فقط نام دامنه را وارد کنید (مثل: tmlinks.ir)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: TextField(
                          controller: controller,
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText: 'آدرس دامنه',
                            prefixIcon: const Icon(
                              Typicons.link,
                              color: _primaryIndigo,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            hintText: 'مثال: tmlinks.ir',
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (controller.text.trim().isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '🔮 پیش‌نمایش آدرس‌ها:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.green.shade800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildUrlRow('profileUrl', previewProfileUrl),
                              const SizedBox(height: 4),
                              _buildUrlRow('canonicalUrl', previewCanonicalUrl),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final value = controller.text.trim();
                                if (value.isEmpty) {
                                  _showErrorSnackbar('لطفاً آدرس را وارد کنید');
                                  return;
                                }

                                Navigator.pop(context);

                                await _saveField(_fieldProfileUrl, value);
                                final canonical = _buildCanonicalUrl(value);
                                await _saveField(_fieldCanonicalUrl, canonical);
                                await _loadData();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryIndigo,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                '💾 ذخیره',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                'لغو',
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hintText,
  }) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _EditFieldBottomSheetSeo(
          fieldKey: fieldKey,
          label: label,
          currentValue: currentValue,
          icon: icon,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          hintText: hintText,
          isSwitch: false,
          switchValue: false,
          onSave: _saveField,
        );
      },
    );
  }

  String _getFieldLabel(String key) {
    final labels = {
      _fieldDisplayName: 'نام نمایشی',
      _fieldBrandName: 'نام برند',
      _fieldJobTitle: 'عنوان شغلی',
      _fieldDescription: 'توضیحات',
      _fieldLocation: 'موقعیت مکانی',
      _fieldProfileUrl: 'آدرس پروفایل',
      _fieldSeoTitle: 'عنوان سئو',
      _fieldSeoDescription: 'توضیحات سئو',
      _fieldAlternateNames: 'نام‌های جایگزین',
      _fieldSearchTerms: 'عبارات جستجو',
      _fieldKnowsAbout: 'تخصص‌ها',
      _fieldLauncherIcon: 'آیکون لانچر',
      _fieldSplashLogoLight: 'لوگوی اسپلش (تم روشن)',
      _fieldSplashLogoDark: 'لوگوی اسپلش (تم تاریک)',
      _fieldPwaEnabled: 'فعال بودن PWA',
    };
    return labels[key] ?? key;
  }

  // ============================================================
  // 🔧 فایل‌های سئو
  // ============================================================

  String _getRobotsContent() {
    final domain = _profileUrl.isNotEmpty ? _buildProfileUrl(_profileUrl) : '';
    return '''User-agent: *
Allow: /

Sitemap: $domain/sitemap.xml''';
  }

  String _getSitemapContent() {
    final domain = _profileUrl.isNotEmpty ? _buildProfileUrl(_profileUrl) : '';
    return '''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
    <url>
        <loc>$domain/</loc>
    </url>
</urlset>''';
  }

  Future<void> _uploadGoogleVerificationFile() async {
    try {
      final input = html.FileUploadInputElement()..accept = '.html';
      input.click();

      await input.onChange.first;
      final files = input.files;

      if (files == null || files.isEmpty) return;

      final file = files.first;
      final fileName = file.name;

      if (!fileName.startsWith('google') || !fileName.endsWith('.html')) {
        _showErrorSnackbar(
          'نام فایل باید به صورت googledadb485b800783c0.html باشد',
        );
        return;
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      final bytes = Uint8List.fromList(reader.result as List<int>);

      if (!mounted) return;
      setState(() => _isGoogleFileUploading = true);

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'text/html',
        config: config,
        folder: 'seo',
      );

      if (!mounted) return;

      if (result != null) {
        final newUrl = result['publicUrl'] ?? '';

        if (_googleVerificationUrl.isNotEmpty &&
            _googleVerificationUrl != newUrl) {
          await _deleteFileFromArvan(_googleVerificationUrl);
        }

        setState(() {
          _googleVerificationUrl = newUrl;
          _isGoogleFileUploading = false;
        });

        await _saveField(_fieldGoogleVerificationUrl, _googleVerificationUrl);

        _showSuccessSnackbar('فایل تأیید گوگل آپلود شد');
      } else {
        setState(() => _isGoogleFileUploading = false);
        _showErrorSnackbar('خطا در آپلود فایل');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isGoogleFileUploading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _uploadRobotsFile() async {
    if (_profileUrl.isEmpty) {
      _showErrorSnackbar('لطفاً ابتدا آدرس پروفایل را وارد کنید');
      return;
    }

    if (!mounted) return;
    setState(() => _isRobotsUploading = true);

    try {
      final content = _getRobotsContent();
      final bytes = utf8.encode(content);

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: Uint8List.fromList(bytes),
        fileName: 'robots.txt',
        mimeType: 'text/plain',
        config: config,
        folder: 'seo',
      );

      if (!mounted) return;

      if (result != null) {
        final newUrl = result['publicUrl'] ?? '';

        if (_robotsUrl.isNotEmpty && _robotsUrl != newUrl) {
          await _deleteFileFromArvan(_robotsUrl);
        }

        setState(() {
          _robotsUrl = newUrl;
          _isRobotsUploading = false;
        });

        await _saveField(_fieldRobotsUrl, _robotsUrl);
        _showSuccessSnackbar('robots.txt آپلود شد');
      } else {
        setState(() => _isRobotsUploading = false);
        _showErrorSnackbar('خطا در آپلود robots.txt');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRobotsUploading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _uploadSitemapFile() async {
    if (_profileUrl.isEmpty) {
      _showErrorSnackbar('لطفاً ابتدا آدرس پروفایل را وارد کنید');
      return;
    }

    if (!mounted) return;
    setState(() => _isSitemapUploading = true);

    try {
      final content = _getSitemapContent();
      final bytes = utf8.encode(content);

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: Uint8List.fromList(bytes),
        fileName: 'sitemap.xml',
        mimeType: 'application/xml',
        config: config,
        folder: 'seo',
      );

      if (!mounted) return;

      if (result != null) {
        final newUrl = result['publicUrl'] ?? '';

        if (_sitemapUrl.isNotEmpty && _sitemapUrl != newUrl) {
          await _deleteFileFromArvan(_sitemapUrl);
        }

        setState(() {
          _sitemapUrl = newUrl;
          _isSitemapUploading = false;
        });

        await _saveField(_fieldSitemapUrl, _sitemapUrl);
        _showSuccessSnackbar('sitemap.xml آپلود شد');
      } else {
        setState(() => _isSitemapUploading = false);
        _showErrorSnackbar('خطا در آپلود sitemap.xml');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSitemapUploading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  Future<void> _deleteGoogleVerificationFile() async {
    final confirm = await _showDeleteConfirmDialog('فایل تأیید گوگل');
    if (confirm != true) return;

    setState(() => _isGoogleFileUploading = true);

    try {
      await _deleteFileFromArvan(_googleVerificationUrl);

      if (!mounted) return;
      setState(() {
        _googleVerificationUrl = '';
        _isGoogleFileUploading = false;
      });

      await _saveField(_fieldGoogleVerificationUrl, '');
      _showSuccessSnackbar('فایل تأیید گوگل حذف شد');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isGoogleFileUploading = false);
      _showErrorSnackbar('خطا در حذف: $e');
    }
  }

  Future<void> _deleteRobotsFile() async {
    final confirm = await _showDeleteConfirmDialog('robots.txt');
    if (confirm != true) return;

    setState(() => _isRobotsUploading = true);

    try {
      await _deleteFileFromArvan(_robotsUrl);

      if (!mounted) return;
      setState(() {
        _robotsUrl = '';
        _isRobotsUploading = false;
      });

      await _saveField(_fieldRobotsUrl, '');
      _showSuccessSnackbar('robots.txt حذف شد');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRobotsUploading = false);
      _showErrorSnackbar('خطا در حذف: $e');
    }
  }

  Future<void> _deleteSitemapFile() async {
    final confirm = await _showDeleteConfirmDialog('sitemap.xml');
    if (confirm != true) return;

    setState(() => _isSitemapUploading = true);

    try {
      await _deleteFileFromArvan(_sitemapUrl);

      if (!mounted) return;
      setState(() {
        _sitemapUrl = '';
        _isSitemapUploading = false;
      });

      await _saveField(_fieldSitemapUrl, '');
      _showSuccessSnackbar('sitemap.xml حذف شد');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSitemapUploading = false);
      _showErrorSnackbar('خطا در حذف: $e');
    }
  }

  Future<Map<String, String>> _getArvanConfig() async {
    return {
      'accessKey': SharedPrefManager.arvanAccessKey,
      'secretKey': SharedPrefManager.arvanSecretKey,
      'bucket': SharedPrefManager.arvanBucket,
      'region': SharedPrefManager.arvanRegion,
      'endpoint': SharedPrefManager.arvanEndpoint,
      'serverUrl': 'https://arvan-upload.tmapp.ir',
      'publicBaseUrl': SharedPrefManager.arvanPublicBaseUrl,
      'profileId': SharedPrefManager.arvanProfileId,
    };
  }

  Future<Map<String, dynamic>?> _uploadToArvan({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required Map<String, String> config,
    String folder = 'seo',
  }) async {
    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final finalFileName = '$folder/$timestamp-$safeFileName';

      final response = await dio.post(
        '${config['serverUrl']}/api/get-upload-url',
        data: {
          'fileName': finalFileName,
          'mimeType': mimeType,
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'publicBaseUrl': config['publicBaseUrl'],
        },
      );

      if (response.statusCode != 200 || response.data['ok'] != true) {
        return null;
      }

      final uploadUrl = response.data['data']['uploadUrl'];
      final publicUrl = response.data['data']['publicUrl'];

      final uploadDio = Dio(
        BaseOptions(
          headers: {'Content-Type': mimeType, 'x-amz-acl': 'public-read'},
          responseType: ResponseType.plain,
          connectTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
          validateStatus: (status) => status! < 500,
        ),
      );

      final uploadResponse = await uploadDio.put(uploadUrl, data: bytes);

      if (uploadResponse.statusCode == 200) {
        return {'publicUrl': publicUrl, 'key': response.data['data']['key']};
      }

      return null;
    } catch (e) {
      debugPrint('❌ Upload error: $e');
      return null;
    }
  }

  Future<void> _deleteFileFromArvan(String fileUrl) async {
    if (fileUrl.isEmpty) return;

    try {
      final uri = Uri.parse(fileUrl);
      final path = uri.path;
      final key = path.startsWith('/') ? path.substring(1) : path;

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final config = await _getArvanConfig();
      await dio.delete(
        '${config['serverUrl']}/api/delete-file',
        data: {
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'objectKey': key,
        },
      );
    } catch (e) {
      debugPrint('❌ Error deleting file: $e');
      rethrow;
    }
  }

  Future<bool?> _showDeleteConfirmDialog(String fileName) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(child: Text('حذف $fileName')),
          ],
        ),
        content: Text('آیا از حذف $fileName اطمینان دارید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _openUrl(String url) {
    try {
      html.window.open(url, '_blank');
    } catch (e) {
      _showErrorSnackbar('خطا در باز کردن لینک');
    }
  }

  String _buildProfileUrl(String input) {
    String url = input.trim();
    if (url.isEmpty) return '';
    url = url.replaceFirst(RegExp(r'^https?://'), '');
    url = url.replaceAll(RegExp(r'^/+|/+$'), '');
    return 'https://$url';
  }

  String _buildCanonicalUrl(String profileUrl) {
    if (profileUrl.isEmpty) return '';
    String url = _buildProfileUrl(profileUrl);
    if (!url.endsWith('/')) {
      url = '$url/';
    }
    return url;
  }
}

class _EditFieldBottomSheetSeo extends StatefulWidget {
  final String fieldKey;
  final String label;
  final String currentValue;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final String? hintText;
  final bool isSwitch;
  final bool switchValue;
  final Future<void> Function(String key, dynamic value) onSave;

  const _EditFieldBottomSheetSeo({
    required this.fieldKey,
    required this.label,
    required this.currentValue,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.hintText,
    this.isSwitch = false,
    this.switchValue = false,
    required this.onSave,
  });

  @override
  State<_EditFieldBottomSheetSeo> createState() =>
      _EditFieldBottomSheetStateSeo();
}

class _EditFieldBottomSheetStateSeo extends State<_EditFieldBottomSheetSeo> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;
  late bool _switchValue;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.currentValue);
    _focusNode = FocusNode();
    _switchValue = widget.switchValue;

    if (!widget.isSwitch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ویرایش ${widget.label}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              if (widget.isSwitch) _buildSwitchField() else _buildTextField(),

              const SizedBox(height: 16),
              _buildActionButtons(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _switchValue ? '✅ فعال' : '❌ غیرفعال',
                  style: TextStyle(
                    fontSize: 14,
                    color: _switchValue ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _switchValue,
            onChanged: (value) => setState(() => _switchValue = value),
            activeColor: Colors.indigo,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: _textController,
      focusNode: _focusNode,
      autofocus: true,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon, color: Colors.indigo),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        hintText: widget.hintText ?? 'لطفاً ${widget.label} را وارد کنید',
        counterText: widget.maxLength != null ? null : '',
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving
                ? null
                : () async {
                    setState(() => _isSaving = true);
                    Navigator.pop(context);
                    if (widget.isSwitch) {
                      await widget.onSave(widget.fieldKey, _switchValue);
                    } else {
                      final value = _textController.text.trim();
                      if (value.isEmpty && widget.fieldKey != 'description') {
                        _showSnackbar(
                          'خطا',
                          'لطفاً مقدار را وارد کنید',
                          isError: true,
                        );
                        setState(() => _isSaving = false);
                        return;
                      }
                      await widget.onSave(widget.fieldKey, value);
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              '💾 ذخیره',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('لغو', style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
