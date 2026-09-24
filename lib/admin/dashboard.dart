import 'dart:async';

import 'dart:html' as html;
import 'dart:js' as js;

import 'package:adminlinks/admin/service/offline.dart';
import 'package:adminlinks/admin/service/online.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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

  // ============================================================
  // متغیرهای تیکت
  // ============================================================
  List<Map<String, dynamic>> _tickets = [];
  bool _isLoadingTickets = false;

  // ============================================================
  // متغیرهای استیت تیکت
  // ============================================================
  Map<String, String> _ticketStates = {};
  Map<String, bool> _ticketLoading = {};

  @override
  void initState() {
    super.initState();
    _checkDecoder();
    _loadTickets();
    _loadTicketStates();
  }

  Future<void> _loadTickets() async {
    if (!mounted) return;

    setState(() {
      _isLoadingTickets = true;
    });

    try {
      final tickets = await AppwriteService.getTickets(
        SharedPrefManager.userId,
      );

      if (!mounted) return;

      final Map<String, String> newStates = {};
      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        final status = ticket['status']?.toString() ?? 'pending';
        newStates[type] = status;
      }

      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          newStates[type] = userTypes.contains(type) ? 'active' : 'idle';
        }
      }

      setState(() {
        _tickets = tickets;
        _ticketStates = newStates;
        _ticketLoading = {};
        _isLoadingTickets = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error loading tickets: $e');
    }
  }

  Future<void> _loadTicketStates() async {
    try {
      final profileId = SharedPrefManager.userId;

      final user = await AppwriteService.getMyProfile();
      final tickets = await AppwriteService.getTickets(profileId);

      if (!mounted) return;

      final Map<String, String> newStates = {};

      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        String status = ticket['status']?.toString() ?? 'pending';

        if (status == 'approved' && user != null) {
          final pageTypesRaw = user['page_type']?.toString() ?? '';
          final pageTypes = pageTypesRaw
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();

          if (pageTypes.contains(type)) {
            status = 'active';
            await AppwriteService.updateTicketStatus(
              documentId: ticket['id'],
              status: 'active',
            );
          }
        }

        newStates[type] = status;
      }

      if (user != null) {
        final pageTypesRaw = user['page_type']?.toString() ?? '';
        final pageTypes = pageTypesRaw
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        for (final type in pageTypes) {
          newStates[type] = 'active';
        }
      }

      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          newStates[type] = userTypes.contains(type) ? 'active' : 'idle';
        }
      }

      if (!mounted) return;

      setState(() {
        _tickets = tickets;
        _ticketStates = newStates;
        _ticketLoading = {};
        _isLoadingTickets = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error loading ticket states: $e');
    }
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

  Future<void> _refreshTicketStates() async {
    if (!mounted) return;

    setState(() {
      _isLoadingTickets = true;
    });

    try {
      final profileId = SharedPrefManager.userId;

      final tickets = await AppwriteService.getTickets(profileId);
      final user = await AppwriteService.getMyProfile();

      if (!mounted) return;

      final Map<String, String> newStates = {};

      for (final ticket in tickets) {
        final type = ticket['requested_type']?.toString() ?? '';
        String status = ticket['status']?.toString() ?? 'pending';

        if (status == 'approved') {
          final pageTypesRaw = user?['page_type']?.toString() ?? '';
          final pageTypes = pageTypesRaw
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();

          if (pageTypes.contains(type)) {
            status = 'active';
            await AppwriteService.updateTicketStatus(
              id: ticket['id'],
              status: 'active',
            );
          }
        }

        newStates[type] = status;
      }

      if (user != null) {
        final pageTypesRaw = user['page_type']?.toString() ?? '';
        final pageTypes = pageTypesRaw
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        for (final type in pageTypes) {
          newStates[type] = 'active';
        }
      }

      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          newStates[type] = userTypes.contains(type) ? 'active' : 'idle';
        }
      }

      if (!mounted) return;

      setState(() {
        _tickets = tickets;
        _ticketStates = newStates;
        _ticketLoading = {};
        _isLoadingTickets = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(child: Text('وضعیت درخواست‌ها به‌روزرسانی شد')),
            ],
          ),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error refreshing ticket states: $e');
    }
  }

  Future<void> _createTicket(String requestedType) async {
    final currentState = _ticketStates[requestedType] ?? 'idle';

    if (currentState == 'pending') {
      _showInfoSnackbar('⏳ درخواست شما در حال بررسی است...', Colors.orange);
      return;
    }

    if (currentState == 'active' || currentState == 'approved') {
      _showInfoSnackbar('✅ این بخش قبلاً فعال شده است', Colors.green);
      return;
    }

    final userTypes = SharedPrefManager.userPageType;
    if (userTypes.contains(requestedType)) {
      setState(() {
        _ticketStates[requestedType] = 'active';
      });
      _showInfoSnackbar('✅ این بخش قبلاً فعال شده است', Colors.green);
      return;
    }

    final existingTicket = await AppwriteService.getTicketStatus(
      SharedPrefManager.userId,
      requestedType,
    );

    // اگر تیکت rejected وجود داره
    if (existingTicket != null && existingTicket['status'] == 'rejected') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.refresh, color: Colors.blue),
              SizedBox(width: 8),
              Text('ثبت مجدد درخواست'),
            ],
          ),
          content: const Text(
            'شما قبلاً برای این بخش درخواست ثبت کرده‌اید که رد شده است.\n'
            'آیا می‌خواهید دوباره درخواست دهید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('لغو'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('ثبت مجدد'),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      setState(() {
        _isLoadingTickets = true;
        _ticketLoading[requestedType] = true;
        _ticketStates[requestedType] = 'pending';
      });

      try {
        await AppwriteService.updateTicketStatus(
          id: existingTicket['id'],
          status: 'pending',
        );

        setState(() {
          final index = _tickets.indexWhere(
            (t) => t['id'] == existingTicket['id'],
          );
          if (index != -1) {
            _tickets[index]['status'] = 'pending';
          }
          _ticketStates[requestedType] = 'pending';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });

        _showInfoSnackbar('✅ درخواست شما مجدداً ثبت شد', Colors.green);
      } catch (e) {
        setState(() {
          _ticketStates[requestedType] = 'rejected';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });
        _showInfoSnackbar('خطا: $e', Colors.red);
      }
      return;
    }

    if (existingTicket != null && existingTicket['status'] == 'pending') {
      setState(() {
        _ticketStates[requestedType] = 'pending';
      });
      _showInfoSnackbar(
        '⏳ درخواست شما قبلاً ثبت شده و در حال بررسی است',
        Colors.orange,
      );
      return;
    }

    final typeLabels = {
      'basic': 'بیسیک (دسترسی کامل به لینک‌ها و کارت‌ها)',
      'reserve': 'رزرو (ساعات کاری و نوبت‌ها)',
      'portfolio': 'نمونه کارها',
      'menu': 'منو',
    };

    final ticketMessage =
        '''
درخواست فعال‌سازی ${typeLabels[requestedType] ?? requestedType}

نام کامل: ${SharedPrefManager.userFullName}
شماره تماس: ${SharedPrefManager.userPhone}
آدرس صفحه: tmlinks.ir/${SharedPrefManager.userPathUrl}

من درخواست دارم بخش ${typeLabels[requestedType] ?? requestedType} برای من فعال شود.
''';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.send, color: Colors.blue),
            SizedBox(width: 8),
            Text('ثبت درخواست جدید'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'آیا از ثبت درخواست مطمئن هستید؟',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                typeLabels[requestedType] ?? requestedType,
                style: TextStyle(
                  color: Colors.blue.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('ثبت درخواست'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoadingTickets = true;
      _ticketLoading[requestedType] = true;
      _ticketStates[requestedType] = 'pending';
    });

    try {
      final newTicket = await AppwriteService.createTicket(
        profileId: SharedPrefManager.userId,
        fullname: SharedPrefManager.userFullName,
        phone: SharedPrefManager.userPhone,
        pathUrl: SharedPrefManager.userPathUrl,
        requestedType: requestedType,
        message: ticketMessage,
      );

      if (newTicket != null) {
        setState(() {
          _tickets.insert(0, newTicket);
          _ticketStates[requestedType] = 'pending';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });

        _showInfoSnackbar('✅ درخواست شما با موفقیت ثبت شد', Colors.green);
      } else {
        setState(() {
          _ticketStates[requestedType] = 'idle';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });
        _showInfoSnackbar('❌ خطا در ثبت درخواست', Colors.red);
      }
    } catch (e) {
      setState(() {
        _ticketStates[requestedType] = 'idle';
        _ticketLoading[requestedType] = false;
        _isLoadingTickets = false;
      });
      _showInfoSnackbar('خطا: $e', Colors.red);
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
        onPressed: widget.onMenuPressed,
        tooltip: 'منو',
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
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Typicons.arrows_cw, size: 20),
            onPressed: _refreshTicketStates,
            tooltip: 'بررسی وضعیت درخواست‌ها',
          ),
        ),
        const SizedBox(width: 8),
      ],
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
    required bool hasDomain,
  }) {
    final fullName = SharedPrefManager.userFullName;
    final brandName = SharedPrefManager.userBrandName;
    final logoUrl = SharedPrefManager.userLogoUrl;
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
        if (SharedPrefManager.userExpireDate.isNotEmpty)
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
                    value: remainingDays > 0
                        ? (remainingDays / 365).clamp(0.0, 1.0)
                        : 0.0,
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
                      value: SharedPrefManager.userPathUrl,
                      color: const Color(0xFF3949AB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoTile(
                      icon: Typicons.eye,
                      label: 'بازدید',
                      value: '${SharedPrefManager.userVisit}',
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
                      value: SharedPrefManager.userPhone,
                      color: const Color(0xFFF57C00),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoTile(
                      icon: Typicons.globe,
                      label: 'دامنه',
                      value: hasDomain
                          ? SharedPrefManager.userDomainUrl
                          : 'ثبت نشده',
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
  // 🎨 کارت تیکت‌ها
  // ============================================================
  Widget _buildTicketsSection() {
    final allTypes = ['basic', 'reserve', 'portfolio', 'menu'];
    final userTypes = SharedPrefManager.userPageType;
    final availableTypes = allTypes
        .where((type) => !userTypes.contains(type))
        .toList();

    final statusLabels = {
      'idle': '📌 قابل ثبت',
      'pending': '⏳ در حال بررسی',
      'approved': '✅ تأیید شد',
      'rejected': '❌ رد شد',
      'active': '✅ فعال شد',
    };

    final statusColors = {
      'idle': Colors.grey,
      'pending': Colors.orange,
      'approved': Colors.green,
      'rejected': Colors.red,
      'active': Colors.green,
    };

    final typeLabels = {
      'basic': 'بیسیک (دسترسی کامل)',
      'reserve': 'رزرو (ساعات کاری)',
      'portfolio': 'نمونه کارها',
      'menu': 'منو',
    };

    final typeIcons = {
      'basic': Typicons.box,
      'reserve': Typicons.clock,
      'portfolio': Typicons.briefcase,
      'menu': Typicons.menu,
    };

    final typeColors = {
      'basic': Colors.green,
      'reserve': Colors.orange,
      'portfolio': Colors.purple,
      'menu': Colors.blue,
    };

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
          // هدر جدید
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF57C00), Color(0xFFFFB74D)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Typicons.ticket,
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
                      'درخواست فعال‌سازی',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'مدیریت بخش‌های حساب',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF57C00).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(
                    Typicons.arrows_cw,
                    size: 18,
                    color: Color(0xFFF57C00),
                  ),
                  onPressed: _refreshTicketStates,
                  tooltip: 'بررسی وضعیت',
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                ),
              ),
              if (_tickets.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF57C00), Color(0xFFFFB74D)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_tickets.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // ============================================================
          // بخش اول: درخواست‌های قبلی
          // ============================================================
          if (_tickets.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade700,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'درخواست‌های شما',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1A237E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            ..._tickets.map((ticket) {
              final requestedType = ticket['requested_type']?.toString() ?? '';
              final status = ticket['status']?.toString() ?? 'pending';
              final message = ticket['message']?.toString() ?? 'بدون متن';
              final createdAt = ticket['createdAt']?.toString() ?? '';
              final typeLabel = typeLabels[requestedType] ?? requestedType;
              final typeIcon = typeIcons[requestedType] ?? Typicons.info;
              final typeColor = typeColors[requestedType] ?? Colors.grey;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: status == 'pending'
                      ? Colors.orange.shade50
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        statusColors[status]?.withOpacity(0.3) ??
                        Colors.grey.shade200,
                    width: status == 'pending' ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: Row(
                          children: [
                            Icon(typeIcon, color: typeColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                typeLabel,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                message,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColors[status]?.withOpacity(
                                      0.15,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    statusLabels[status] ?? status,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: statusColors[status],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Typicons.clock,
                                  size: 14,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  createdAt,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('بستن'),
                          ),
                        ],
                      ),
                    );
                  },
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: statusColors[status]?.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(typeIcon, size: 22, color: typeColor),
                  ),
                  title: Text(
                    typeLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusColors[status]?.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabels[status] ?? status,
                        style: TextStyle(
                          fontSize: 11,
                          color: statusColors[status],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    Typicons.right_open,
                    size: 20,
                    color: Colors.grey,
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],

          // ============================================================
          // بخش دوم: بخش‌های قابل درخواست
          // ============================================================
          if (availableTypes.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.orange.shade700,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'بخش‌های قابل درخواست',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1A237E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            ...availableTypes.map((type) {
              final state = _ticketStates[type] ?? 'idle';
              final isLoading = _ticketLoading[type] ?? false;
              final isPending = state == 'pending';
              final isActive = state == 'active' || state == 'approved';
              final isRejected = state == 'rejected';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isPending
                      ? Colors.orange.shade50
                      : isActive
                      ? Colors.green.shade50
                      : isRejected
                      ? Colors.red.shade50
                      : typeColors[type]?.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isPending
                        ? Colors.orange.shade300
                        : isActive
                        ? Colors.green.shade300
                        : isRejected
                        ? Colors.red.shade300
                        : typeColors[type]?.withOpacity(0.2) ??
                              Colors.grey.shade200,
                    width: isPending || isActive || isRejected ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isPending
                          ? Colors.orange.shade100
                          : isActive
                          ? Colors.green.shade100
                          : isRejected
                          ? Colors.red.shade100
                          : typeColors[type]?.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: isLoading
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.orange,
                              ),
                            ),
                          )
                        : Icon(
                            typeIcons[type] ?? Typicons.info,
                            size: 22,
                            color: isPending
                                ? Colors.orange
                                : isActive
                                ? Colors.green
                                : isRejected
                                ? Colors.red
                                : typeColors[type],
                          ),
                  ),
                  title: Text(
                    typeLabels[type] ?? type,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      isPending
                          ? '⏳ در انتظار تأیید ادمین'
                          : isActive
                          ? '✅ فعال شده'
                          : isRejected
                          ? '❌ رد شده - می‌توانید مجدد ثبت کنید'
                          : 'برای ثبت درخواست کلیک کنید',
                      style: TextStyle(
                        fontSize: 12,
                        color: isPending
                            ? Colors.orange
                            : isActive
                            ? Colors.green
                            : isRejected
                            ? Colors.red
                            : Colors.grey,
                      ),
                    ),
                  ),
                  trailing: isPending
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'در انتظار',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : isActive
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'فعال ✅',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : isRejected
                      ? ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () => _createTicket(type),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 2,
                          ),
                          child: const Text(
                            'ثبت مجدد',
                            style: TextStyle(fontSize: 12),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () => _createTicket(type),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: typeColors[type],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 2,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'ثبت درخواست',
                                  style: TextStyle(fontSize: 12),
                                ),
                        ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],

          if (availableTypes.isEmpty && _tickets.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Typicons.check_outline,
                      color: Colors.green.shade700,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'همه بخش‌ها فعال هستند! 🎉',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (_isLoadingTickets)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎯 Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final expireStatus = ExpireDateHelper.getExpireStatus(
      SharedPrefManager.userExpireDate,
    );
    final expireColor = ExpireDateHelper.getExpireColor(
      SharedPrefManager.userExpireDate,
    );
    final formattedDate = ExpireDateHelper.formatShamsiDate(
      SharedPrefManager.userExpireDate,
    );
    final remainingDays = ExpireDateHelper.getRemainingDays(
      SharedPrefManager.userExpireDate,
    );

    final hasDomain = SharedPrefManager.userDomainUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _refreshTicketStates,
        color: const Color(0xFF3949AB),
        child: SingleChildScrollView(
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
                hasDomain: hasDomain,
              ),
              _buildQRCodeSection(),
              _buildTicketsSection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
