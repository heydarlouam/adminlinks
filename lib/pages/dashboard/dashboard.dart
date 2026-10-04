import 'dart:async';

import 'dart:html' as html;
import 'dart:js' as js;

import 'package:adminlinks/data/datasources/local/expiry_local_storage.dart';
import 'package:adminlinks/data/datasources/local/role_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/pages/users/bloc/user_management_bloc.dart';
import 'package:adminlinks/pages/users/user_management.dart';
import 'package:adminlinks/utils/shimmer_loading.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:adminlinks/pages/global/bloc/profile_bloc.dart';
import 'package:adminlinks/pages/global/bloc/profile_event.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const DashboardScreen({super.key, this.onMenuPressed});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ============================================================
  // متغیرهای QR Code
  // ============================================================
  String _qrImageUrl = '';
  String _qrData = '';
  bool _isLoading = false;
  String? _qrErrorMessage;
  bool _decoderReady = false;

  // 🔒 وضعیت همگام‌سازی اولیه: تا اتمام آن منو قفل و داشبورد شیمر می‌شود
  bool _isSyncing = true;

  @override
  void initState() {
    super.initState();
    _checkDecoder();
    // 🔒 همگام‌سازی اولیه با قفل منو + شیمر
    // ⚠️ حتماً پس از اتمام build اولیه اجرا شود؛ در غیر این صورت
    // تغییر profileSyncingNotifier باعث می‌شود MainScreen (که در حال
    // build کردن همین ویجت است) در حین build صدا بزند setState را.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshWithLock();
    });
  }

  // ============================================================
  // 🔄 همگام‌سازی expire_date و page_type با پنل کاربر
  // ============================================================
  Future<void> _refreshProfileFromPanel() async {
    final result = await getIt<UserRepository>().refreshProfileFromPanel();
    final ok = result.isRight();

    if (!mounted) return;

    if (ok) {
      print('✅ Dashboard: profile synced from panel');
      setState(() {});
      // 🔄 به MainScreen اطلاع بده تا منو بر اساس page_type جدید بازسازی شود
      context.read<ProfileBloc>().add(const ProfileRefreshed());
    } else {
      print('⚠️ Dashboard: profile sync failed');
    }
  }

  /// 🔒 نسخه‌ی قابل استفاده در UI: منو را قفل و شیمر را روشن می‌کند.
  Future<void> _refreshWithLock() async {
    setState(() => _isSyncing = true);
    context.read<ProfileBloc>().add(
      const ProfileSyncingChanged(isSyncing: true),
    );
    try {
      await _refreshProfileFromPanel();
    } finally {
      context.read<ProfileBloc>().add(
        const ProfileSyncingChanged(isSyncing: false),
      );
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  /// 🚫 باز کردن منو در حالت همگام‌سازی مجاز نیست
  void _onMenuPressed() {
    if (!mounted || _isSyncing) return;
    widget.onMenuPressed?.call();
  }

  void _checkDecoder() {
    try {
      final test = js.context.callMethod('testQrDecoder');
      print('🧪 تست Decoder: $test');
      if (test != null && test.toString().contains('ready')) {
        setState(() {
          _decoderReady = true;
        });
      }
    } catch (e) {
      print('❌ Decoder در دسترس نیست: $e');
      setState(() {
        _decoderReady = false;
      });
    }
  }

  void _showInfoSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _pickQRImage() async {
    try {
      print('📁 شروع انتخاب عکس...');
      final input = html.FileUploadInputElement()..accept = 'image/*';
      input.click();

      await input.onChange.first;
      final files = input.files;

      if (files == null || files.isEmpty) {
        print('❌ هیچ فایلی انتخاب نشد');
        return;
      }

      final file = files.first;
      print('📄 نام فایل: ${file.name}');
      print('📏 حجم: ${file.size} bytes');

      setState(() {
        _isLoading = true;
        _qrErrorMessage = null;
        _qrData = '';
      });

      final urlReader = html.FileReader();
      urlReader.readAsDataUrl(file);
      await urlReader.onLoad.first;

      setState(() {
        _qrImageUrl = urlReader.result as String;
      });
      print('✅ عکس نمایش داده شد');

      await _scanQRCodeLocal(file);

      setState(() {
        _isLoading = false;
      });
      print('🏁 فرآیند کامل شد');
    } catch (e) {
      print('❌ خطا: $e');
      setState(() {
        _isLoading = false;
        _qrErrorMessage = 'خطا در خواندن عکس: $e';
      });
    }
  }

  Future<void> _scanQRCodeLocal(html.File file) async {
    try {
      print('🔍 شروع اسکن QR Code با ZXing (آفلاین)...');

      final jsCode = '''
      (function(file) {
        return window.decodeQrFromFile(file);
      })
    ''';

      final jsFunction = js.context.callMethod('eval', [jsCode]);
      final jsPromise = jsFunction.callMethod('call', [js.context, file]);

      final completer = Completer<String>();

      jsPromise.callMethod('then', [
        (value) {
          print('📝 مقدار: $value');
          if (value != null && value.toString().isNotEmpty) {
            completer.complete(value.toString());
          } else {
            completer.completeError('QR Code شناسایی نشد');
          }
        },
        (error) {
          print('❌ خطا: $error');
          completer.completeError(error.toString());
        },
      ]);

      final result = await completer.future;
      print('✅ QR Code خوانده شد: $result');
      setState(() {
        _qrData = result;
        _qrErrorMessage = null;
      });
    } catch (e) {
      print('❌ خطا در اسکن QR Code: $e');
      setState(() {
        _qrData = '';
        _qrErrorMessage = 'QR Code پیدا نشد یا تصویر نامعتبر است';
      });
    }
  }

  void _copyQRData() {
    if (_qrData.isEmpty) return;

    html.window.navigator.clipboard
        ?.writeText(_qrData)
        .then((_) {
          _showInfoSnackbar('✅ اطلاعات QR کد کپی شد', Colors.green);
        })
        .catchError((e) {
          _showInfoSnackbar('❌ خطا در کپی: $e', Colors.red);
        });
  }

  void _clearQRData() {
    setState(() {
      _qrImageUrl = '';
      _qrData = '';
      _qrErrorMessage = null;
    });
  }

  // ============================================================
  // 🎨 AppBar جدید
  // ============================================================
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Typicons.menu),
        onPressed: _onMenuPressed,
        tooltip: _isSyncing ? 'در حال دریافت اطلاعات...' : 'منو',
      ),
      title: const Text(
        'داشبورد',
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
      actions: [const SizedBox(width: 8)],
    );
  }

  // ============================================================
  // 🎨 کارت خوش‌آمد + اطلاعات
  // ============================================================
  Widget _buildWelcomeCard({
    required Color expireColor,
    required String expireStatus,
    required String formattedDate,
    required int remainingDays,
    required double expiryProgress,
    required bool hasDomain,
  }) {
    final user = getIt<UserLocalStorage>();
    final fullName = user.userFullName;
    final brandName = user.userBrandName;
    final logoUrl = user.userLogoUrl;
    final initials = fullName.isNotEmpty
        ? fullName.trim().split(' ').take(2).map((e) => e[0]).join()
        : '?';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 👤 کارت پروفایل
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3949AB).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: logoUrl.isNotEmpty
                      ? Image.network(
                          logoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3949AB),
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3949AB),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '👋 خوش آمدی',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fullName.isNotEmpty ? fullName : 'کاربر',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (brandName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        brandName,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ⏰ کارت انقضا
        if (user.userExpireDate.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: expireColor.withOpacity(0.3),
                width: 1.5,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: expireColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.access_time_rounded,
                        color: expireColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'اعتبار حساب',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: expireColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        remainingDays > 0 ? '$remainingDays روز' : 'منقضی',
                        style: TextStyle(
                          fontSize: 12,
                          color: expireColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: remainingDays > 0 ? expiryProgress : 0.0,
                    minHeight: 8,
                    backgroundColor: expireColor.withOpacity(0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(expireColor),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  expireStatus,
                  style: TextStyle(
                    fontSize: 11,
                    color: expireColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),

        // 📊 کارت اطلاعات
        Container(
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
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildInfoTile(
                      icon: Typicons.link,
                      label: 'آدرس صفحه',
                      value: user.userPathUrl,
                      color: const Color(0xFF3949AB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoTile(
                      icon: Typicons.eye,
                      label: 'بازدید',
                      value: '${user.userVisit}',
                      color: const Color(0xFF00897B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoTile(
                      icon: Typicons.phone_outline,
                      label: 'شماره تماس',
                      value: user.userPhone,
                      color: const Color(0xFFF57C00),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoTile(
                      icon: Typicons.globe,
                      label: 'دامنه',
                      value: hasDomain ? user.userDomainUrl : 'ثبت نشده',
                      color: hasDomain ? const Color(0xFF7B1FA2) : Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value.isNotEmpty ? value : '—',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 کارت QR Code
  // ============================================================
  Widget _buildQRCodeSection() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(20),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B1FA2), Color(0xFFAB47BC)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Typicons.code, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اسکن QR Code',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'عکس QR را انتخاب کنید',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _decoderReady
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _decoderReady ? Icons.check_circle : Icons.access_time,
                      size: 12,
                      color: _decoderReady
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _decoderReady ? 'آماده' : 'در حال بارگذاری',
                      style: TextStyle(
                        fontSize: 10,
                        color: _decoderReady
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (_qrImageUrl.isNotEmpty || _qrData.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Typicons.cancel_circled,
                    color: Colors.red,
                    size: 22,
                  ),
                  onPressed: _clearQRData,
                  tooltip: 'حذف QR Code',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 16),

          GestureDetector(
            onTap: _pickQRImage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: 130,
              decoration: BoxDecoration(
                gradient: _qrImageUrl.isNotEmpty
                    ? null
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF3E5F5), Color(0xFFEDE7F6)],
                      ),
                color: _qrImageUrl.isNotEmpty ? Colors.grey.shade100 : null,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _qrImageUrl.isNotEmpty
                      ? const Color(0xFF7B1FA2)
                      : const Color(0xFF7B1FA2).withOpacity(0.3),
                  width: _qrImageUrl.isNotEmpty ? 2 : 1.5,
                ),
              ),
              child: _qrImageUrl.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            _qrImageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => _buildQRPlaceholder(),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF7B1FA2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Typicons.camera,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'تغییر',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _buildQRPlaceholder(),
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'در حال اسکن...',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

          if (_qrErrorMessage != null)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Typicons.warning, color: Colors.red.shade700, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _qrErrorMessage!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (_qrData.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00897B).withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF00897B).withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Typicons.info_outline,
                        color: Color(0xFF00897B),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'اطلاعات QR Code',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Color(0xFF00897B),
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _copyQRData,
                        icon: const Icon(Typicons.doc, size: 14),
                        label: const Text(
                          'کپی',
                          style: TextStyle(fontSize: 12),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF00897B),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: SelectableText(
                      _qrData,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        fontFamily: 'monospace',
                        color: Color(0xFF1A237E),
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

  Widget _buildQRPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Typicons.code,
              size: 28,
              color: Color(0xFF7B1FA2),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'برای انتخاب عکس QR کلیک کنید',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF7B1FA2),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🧑‍💼 بخش مدیریت کاربران (فقط ادمین)
  // ============================================================
  Widget _buildUserManagementSection() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider<UserManagementBloc>(
              create: (_) => UserManagementBloc(),
              child: const UserManagementScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF3949AB).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.people_alt_outlined,
                color: Color(0xFF3949AB),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مدیریت کاربران',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'مدیریت دسترسی‌های کاربران',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🎯 Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final expiry = getIt<ExpiryLocalStorage>();
    final expireStatus = expiry.expireStatusText;
    final expireColor = expiry.expireColor;
    final formattedDate = expiry.expireDateFormatted;
    final remainingDays = expiry.remainingDays ?? -1;
    final expiryProgress = expiry.expiryProgress;

    final user = getIt<UserLocalStorage>();
    final hasDomain = user.userDomainUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _refreshWithLock,
        color: const Color(0xFF3949AB),
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildWelcomeCard(
                    expireColor: expireColor,
                    expireStatus: expireStatus,
                    formattedDate: formattedDate,
                    remainingDays: remainingDays,
                    expiryProgress: expiryProgress,
                    hasDomain: hasDomain,
                  ),

                  // 🧑‍💼 بخش مدیریت کاربران (فقط ادمین)
                  if (getIt<RoleLocalStorage>().isAdmin) ...[
                    const SizedBox(height: 16),
                    _buildUserManagementSection(),
                  ],

                  _buildQRCodeSection(),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // 🔒 لایه‌ی شیمر تا اتمام همگام‌سازی اولیه
            if (_isSyncing) _buildSyncingOverlay(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🔒 لایه‌ی «در حال دریافت اطلاعات»
  // ============================================================
  Widget _buildSyncingOverlay() {
    return Container(
      color: const Color(0xFFF5F7FB),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 👤 جایگزین کارت خوش‌آمدی
          ShimmerBox(
            baseColor: const Color(0xFFC5CAEA),
            highlightColor: Colors.white.withOpacity(0.65),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFC5CAEA),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerPlaceholder(height: 10, width: 90),
                        const SizedBox(height: 10),
                        ShimmerPlaceholder(height: 16, width: 150),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ⏰ جایگزین کارت انقضا
          ShimmerBox(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EAF6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerPlaceholder(height: 14, width: 110),
                  const SizedBox(height: 12),
                  ShimmerPlaceholder(height: 18, width: 170),
                  const SizedBox(height: 14),
                  ShimmerPlaceholder(height: 8, width: double.infinity),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 💬 پیام وضعیت
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFF3949AB),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'در حال دریافت اطلاعات...',
                style: TextStyle(
                  color: Color(0xFF3949AB),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
