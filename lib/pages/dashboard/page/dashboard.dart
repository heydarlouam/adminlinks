import 'dart:async';

import 'dart:html' as html;
import 'dart:js' as js;

import 'package:adminlinks/data/datasources/local/expiry_local_storage.dart';
import 'package:adminlinks/data/datasources/local/role_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/pages/users/bloc/user_management_bloc.dart';
import 'package:adminlinks/pages/users/page/user_management.dart';
import 'package:adminlinks/utils/image_compressor_bridge.dart';
import 'package:adminlinks/utils/shimmer_loading.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:adminlinks/pages/dashboard/bloc/dashboard_bloc.dart';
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
  bool _decoderReady = false;

  // ============================================================
  // 🗜️ متغیرهای Image Compressor
  // ============================================================
  String _originalImageUrl = '';
  html.File? _pickedImageFile;
  bool _compressorReady = false;

  // تنظیمات فشرده‌سازی
  double _compressQuality = 0.8;
  String _compressFormat = 'image/jpeg';

  CompressedImageResult? _compressResult;

  // ============================================================
  // 📦 متغیرهای حالت دسته‌ای (Batch) — خروجی ZIP
  // ============================================================
  /// فایل‌های انتخاب‌شده برای حالت دسته‌ای (هر کدام تنظیمات خودش را دارد).
  List<BatchFileEntry> _batchEntries = [];

  late final DashboardBloc _bloc;

  @override
  void initState() {
    super.initState();

    _bloc = context.read<DashboardBloc>();

    _checkDecoder();
    _checkCompressor();
    // 🔒 همگام‌سازی اولیه با قفل منو + شیمر
    // ⚠️ حتماً پس از اتمام build اولیه اجرا شود؛ در غیر این صورت
    // تغییر profileSyncingNotifier باعث می‌شود MainScreen (که در حال
    // build کردن همین ویجت است) در حین build صدا بزند setState را.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshWithLock();
    });
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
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
    _bloc.add(const DashboardSyncRequested());
    context.read<ProfileBloc>().add(
      const ProfileSyncingChanged(isSyncing: true),
    );
    try {
      await _refreshProfileFromPanel();
    } finally {
      context.read<ProfileBloc>().add(
        const ProfileSyncingChanged(isSyncing: false),
      );
    }
  }

  /// 🚫 باز کردن منو در حالت همگام‌سازی مجاز نیست
  void _onMenuPressed() {
    if (!mounted || _bloc.isSyncing) return;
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
    if (!_decoderReady) {
      _showInfoSnackbar(
        '⏳ لطفاً صبر کنید... بارگذاری ابزار اسکن هنوز کامل نشده است',
        Colors.orange,
      );
      return;
    }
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

      _bloc.add(const DashboardQrScanStarted());

      final urlReader = html.FileReader();
      urlReader.readAsDataUrl(file);
      await urlReader.onLoad.first;

      setState(() {
        _qrImageUrl = urlReader.result as String;
      });
      print('✅ عکس نمایش داده شد');

      await _scanQRCodeLocal(file);
      print('🏁 فرآیند کامل شد');
    } catch (e) {
      print('❌ خطا: $e');
      _bloc.add(DashboardQrScanFailed('خطا در خواندن عکس: $e'));
    }
  }

  Future<void> _scanQRCodeLocal(html.File file) async {
    try {
      _bloc.add(const DashboardQrScanStarted());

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
      _bloc.add(DashboardQrScanCompleted(result));
    } catch (e) {
      print('❌ خطا در اسکن QR Code: $e');
      _bloc.add(
        const DashboardQrScanFailed('QR Code پیدا نشد یا تصویر نامعتبر است'),
      );
    }
  }

  void _copyQRData() {
    final qrData = _bloc.state.qrData;
    if (qrData.isEmpty) return;

    html.window.navigator.clipboard
        ?.writeText(qrData)
        .then((_) {
          _showInfoSnackbar('✅ اطلاعات QR کد کپی شد', Colors.green);
        })
        .catchError((e) {
          _showInfoSnackbar('❌ خطا در کپی: $e', Colors.red);
        });
  }

  void _clearQRData() {
    setState(() => _qrImageUrl = '');
    _bloc.add(const DashboardQrCleared());
  }

  // ============================================================
  // 🗜️ Image Compressor
  // ============================================================

  /// بررسی بارگذاری ماژول جاوااسکریپتی کم‌کردن حجم
  void _checkCompressor() {
    try {
      final test = js.context.callMethod('testImageCompressor');
      print('🧪 تست Compressor: $test');
      if (test != null && test.toString().contains('ready')) {
        setState(() => _compressorReady = true);
        return;
      }
    } catch (e) {
      print('❌ Compressor در دسترس نیست: $e');
    }
    // ماژول هنوز بارگذاری نشده — دوباره تلاش کن
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _checkCompressor();
    });
  }

  /// انتخاب عکس برای فشرده‌سازی
  Future<void> _pickImageForCompress() async {
    if (!_compressorReady) {
      _showInfoSnackbar(
        '⏳ لطفاً صبر کنید... بارگذاری ابزار کم‌کردن حجم هنوز کامل نشده است',
        Colors.orange,
      );
      return;
    }

    try {
      final input = html.FileUploadInputElement()..accept = 'image/*';
      input.click();
      await input.onChange.first;

      final files = input.files;
      if (files == null || files.isEmpty) return;

      final file = files.first;
      _pickedImageFile = file;

      final urlReader = html.FileReader();
      urlReader.readAsDataUrl(file);
      await urlReader.onLoad.first;

      if (!mounted) return;
      setState(() {
        _originalImageUrl = urlReader.result as String;
        _compressResult = null;
      });
      _bloc.add(const DashboardCompressCleared());
    } catch (e) {
      _showInfoSnackbar('❌ خطا در انتخاب عکس: $e', Colors.red);
    }
  }

  /// اجرای فشرده‌سازی
  Future<void> _runCompress() async {
    final file = _pickedImageFile;
    if (file == null) return;

    _bloc.add(const DashboardCompressStarted());

    try {
      final result = await ImageCompressorBridge.compress(
        file: file,
        quality: _compressQuality,
        format: _compressFormat,
        onProgress: (percent, stage) {
          _bloc.add(DashboardCompressProgressed(percent, stage));
        },
      );

      if (!mounted) return;
      setState(() => _compressResult = result);
      _bloc.add(DashboardCompressCompleted(result));
      _showInfoSnackbar('✅ حجم عکس کم شد', Colors.green);
    } catch (e) {
      _bloc.add(DashboardCompressFailed('خطا: $e'));
      _showInfoSnackbar('❌ خطا در کم‌کردن حجم: $e', Colors.red);
    }
  }

  void _clearCompress() {
    setState(() {
      _pickedImageFile = null;
      _originalImageUrl = '';
      _compressResult = null;
    });
    _bloc.add(const DashboardCompressCleared());
  }

  // ============================================================
  // 📦 حالت دسته‌ای (Batch) — خروجی ZIP
  // ============================================================

  /// انتخاب چند عکس برای فشرده‌سازی دسته‌ای
  Future<void> _pickImagesForBatch() async {
    if (!_compressorReady) {
      _showInfoSnackbar(
        '⏳ لطفاً صبر کنید... بارگذاری ابزار کم‌کردن حجم هنوز کامل نشده است',
        Colors.orange,
      );
      return;
    }

    try {
      final input = html.FileUploadInputElement()
        ..accept = 'image/*'
        ..multiple = true;
      input.click();
      await input.onChange.first;

      final files = input.files;
      if (files == null || files.isEmpty) return;

      // ساخت پیش‌نمایش برای هر فایل
      final entries = <BatchFileEntry>[];
      final existingFiles = _batchEntries
          .map(
            (entry) =>
                '${entry.file.name}:${entry.file.size}:${entry.file.lastModified}',
          )
          .toSet();
      for (final file in files) {
        final fileKey = '${file.name}:${file.size}:${file.lastModified}';
        if (!existingFiles.add(fileKey)) continue;

        String previewUrl = '';
        try {
          final reader = html.FileReader();
          reader.readAsDataUrl(file);
          await reader.onLoad.first;
          previewUrl = reader.result as String;
        } catch (_) {
          previewUrl = '';
        }
        entries.add(
          BatchFileEntry(
            file: file,
            previewUrl: previewUrl,
            format: _compressFormat,
            quality: _compressQuality,
          ),
        );
      }

      if (!mounted) return;
      if (entries.isNotEmpty) {
        setState(() => _batchEntries = [..._batchEntries, ...entries]);
        _bloc.add(const DashboardCompressBatchCleared());
      }
      _showInfoSnackbar(
        entries.isEmpty
            ? 'ℹ️ عکس جدیدی به فهرست اضافه نشد'
            : '✅ ${entries.length} عکس اضافه شد — تنظیمات هر کدام را بررسی کنید',
        Colors.green,
      );
    } catch (e) {
      _showInfoSnackbar('❌ خطا در انتخاب عکس‌ها: $e', Colors.red);
    }
  }

  /// اجرای فشرده‌سازی دسته‌ای و ساخت ZIP
  Future<void> _runBatchCompress() async {
    if (_batchEntries.isEmpty) return;

    _bloc.add(const DashboardCompressBatchStarted());

    try {
      final result = await ImageCompressorBridge.compressBatch(
        entries: _batchEntries,
        onProgress: (percent, stage) {
          _bloc.add(DashboardCompressBatchProgressed(percent, stage));
        },
        onFileChanged: (index) {
          _bloc.add(DashboardCompressBatchFileChanged(index));
        },
      );

      if (!mounted) return;
      setState(() {});
      _bloc.add(DashboardCompressBatchCompleted(result));
      _showInfoSnackbar(
        '✅ ${result.successCount} عکس فشرده شد — ZIP آماده است',
        Colors.green,
      );
    } catch (e) {
      _bloc.add(DashboardCompressBatchFailed('خطا: $e'));
      _showInfoSnackbar('❌ خطا در فشرده‌سازی دسته‌ای: $e', Colors.red);
    }
  }

  void _clearBatch() {
    setState(() => _batchEntries = []);
    _bloc.add(const DashboardCompressBatchCleared());
  }

  void _removeBatchEntry(int index) {
    setState(() => _batchEntries.removeAt(index));
    _bloc.add(const DashboardCompressBatchCleared());
  }

  void _updateBatchEntry(BatchFileEntry entry, VoidCallback update) {
    setState(() {
      update();
      entry
        ..result = null
        ..error = null
        ..percent = 0;
    });
    _bloc.add(const DashboardCompressBatchCleared());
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
        tooltip: _bloc.isSyncing ? 'در حال دریافت اطلاعات...' : 'منو',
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
  Widget _buildQRCodeSection(DashboardState state) {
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
              if (_qrImageUrl.isNotEmpty || state.qrData.isNotEmpty)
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

          if (state.qrStatus == QrScanStatus.scanning)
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

          if (state.qrErrorMessage != null)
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
                      state.qrErrorMessage!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (state.qrData.isNotEmpty) ...[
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
                      state.qrData,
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
  // 🗜️ کارت کم‌کردن حجم عکس
  // ============================================================
  Widget _buildCompressorSection(DashboardState state) {
    final isProcessing = state.compressStatus == CompressStatus.processing;
    final hasImage = _originalImageUrl.isNotEmpty;
    final result = state.compressResult ?? _compressResult;
    final hasError =
        state.compressStatus == CompressStatus.failure &&
        state.compressErrorMessage != null;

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
          // --- هدر ---
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00897B), Color(0xFF26A69A)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Typicons.picture,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'کم‌کردن حجم عکس',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'فشرده‌سازی بدون افت کیفیت ظاهری',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _compressorReady
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _compressorReady ? Icons.check_circle : Icons.access_time,
                      size: 12,
                      color: _compressorReady
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _compressorReady ? 'آماده' : 'در حال بارگذاری',
                      style: TextStyle(
                        fontSize: 10,
                        color: _compressorReady
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasImage)
                IconButton(
                  icon: const Icon(
                    Typicons.cancel_circled,
                    color: Colors.red,
                    size: 22,
                  ),
                  onPressed: isProcessing ? null : _clearCompress,
                  tooltip: 'حذف عکس',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // --- انتخاب عکس ---
          GestureDetector(
            onTap: isProcessing ? null : _pickImageForCompress,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: hasImage ? 180 : 120,
              decoration: BoxDecoration(
                gradient: hasImage
                    ? null
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
                      ),
                color: hasImage ? Colors.grey.shade100 : null,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: hasImage
                      ? const Color(0xFF00897B)
                      : const Color(0xFF00897B).withOpacity(0.3),
                  width: hasImage ? 2 : 1.5,
                ),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            _originalImageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                _buildCompressorPlaceholder(),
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
                                color: const Color(0xFF00897B),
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
                                    'تغییر عکس',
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
                  : _buildCompressorPlaceholder(),
            ),
          ),

          // --- تنظیمات ---
          if (hasImage && !isProcessing) ...[
            const SizedBox(height: 14),

            // کیفیت
            Row(
              children: [
                const Text('کیفیت:', style: TextStyle(fontSize: 13)),
                Expanded(
                  child: Slider(
                    value: _compressQuality,
                    min: 0.1,
                    max: 1.0,
                    divisions: 18,
                    label: '${(_compressQuality * 100).round()}%',
                    onChanged: (v) => setState(() => _compressQuality = v),
                  ),
                ),
                Text(
                  '${(_compressQuality * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // فرمت
            DropdownButtonFormField<String>(
              value: _compressFormat,
              decoration: const InputDecoration(
                labelText: 'فرمت خروجی',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'image/jpeg', child: Text('JPG')),
                DropdownMenuItem(value: 'image/webp', child: Text('WEBP')),
                DropdownMenuItem(value: 'image/png', child: Text('PNG')),
              ],
              onChanged: (v) =>
                  setState(() => _compressFormat = v ?? 'image/jpeg'),
            ),
            const SizedBox(height: 12),

            // دکمه
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _runCompress,
                icon: const Icon(Typicons.upload),
                label: const Text('شروع کم‌کردن حجم'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],

          // --- Progress Bar ---
          if (isProcessing) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: state.compressPercent / 100,
                minHeight: 10,
                backgroundColor: const Color(0xFF00897B).withOpacity(0.15),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF00897B),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  state.compressStage,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  '${state.compressPercent}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00897B),
                  ),
                ),
              ],
            ),
          ],

          // --- خطا ---
          if (hasError) ...[
            const SizedBox(height: 12),
            Container(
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
                      state.compressErrorMessage!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // --- نتیجه ---
          if (result != null &&
              state.compressStatus == CompressStatus.success) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF00897B).withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF00897B).withOpacity(0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // پیش‌نمایش قبل/بعد (دو تصویر کنار هم)
                  Row(
                    children: [
                      // قبل
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'قبل',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                height: 100,
                                color: Colors.grey.shade100,
                                child: Image.network(
                                  _originalImageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              result.originalSizeText,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // بعد
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'بعد',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF00897B),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                height: 100,
                                color: Colors.grey.shade100,
                                child: Image.network(
                                  result.previewUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              result.compressedSizeText,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF00897B),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Color(0xFF00897B),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'نتیجه',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF00897B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildResultRow('📦 حجم اصلی', result.originalSizeText),
                  _buildResultRow('📉 حجم خروجی', result.compressedSizeText),
                  _buildResultRow(
                    '💰 کاهش',
                    '${result.savedPercent.toStringAsFixed(1)}%',
                    highlight: result.savedPercent >= 0
                        ? Colors.green
                        : Colors.orange,
                  ),
                  _buildResultRow(
                    '📐 ابعاد اصلی',
                    '${result.originalWidth} × ${result.originalHeight}',
                  ),
                  _buildResultRow(
                    '📐 ابعاد خروجی',
                    '${result.width} × ${result.height}',
                  ),
                  _buildResultRow(
                    '🎚️ کیفیت',
                    '${(result.quality * 100).round()}%',
                  ),
                  _buildResultRow('🧩 فرمت', result.format),

                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: result.download,
                      icon: const Icon(Typicons.download_outline),
                      label: Text('دانلود (${result.outputName})'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00897B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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

  Widget _buildCompressorPlaceholder() {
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
              Typicons.picture,
              size: 28,
              color: Color(0xFF00897B),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'برای انتخاب عکس کلیک کنید',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF00897B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📦 بخش حالت دسته‌ای (Batch) — خروجی ZIP
  // ============================================================
  Widget _buildBatchCompressorSection(DashboardState state) {
    final isProcessing = state.batchStatus == CompressStatus.processing;
    final hasFiles = _batchEntries.isNotEmpty;
    final result = state.batchResult;
    final hasError =
        state.batchStatus == CompressStatus.failure &&
        state.batchErrorMessage != null;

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
          // --- هدر ---
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Typicons.box, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'کم‌کردن حجم گروهی عکس‌ها',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'چند عکس را انتخاب کنید، همه فشرده و در یک ZIP دریافت کنید',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              if (hasFiles)
                IconButton(
                  icon: const Icon(
                    Typicons.cancel_circled,
                    color: Colors.red,
                    size: 22,
                  ),
                  onPressed: isProcessing ? null : _clearBatch,
                  tooltip: 'حذف همه',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // --- انتخاب عکس‌ها ---
          if (!hasFiles)
            GestureDetector(
              onTap: isProcessing ? null : _pickImagesForBatch,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: double.infinity,
                height: 110,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF3E5F5), Color(0xFFE1BEE7)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF6A1B9A).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Center(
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
                          Typicons.box,
                          size: 28,
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'برای انتخاب چند عکس کلیک کنید',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6A1B9A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // --- لیست فایل‌ها (هر کدام تنظیمات + پروگرس + خروجی خودش) ---
          if (hasFiles) ...[
            for (var i = 0; i < _batchEntries.length; i++)
              _buildBatchFileCard(state, i),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: isProcessing ? null : _pickImagesForBatch,
                icon: const Icon(
                  Typicons.plus_outline,
                  size: 14,
                  color: Color(0xFF6A1B9A),
                ),
                label: const Text(
                  'افزودن/تغییر عکس‌ها',
                  style: TextStyle(
                    color: Color(0xFF6A1B9A),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],

          // --- دکمه شروع ---
          if (hasFiles && !isProcessing) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _runBatchCompress,
                icon: const Icon(Typicons.upload),
                label: Text(
                  'فشرده‌سازی و ساخت ZIP از ${_batchEntries.length} عکس',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A1B9A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],

          // --- Progress Bar کلی ---
          if (isProcessing) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: state.batchPercent / 100,
                minHeight: 10,
                backgroundColor: const Color(0xFF6A1B9A).withOpacity(0.15),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF6A1B9A),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    state.batchStage,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${state.batchPercent}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6A1B9A),
                  ),
                ),
              ],
            ),
          ],

          // --- خطا ---
          if (hasError) ...[
            const SizedBox(height: 12),
            Container(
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
                      state.batchErrorMessage!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // --- نتیجه ZIP ---
          if (result != null &&
              state.batchStatus == CompressStatus.success) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF6A1B9A).withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF6A1B9A).withOpacity(0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Color(0xFF6A1B9A),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'نتیجه نهایی',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildResultRow(
                    '🖼️ تعداد عکس‌ها',
                    '${result.successCount} عکس',
                  ),
                  if (!result.allSucceeded)
                    _buildResultRow(
                      '⚠️ ناموفق',
                      '${result.failedFiles.length} فایل',
                      highlight: Colors.orange,
                    ),
                  _buildResultRow('📦 فایل خروجی', result.zipFileName),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: result.downloadZip,
                      icon: const Icon(Typicons.download_outline),
                      label: const Text('دانلود ZIP'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A1B9A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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

  /// کارتِ یک فایل در حالت دسته‌ای: پیش‌نمایش، تنظیمات، پروگرس و نتیجه.
  Widget _buildBatchFileCard(DashboardState state, int index) {
    final entry = _batchEntries[index];
    final isProcessing = state.batchStatus == CompressStatus.processing;
    final result = entry.result;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: entry.hasError
              ? Colors.red.shade200
              : (result != null
                    ? const Color(0xFF6A1B9A).withOpacity(0.4)
                    : Colors.grey.shade300),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- ردیف بالا: پیش‌نمایش + نام + وضعیت ---
          Row(
            children: [
              // پیش‌نمایش
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: entry.previewUrl.isEmpty
                      ? const Icon(Icons.broken_image, size: 24)
                      : Image.network(
                          entry.previewUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image, size: 24),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              // نام + وضعیت
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_formatBytes(entry.originalSize)} → '
                      '${result?.compressedSizeText ?? '—'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: result != null
                            ? Colors.green.shade700
                            : Colors.grey.shade600,
                      ),
                    ),
                    if (result != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          result.savedPercent >= 0
                              ? '📉 ${result.savedPercent.toStringAsFixed(0)}% کمتر — ${_formatLabel(result.format)}'
                              : '⚠️ حجم بیشتر شد',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: result.savedPercent >= 0
                                ? Colors.green.shade700
                                : Colors.orange.shade700,
                          ),
                        ),
                      ),
                    if (entry.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '❌ ${entry.error}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.red.shade700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              if (!isProcessing)
                IconButton(
                  tooltip: 'حذف این عکس',
                  icon: const Icon(Icons.close, color: Colors.red, size: 20),
                  onPressed: () => _removeBatchEntry(index),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),

          if (result != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildBatchPreview(
                    label: 'قبل',
                    imageUrl: entry.previewUrl,
                    size: _formatBytes(entry.originalSize),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBatchPreview(
                    label: 'بعد',
                    imageUrl: result.previewUrl,
                    size: result.compressedSizeText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  'کاهش حجم: ${result.savedPercent.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  'ابعاد خروجی: ${result.width} × ${result.height}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  'کیفیت: ${(result.quality * 100).round()}%',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Text(
                  'فرمت: ${_formatLabel(result.format)}',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],

          // --- پروگرس بارِ این فایل ---
          if (isProcessing || entry.percent > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: entry.percent / 100,
                minHeight: 6,
                backgroundColor: const Color(0xFF6A1B9A).withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(
                  entry.hasError
                      ? Colors.red.shade400
                      : (entry.isDone
                            ? Colors.green.shade500
                            : const Color(0xFFAB47BC)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.isDone
                  ? '✅ تکمیل شد'
                  : entry.hasError
                  ? '❌ خطا'
                  : 'در حال پردازش... ${entry.percent}%',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],

          // --- تنظیمات این فایل ---
          if (!isProcessing) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'کیفیت:',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
                Expanded(
                  child: Slider(
                    value: entry.quality,
                    min: 0.1,
                    max: 1.0,
                    divisions: 18,
                    label: '${(entry.quality * 100).round()}%',
                    onChanged: (value) =>
                        _updateBatchEntry(entry, () => entry.quality = value),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${(entry.quality * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            DropdownButtonFormField<String>(
              value: _batchFormatValue(entry.format),
              isDense: true,
              decoration: const InputDecoration(
                labelText: 'فرمت خروجی',
                isDense: true,
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'image/jpeg', child: Text('JPG')),
                DropdownMenuItem(value: 'image/webp', child: Text('WEBP')),
                DropdownMenuItem(value: 'image/png', child: Text('PNG')),
              ],
              onChanged: (value) {
                if (value == null) return;
                _updateBatchEntry(entry, () => entry.format = value);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBatchPreview({
    required String label,
    required String imageUrl,
    required String size,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF6A1B9A),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 84,
            width: double.infinity,
            color: Colors.grey.shade100,
            child: imageUrl.isEmpty
                ? const Icon(Icons.broken_image)
                : Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(size, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  /// برچسب کوتاهِ فرمت برای نمایش.
  String _formatLabel(String format) {
    switch (format) {
      case 'image/jpeg':
        return 'JPG';
      case 'image/webp':
        return 'WEBP';
      case 'image/png':
        return 'PNG';
      default:
        return format;
    }
  }

  /// مقدار فعلیِ dropdown فرمت (برای جلوگیری از خطای مقدار نامعتبر).
  String _batchFormatValue(String format) {
    const valid = ['image/jpeg', 'image/webp', 'image/png'];
    return valid.contains(format) ? format : 'image/jpeg';
  }

  /// قالب‌بندی حجم فایل به‌صورت خوانا.
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '۰ بایت';
    const units = ['بایت', 'KB', 'MB', 'GB'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var size = bytes.toDouble();
    var unitIndex = 0;
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    var text = size.toStringAsFixed(unitIndex == 0 ? 0 : 1);
    // تبدیل ارقام انگلیسی به فارسی
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(en[i], persian[i]);
    }
    return '$text ${units[unitIndex]}';
  }

  /// یک سطر از جدول نتایج فشرده‌سازی
  Widget _buildResultRow(String label, String value, {Color? highlight}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: highlight ?? const Color(0xFF1A237E),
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

    // 🔄 این ویجت باید روی هر تغییر وضعیت بلاک (همگام‌سازی + اسکن QR +
    // کم‌کردن حجم) rebuild شود؛ در غیر این صورت نتیجه‌ی عملیات‌ها هرگز
    // در UI نمایش داده نمی‌شود و «در حال اسکن...» برای همیشه می‌ماند.
    return BlocBuilder<DashboardBloc, DashboardState>(
      buildWhen: (previous, current) =>
          previous.isSyncing != current.isSyncing ||
          previous.qrStatus != current.qrStatus ||
          previous.qrData != current.qrData ||
          previous.qrErrorMessage != current.qrErrorMessage ||
          previous.compressStatus != current.compressStatus ||
          previous.compressPercent != current.compressPercent ||
          previous.compressStage != current.compressStage ||
          previous.compressErrorMessage != current.compressErrorMessage ||
          previous.compressResult != current.compressResult ||
          previous.batchStatus != current.batchStatus ||
          previous.batchPercent != current.batchPercent ||
          previous.batchStage != current.batchStage ||
          previous.batchErrorMessage != current.batchErrorMessage ||
          previous.batchResult != current.batchResult,
      builder: (context, state) {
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

                      _buildQRCodeSection(state),
                      const SizedBox(height: 12),
                      _buildCompressorSection(state),
                      const SizedBox(height: 12),
                      _buildBatchCompressorSection(state),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                // 🔒 لایه‌ی شیمر تا اتمام همگام‌سازی اولیه
                if (state.isSyncing) _buildSyncingOverlay(),
              ],
            ),
          ),
        );
      },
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
