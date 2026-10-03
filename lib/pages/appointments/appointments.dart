import 'dart:async';

import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/core/models/appointment_model.dart';
import 'package:adminlinks/data/repositories/appointment_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class AppointmentsScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const AppointmentsScreen({super.key, this.onMenuPressed});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  bool _isLoading = false;

  List<Map<String, dynamic>> _appointments = [];
  int _currentPage = 0;
  int _totalDocuments = 0;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;
  final int _limit = 20;

  static const Color _primaryOrange = Color(0xFFE64A19);
  static const Color _darkOrange = Color(0xFFBF360C);

  @override
  void initState() {
    super.initState();
    _loadAppointments(reset: true);
  }

  // ============================================================
  // 📥 بارگذاری نوبت‌ها
  // ============================================================
  Future<void> _loadAppointments({bool reset = true}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _appointments = [];
        _hasMoreData = true;
        _isLoadingMore = false;
      });
    }

    try {
      final newAppointments = await getIt<AppointmentRepository>()
          .getAppointments(
            profileId: getIt<UserLocalStorage>().userId,
            offset: _currentPage * _limit,
            limit: _limit,
          )
          .then((r) => r.fold((_) => <AppointmentModel>[], (a) => a));

      final total = await getIt<AppointmentRepository>()
          .getAppointmentsCount(getIt<UserLocalStorage>().userId)
          .then((r) => r.fold((_) => 0, (t) => t));

      if (!mounted) return;

      _totalDocuments = total;
      _hasMoreData = (_currentPage * _limit + _limit) < total;

      setState(() {
        if (reset) {
          _appointments = newAppointments.map((a) => a.toMap()).toList();
        } else {
          _appointments.addAll(newAppointments.map((a) => a.toMap()));
        }
        _currentPage++;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      _showErrorSnackbar('خطا در بارگذاری: $e');
    }
  }

  Future<void> _loadMoreAppointments() async {
    if (_isLoadingMore || !_hasMoreData) return;
    setState(() => _isLoadingMore = true);
    await _loadAppointments(reset: false);
  }

  // ============================================================
  // 📅 تبدیل تاریخ
  // ============================================================
  String _formatShamsiDate(String date) {
    if (date.isEmpty) return 'بدون تاریخ';
    try {
      final parts = date.split('-');
      if (parts.length != 3) return date;
      return '${parts[0]}/${parts[1]}/${parts[2]}';
    } catch (e) {
      return date;
    }
  }

  // ============================================================
  // 🎨 رنگ و آیکون وضعیت
  // ============================================================
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'registered':
        return const Color(0xFFF57C00);
      case 'confirmed':
        return const Color(0xFF0288D1);
      case 'completed':
        return const Color(0xFF00897B);
      case 'cancelled':
        return const Color(0xFFE53935);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'registered':
        return Typicons.clock;
      case 'confirmed':
        return Typicons.check_outline;
      case 'completed':
        return Typicons.ok;
      case 'cancelled':
        return Typicons.cancel;
      default:
        return Typicons.clock;
    }
  }

  String _getStatusLabel(String? status) {
    switch (status) {
      case 'registered':
        return 'ثبت شده';
      case 'confirmed':
        return 'تأیید شده';
      case 'completed':
        return 'انجام شده';
      case 'cancelled':
        return 'لغو شده';
      default:
        return 'نامشخص';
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
  // ✏️ ویرایش زمان نوبت
  // ============================================================
  void _showEditTimeDialog(Map<String, dynamic> appointment) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    final TextEditingController startController = TextEditingController(
      text: appointment['appointment_time_start'] ?? '',
    );
    final TextEditingController endController = TextEditingController(
      text: appointment['appointment_time_end'] ?? '',
    );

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
                gradient: LinearGradient(colors: [_primaryOrange, _darkOrange]),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.clock, size: 48, color: Colors.white),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش زمان نوبت',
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
                        TextField(
                          controller: startController,
                          decoration: InputDecoration(
                            labelText: 'ساعت شروع',
                            prefixIcon: const Icon(
                              Typicons.clock,
                              color: _primaryOrange,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            hintText: 'مثال: 09:00',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: endController,
                          decoration: InputDecoration(
                            labelText: 'ساعت پایان',
                            prefixIcon: const Icon(
                              Typicons.clock,
                              color: _primaryOrange,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            hintText: 'مثال: 10:00',
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              final start = startController.text.trim();
                              final end = endController.text.trim();

                              if (start.isEmpty || end.isEmpty) {
                                _showErrorSnackbar(
                                  'لطفاً ساعت شروع و پایان را وارد کنید',
                                );
                                return;
                              }

                              Navigator.of(modalSheetContext).pop();
                              await _updateAppointment(
                                documentId: appointment['id'],
                                startTime: start,
                                endTime: end,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryOrange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 3,
                            ),
                            child: const Text(
                              'ذخیره',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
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

  // ============================================================
  // 💾 به‌روزرسانی زمان
  // ============================================================
  Future<void> _updateAppointment({
    required String documentId,
    required String startTime,
    required String endTime,
  }) async {
    setState(() => _isLoading = true);

    try {
      final success =
          (await getIt<AppointmentRepository>().updateAppointmentTime(
            documentId: documentId,
            startTime: startTime,
            endTime: endTime,
          )).isRight();

      if (!mounted) return;

      if (success) {
        setState(() {
          final index = _appointments.indexWhere(
            (item) => item['id'] == documentId,
          );
          if (index != -1) {
            _appointments[index]['appointment_time_start'] = startTime;
            _appointments[index]['appointment_time_end'] = endTime;
          }
          _isLoading = false;
        });
        _showSuccessSnackbar('زمان نوبت با موفقیت ویرایش شد');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در ویرایش زمان');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorSnackbar('خطا: $e');
    }
  }

  // ============================================================
  // 🗑️ حذف نوبت
  // ============================================================
  Future<void> _deleteAppointmentWithConfirm(String documentId) async {
    final confirm = await WoltModalSheet.show<bool>(
      context: context,
      modalTypeBuilder: (context) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 524) {
          return const WoltBottomSheetType().copyWith(
            showDragHandle: true,
            barrierDismissible: false,
            forceMaxHeight: false,
            shapeBorder: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          );
        } else {
          return const WoltDialogType().copyWith(
            barrierDismissible: false,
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
                  colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.trash, size: 48, color: Colors.white),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'حذف نوبت',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            trailingNavBarWidget: IconButton(
              icon: const Icon(Icons.close, color: Colors.grey),
              onPressed: () => Navigator.of(modalSheetContext).pop(false),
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
                        const Text(
                          'آیا از حذف این نوبت اطمینان دارید؟',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.red.shade200,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Typicons.warning,
                                  color: Colors.red,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'این عملیات قابل بازگشت نیست!',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 15),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'حذف',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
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

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      final success = (await getIt<AppointmentRepository>().deleteAppointment(
        documentId,
      )).isRight();

      if (!mounted) return;

      if (success) {
        setState(() {
          _appointments.removeWhere((item) => item['id'] == documentId);
          _totalDocuments = _totalDocuments > 0 ? _totalDocuments - 1 : 0;
          _isLoading = false;
        });
        _showSuccessSnackbar('نوبت با موفقیت حذف شد');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در حذف نوبت');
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
        'نوبت‌ها',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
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
            onPressed: () => _loadAppointments(reset: true),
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
          : _appointments.isEmpty
          ? _buildEmptyState()
          : _buildAppointmentsList(),
    );
  }

  // ============================================================
  // 🎯 خالی
  // ============================================================
  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: () => _loadAppointments(reset: true),
      color: _primaryOrange,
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
                    color: _primaryOrange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Typicons.calendar,
                    size: 60,
                    color: _primaryOrange,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'هنوز نوبتی ثبت نشده',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'نوبت‌های کاربران اینجا نمایش داده می‌شوند',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📋 لیست نوبت‌ها
  // ============================================================
  Widget _buildAppointmentsList() {
    // آمار
    final statusCounts = <String, int>{};
    for (final a in _appointments) {
      final s = a['status']?.toString() ?? 'registered';
      statusCounts[s] = (statusCounts[s] ?? 0) + 1;
    }

    return RefreshIndicator(
      onRefresh: () => _loadAppointments(reset: true),
      color: _primaryOrange,
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo.metrics.pixels >=
                  scrollInfo.metrics.maxScrollExtent - 100 &&
              !_isLoadingMore &&
              _hasMoreData) {
            _loadMoreAppointments();
          }
          return true;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // 📊 آمار
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Typicons.calendar,
                    label: 'کل نوبت‌ها',
                    value: '$_totalDocuments',
                    color: _primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Typicons.check_outline,
                    label: 'انجام شده',
                    value: '${statusCounts['completed'] ?? 0}',
                    color: const Color(0xFF00897B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Typicons.clock,
                    label: 'ثبت شده',
                    value: '${statusCounts['registered'] ?? 0}',
                    color: const Color(0xFFF57C00),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Typicons.check_outline,
                    label: 'تأیید شده',
                    value: '${statusCounts['confirmed'] ?? 0}',
                    color: const Color(0xFF0288D1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 📋 لیست
            ..._appointments.asMap().entries.map((entry) {
              return _buildAppointmentCard(entry.value, entry.key + 1);
            }),

            // لود بیشتر
            if (_hasMoreData)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
          ],
        ),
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

  Widget _buildAppointmentCard(Map<String, dynamic> item, int index) {
    final date = _formatShamsiDate(item['appointment_date_only'] ?? '');
    final status = item['status']?.toString() ?? 'registered';
    final statusColor = _getStatusColor(status);
    final statusIcon = _getStatusIcon(status);
    final statusLabel = _getStatusLabel(status);
    final fullname = item['user_fullname']?.toString() ?? 'بدون نام';
    final phone = item['user_phone']?.toString() ?? '';
    final startTime = item['appointment_time_start']?.toString() ?? '';
    final endTime = item['appointment_time_end']?.toString() ?? '';

    // حرف اول برای آواتار
    final initial = fullname.isNotEmpty
        ? fullname.trim().substring(0, 1).toUpperCase()
        : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 2),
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
          // هدر
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // آواتار
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [statusColor, statusColor.withOpacity(0.7)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // نام + شماره
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullname,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (phone.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Typicons.phone_outline,
                              size: 11,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                phone,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // بج وضعیت
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 11, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // اطلاعات تاریخ و زمان
          Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F7FB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                // تاریخ
                Expanded(
                  child: _buildInfoPill(
                    icon: Typicons.calendar,
                    label: 'تاریخ',
                    value: date,
                    color: _primaryOrange,
                  ),
                ),
                const SizedBox(width: 8),
                // زمان
                Expanded(
                  child: _buildInfoPill(
                    icon: Typicons.clock,
                    label: 'زمان',
                    value: startTime.isNotEmpty ? '$startTime - $endTime' : '—',
                    color: const Color(0xFF0288D1),
                  ),
                ),
              ],
            ),
          ),

          // دکمه‌های عملیات
          Container(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Typicons.pencil,
                    label: 'ویرایش زمان',
                    color: const Color(0xFF0288D1),
                    onTap: () => _showEditTimeDialog(item),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildActionButton(
                    icon: Typicons.trash,
                    label: 'حذف',
                    color: const Color(0xFFE53935),
                    onTap: () => _deleteAppointmentWithConfirm(item['id']),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPill({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 12, color: color),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
