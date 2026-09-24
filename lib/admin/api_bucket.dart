import 'dart:async';

import 'package:adminlinks/admin/service/offline.dart';
import 'package:adminlinks/admin/service/online.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

class ApiBucketScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const ApiBucketScreen({super.key, this.onMenuPressed});

  @override
  State<ApiBucketScreen> createState() => _ApiBucketScreenState();
}

class _ApiBucketScreenState extends State<ApiBucketScreen> {
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isDeleting = false;

  bool _obscureSecretKey = true;

  String? _documentId;
  String _accessKey = '';
  String _secretKey = '';
  String _bucket = '';
  String _region = '';
  String _endpoint = '';
  String _publicUrl = '';
  String _apiKeyPanel = '';
  bool _hasApiBucket = false;

  final TextEditingController _accessKeyController = TextEditingController();
  final TextEditingController _secretKeyController = TextEditingController();
  final TextEditingController _apiKeyPanelController = TextEditingController();
  final TextEditingController _bucketController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _endpointController = TextEditingController();
  final TextEditingController _publicUrlController = TextEditingController();

  // 🎨 رنگ‌ها
  static const Color _primaryOrange = Color(0xFFEF6C00);
  static const Color _darkOrange = Color(0xFFE65100);
  static const Color _lightOrange = Color(0xFFF57C00);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _accessKeyController.dispose();
    _secretKeyController.dispose();
    _apiKeyPanelController.dispose();
    _bucketController.dispose();
    _regionController.dispose();
    _endpointController.dispose();
    _publicUrlController.dispose();
    super.dispose();
  }

  // ============================================================
  // 📥 بارگذاری داده‌ها
  // ============================================================
  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final apiBucket = await AppwriteService.getApiBucketByProfileId(
        SharedPrefManager.userId,
      );

      if (apiBucket != null) {
        await SharedPrefManager.saveArvanConfig(
          accessKey: apiBucket['accesskey']?.toString() ?? '',
          secretKey: apiBucket['secretkey']?.toString() ?? '',
          bucket: apiBucket['bucket']?.toString() ?? '',
          region: apiBucket['region']?.toString() ?? '',
          endpoint: apiBucket['endpoint']?.toString() ?? '',
          publicBaseUrl: apiBucket['publicurl']?.toString() ?? '',
          profileId: SharedPrefManager.userId,
          apiKeyPanel: apiBucket['apikeypanel']?.toString() ?? '',
        );

        if (!mounted) return;
        setState(() {
          _hasApiBucket = true;
          _documentId = apiBucket['id']?.toString();
          _accessKey = apiBucket['accesskey']?.toString() ?? '';
          _secretKey = apiBucket['secretkey']?.toString() ?? '';
          _bucket = apiBucket['bucket']?.toString() ?? '';
          _region = apiBucket['region']?.toString() ?? '';
          _endpoint = apiBucket['endpoint']?.toString() ?? '';
          _publicUrl = apiBucket['publicurl']?.toString() ?? '';
          _apiKeyPanel = apiBucket['apikeypanel']?.toString() ?? '';

          _accessKeyController.text = _accessKey;
          _secretKeyController.text = _secretKey;
          _apiKeyPanelController.text = _apiKeyPanel;
          _bucketController.text = _bucket;
          _regionController.text = _region;
          _endpointController.text = _endpoint;
          _publicUrlController.text = _publicUrl;

          _isLoading = false;
        });

        debugPrint('✅ اطلاعات از سرور دریافت و ذخیره شد');
      } else {
        if (!mounted) return;
        setState(() {
          _hasApiBucket = false;
          _isLoading = false;
          _accessKeyController.clear();
          _secretKeyController.clear();
          _apiKeyPanelController.clear();
          _bucketController.clear();
          _regionController.clear();
          _endpointController.clear();
          _publicUrlController.clear();
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا در بارگذاری: $e');
    }
  }

  // ============================================================
  // 💾 ذخیره
  // ============================================================
  Future<void> _saveApiBucket() async {
    final accessKey = _accessKeyController.text.trim();
    final secretKey = _secretKeyController.text.trim();
    final apiKeyPanel = _apiKeyPanelController.text.trim();

    if (accessKey.isEmpty || secretKey.isEmpty) {
      _showErrorSnackbar('لطفاً Access Key و Secret Key را وارد کنید');
      return;
    }

    if (!SharedPrefManager.isLoggedIn) {
      _showErrorSnackbar('لطفاً ابتدا وارد حساب کاربری شوید');
      return;
    }

    if (SharedPrefManager.userId.isEmpty) {
      _showErrorSnackbar('شناسه کاربر یافت نشد');
      return;
    }

    setState(() => _isSaving = true);

    try {
      bool success;

      if (_hasApiBucket && _documentId != null) {
        success = await AppwriteService.updateApiBucket(
          documentId: _documentId!,
          accessKey: accessKey,
          secretKey: secretKey,
          apiKeyPanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null,
        );
      } else {
        final result = await AppwriteService.createApiBucket(
          accessKey: accessKey,
          secretKey: secretKey,
          bucket: '',
          region: '',
          endpoint: '',
          profileId: SharedPrefManager.userId,
          apiKeyPanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null,
          publicUrl: '',
        );

        success = result != null;
        if (result != null) {
          _documentId = result['id'];
        }
      }

      if (success) {
        await SharedPrefManager.saveArvanConfig(
          accessKey: accessKey,
          secretKey: secretKey,
          bucket: _bucket,
          region: _region,
          endpoint: _endpoint,
          publicBaseUrl: _publicUrl,
          profileId: SharedPrefManager.userId,
          apiKeyPanel: apiKeyPanel,
        );

        if (!mounted) return;
        setState(() {
          _hasApiBucket = true;
          _isSaving = false;
          _accessKey = accessKey;
          _secretKey = secretKey;
          _apiKeyPanel = apiKeyPanel;
        });

        _showSuccessSnackbar('تنظیمات با موفقیت ذخیره شد');
      } else {
        if (!mounted) return;
        setState(() => _isSaving = false);
        _showErrorSnackbar('خطا در ذخیره تنظیمات');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  // ============================================================
  // 🗑️ حذف
  // ============================================================
  Future<void> _deleteApiBucket() async {
    if (_documentId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('حذف تنظیمات'),
          ],
        ),
        content: const Text(
          'آیا از حذف تنظیمات Arvan اطمینان دارید؟\n'
          'پس از حذف، امکان آپلود تصویر وجود نخواهد داشت.',
        ),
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

    if (confirm != true) return;

    setState(() => _isDeleting = true);

    try {
      final success = await AppwriteService.deleteApiBucket(_documentId!);

      if (success) {
        await SharedPrefManager.clearArvanConfig();

        if (!mounted) return;
        setState(() {
          _hasApiBucket = false;
          _isDeleting = false;
          _documentId = null;
          _accessKey = '';
          _secretKey = '';
          _bucket = '';
          _region = '';
          _endpoint = '';
          _publicUrl = '';
          _apiKeyPanel = '';

          _accessKeyController.clear();
          _secretKeyController.clear();
          _apiKeyPanelController.clear();
          _bucketController.clear();
          _regionController.clear();
          _endpointController.clear();
          _publicUrlController.clear();
        });

        _showSuccessSnackbar('تنظیمات با موفقیت حذف شد');
      } else {
        if (!mounted) return;
        setState(() => _isDeleting = false);
        _showErrorSnackbar('خطا در حذف تنظیمات');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  // ============================================================
  // 📢 Snackbars
  // ============================================================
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
        'تنظیمات Arvan Cloud',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryOrange, _darkOrange],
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
            tooltip: 'دریافت اطلاعات از سرور',
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ============================================================
  // 🎨 Editable Field
  // ============================================================
  Widget _buildEditableField({
    required TextEditingController controller,
    required String label,
    required String description,
    required IconData icon,
    String? hint,
    bool obscure = false,
    bool showVisibilityToggle = false,
    bool required = true,
    Color accentColor = _primaryOrange,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.2), width: 1.5),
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
                    Row(
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        if (required)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Text(
                              '*',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: controller,
              obscureText: obscure,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                suffixIcon: showVisibilityToggle
                    ? IconButton(
                        icon: Icon(
                          _obscureSecretKey
                              ? Typicons.eye_outline
                              : Typicons.eye,
                          color: Colors.grey,
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureSecretKey = !_obscureSecretKey;
                          });
                        },
                        tooltip: _obscureSecretKey
                            ? 'نمایش کلید'
                            : 'مخفی کردن کلید',
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accentColor.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accentColor.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accentColor, width: 2),
                ),
                filled: true,
                fillColor: accentColor.withOpacity(0.03),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ❌ Display Field (غیرقابل ویرایش)
  // ============================================================
  Widget _buildDisplayField({
    required TextEditingController controller,
    required String label,
    required String description,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.grey.shade600, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock,
                                size: 9,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'فقط نمایش',
                                style: TextStyle(
                                  fontSize: 8,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: controller,
              enabled: false,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'monospace',
                color: Colors.grey.shade700,
              ),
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
              color: _primaryOrange,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // وضعیت
                    _buildStatusCard(),
                    const SizedBox(height: 16),

                    // توضیحات
                    _buildInfoCard(),
                    const SizedBox(height: 16),

                    // بخش قابل ویرایش
                    _buildSectionTitle(
                      'فیلدهای قابل ویرایش',
                      Icons.edit_outlined,
                      const Color(0xFF3949AB),
                    ),
                    const SizedBox(height: 8),

                    _buildEditableField(
                      controller: _accessKeyController,
                      label: 'Access Key',
                      description: 'کلید دسترسی Arvan Cloud',
                      icon: Typicons.key,
                      hint: 'کلید دسترسی خود را وارد کنید',
                      accentColor: const Color(0xFF3949AB),
                    ),

                    _buildEditableField(
                      controller: _secretKeyController,
                      label: 'Secret Key',
                      description: 'کلید مخفی Arvan Cloud',
                      icon: Typicons.lock,
                      hint: 'کلید مخفی خود را وارد کنید',
                      obscure: _obscureSecretKey,
                      showVisibilityToggle: true,
                      accentColor: const Color(0xFF7B1FA2),
                    ),

                    _buildEditableField(
                      controller: _apiKeyPanelController,
                      label: 'API Key Panel',
                      description: 'کلید پنل API (اختیاری)',
                      icon: Typicons.key_outline,
                      hint: 'کلید پنل API (اختیاری)',
                      required: false,
                      accentColor: const Color(0xFF00897B),
                    ),

                    const SizedBox(height: 16),

                    // بخش نمایشی
                    _buildSectionTitle(
                      'اطلاعات تنظیم شده توسط مدیر',
                      Icons.visibility_outlined,
                      Colors.grey.shade700,
                    ),
                    const SizedBox(height: 8),

                    _buildDisplayField(
                      controller: _bucketController,
                      label: 'Bucket Name',
                      description: 'نام فضای ذخیره‌سازی',
                      icon: Typicons.folder,
                    ),

                    _buildDisplayField(
                      controller: _regionController,
                      label: 'Region',
                      description: 'منطقه سرور',
                      icon: Typicons.globe,
                    ),

                    _buildDisplayField(
                      controller: _endpointController,
                      label: 'Endpoint',
                      description: 'آدرس سرور',
                      icon: Typicons.link,
                    ),

                    _buildDisplayField(
                      controller: _publicUrlController,
                      label: 'Public Base URL',
                      description: 'آدرس عمومی فایل‌ها',
                      icon: Typicons.cloud,
                    ),

                    const SizedBox(height: 16),

                    // دکمه‌ها
                    _buildActionButtons(),

                    const SizedBox(height: 16),

                    // راهنما
                    _buildHelpCard(),
                  ],
                ),
              ),
            ),
    );
  }

  // ============================================================
  // 🎨 Status Card
  // ============================================================
  Widget _buildStatusCard() {
    final isConfigured = _hasApiBucket && _accessKey.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isConfigured
              ? [const Color(0xFF00897B), const Color(0xFF004D40)]
              : [_primaryOrange, _darkOrange],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isConfigured ? const Color(0xFF00897B) : _primaryOrange)
                .withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isConfigured ? Typicons.check_outline : Typicons.warning,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConfigured ? 'تنظیمات فعال است' : 'تنظیمات ناقص است',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isConfigured
                      ? 'سیستم آماده آپلود فایل است'
                      : 'برای فعال‌سازی، کلیدها را وارد کن',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 12,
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
  // 🎨 Info Card
  // ============================================================
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3949AB).withOpacity(0.08),
            const Color(0xFF3949AB).withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3949AB).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Typicons.info_outline, color: Color(0xFF3949AB), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'فقط Access Key و Secret Key توسط شما قابل ویرایش هستند. '
              'بقیه فیلدها توسط مدیر سیستم تنظیم می‌شوند.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blue.shade800,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Section Title
  // ============================================================
  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Action Buttons
  // ============================================================
  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isSaving || _isDeleting
                    ? [
                        _primaryOrange.withOpacity(0.5),
                        _darkOrange.withOpacity(0.5),
                      ]
                    : [_primaryOrange, _darkOrange],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: _isSaving || _isDeleting
                  ? []
                  : [
                      BoxShadow(
                        color: _primaryOrange.withOpacity(0.35),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: (_isSaving || _isDeleting) ? null : _saveApiBucket,
                borderRadius: BorderRadius.circular(14),
                child: Center(
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.save_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _hasApiBucket ? 'به‌روزرسانی' : 'ذخیره',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
        if (_hasApiBucket) ...[
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.shade200, width: 1.5),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: (_isSaving || _isDeleting) ? null : _deleteApiBucket,
                  borderRadius: BorderRadius.circular(14),
                  child: Center(
                    child: _isDeleting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.red,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red.shade700,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'حذف',
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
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
    );
  }

  // ============================================================
  // 🎨 Help Card
  // ============================================================
  Widget _buildHelpCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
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
                  color: const Color(0xFF3949AB).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.menu_book_outlined,
                  color: Color(0xFF3949AB),
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'راهنما',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF1A237E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildHelpRow(
            '۱',
            'Access Key و Secret Key را از پنل Arvan دریافت کنید',
          ),
          _buildHelpRow(
            '۲',
            'API Key Panel برای ارتباط با پنل مدیریت استفاده می‌شود',
          ),
          _buildHelpRow('۳', 'فیلدهای خاکستری توسط مدیر سیستم تنظیم شده‌اند'),
          _buildHelpRow(
            '۴',
            'برای دریافت اطلاعات از سرور، روی دکمه 🔄 کلیک کنید',
          ),
        ],
      ),
    );
  }

  Widget _buildHelpRow(String num, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF3949AB).withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              num,
              style: const TextStyle(
                color: Color(0xFF3949AB),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
