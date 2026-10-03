import 'dart:async';

import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/core/models/working_hour_model.dart';
import 'package:adminlinks/data/repositories/working_hours_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class WorkingHoursScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const WorkingHoursScreen({super.key, this.onMenuPressed});

  @override
  State<WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _WorkingHoursScreenState extends State<WorkingHoursScreen> {
  bool _isLoading = false;
  bool _isInitializing = false;
  bool _hasShownDeleteDialog = false;

  List<Map<String, dynamic>> _workingHours = [];

  static const Color _primaryBlue = Color(0xFF0288D1);
  static const Color _darkBlue = Color(0xFF01579B);

  final Map<String, String> _days = {
    '1': 'شنبه',
    '2': 'یک‌شنبه',
    '3': 'دوشنبه',
    '4': 'سه‌شنبه',
    '5': 'چهارشنبه',
    '6': 'پنج‌شنبه',
    '7': 'جمعه',
  };

  final List<int> _slotDurationOptions = [
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
    70,
    80,
    90,
    100,
    110,
    120,
  ];
  final List<int> _breakDurationOptions = [
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
    70,
    80,
    90,
    100,
    110,
    120,
  ];
  final List<int> _slotGapOptions = [
    0,
    5,
    10,
    15,
    20,
    25,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
  ];
  final List<int> _breakAfterSlotsOptions = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  @override
  void initState() {
    super.initState();
    _checkAndLoadData();
  }

  bool _hasDuplicateDays() {
    final Set<String> days = {};
    for (final hour in _workingHours) {
      final dayKey = hour['day_of_week']?.toString() ?? '';
      if (dayKey.isNotEmpty) {
        if (days.contains(dayKey)) return true;
        days.add(dayKey);
      }
    }
    return false;
  }

  Future<void> _checkAndLoadData() async {
    setState(() => _isLoading = true);

    try {
      final hours = await getIt<WorkingHourRepository>()
          .getWorkingHours(getIt<UserLocalStorage>().userId)
          .then((r) => r.fold((_) => <WorkingHourModel>[], (h) => h));

      if (!mounted) return;

      if (hours.isEmpty) {
        setState(() {
          _workingHours = [];
          _isLoading = false;
          _isInitializing = false;
          _hasShownDeleteDialog = false;
        });
      } else {
        await _loadData();
        if (_hasDuplicateDays() && !_hasShownDeleteDialog) {
          _showDeleteDuplicateDaysDialog();
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
      _showErrorSnackbar('خطا در بررسی داده‌ها: $e');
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
  // 🗑️ حذف روزهای تکراری
  // ============================================================
  Future<void> _showDeleteDuplicateDaysDialog() async {
    if (_hasShownDeleteDialog) return;

    final Map<String, List<Map<String, dynamic>>> groupedDays = {};
    for (final hour in _workingHours) {
      final dayKey = hour['day_of_week']?.toString() ?? '';
      if (dayKey.isNotEmpty) {
        groupedDays.putIfAbsent(dayKey, () => []).add(hour);
      }
    }

    final List<String> duplicateDays = [];
    for (final entry in groupedDays.entries) {
      if (entry.value.length > 1) {
        duplicateDays.add(_days[entry.key] ?? entry.key);
      }
    }

    if (duplicateDays.isEmpty) {
      _hasShownDeleteDialog = true;
      return;
    }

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
                  colors: [Color(0xFFF57C00), Color(0xFFE65100)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.warning, size: 48, color: Colors.white),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'روزهای تکراری!',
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
                          'روزهای تکراری زیر در ساعات کاری شما وجود دارد:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...duplicateDays.map(
                          (day) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Typicons.cancel_circled,
                                      color: Colors.red,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    day,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Typicons.info,
                                color: Colors.blue,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'با حذف، فقط یک نسخه از هر روز باقی می‌ماند.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w500,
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
                                  'حذف تکراری‌ها',
                                  style: TextStyle(fontSize: 15),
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
      int deletedCount = 0;
      final Set<String> keptDays = {};
      final List<String> idsToDelete = [];

      final sortedHours = List<Map<String, dynamic>>.from(_workingHours)
        ..sort(
          (a, b) =>
              (a['day_of_week'] ?? '0').compareTo(b['day_of_week'] ?? '0'),
        );

      for (final hour in sortedHours) {
        final dayKey = hour['day_of_week']?.toString() ?? '';
        if (keptDays.contains(dayKey)) {
          idsToDelete.add(hour['id']);
        } else {
          keptDays.add(dayKey);
        }
      }

      for (final id in idsToDelete) {
        final success = (await getIt<WorkingHourRepository>().deleteWorkingHour(
          id,
        )).isRight();
        if (success) deletedCount++;
      }

      final Set<String> keptDaySet = {};
      final List<Map<String, dynamic>> newWorkingHours = [];

      for (final hour in _workingHours) {
        final dayKey = hour['day_of_week']?.toString() ?? '';
        if (!keptDaySet.contains(dayKey)) {
          keptDaySet.add(dayKey);
          newWorkingHours.add(hour);
        }
      }

      if (!mounted) return;
      setState(() {
        _workingHours = newWorkingHours;
        _hasShownDeleteDialog = true;
        _isLoading = false;
      });

      _showSuccessSnackbar('$deletedCount روز تکراری حذف شد');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasShownDeleteDialog = false;
      });
      _showErrorSnackbar('خطا در حذف: $e');
    }
  }

  // ============================================================
  // 🚀 فعال‌سازی اولیه
  // ============================================================
  Future<void> _initializeWorkingHours() async {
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
                gradient: LinearGradient(colors: [_primaryBlue, _darkBlue]),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(
                child: Icon(Typicons.clock, size: 48, color: Colors.white),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'فعال‌سازی ساعات کاری',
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
                          'با فعال‌سازی، تنظیمات پیش‌فرض برای ۷ روز هفته ایجاد می‌شود.',
                          style: TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _primaryBlue.withOpacity(0.08),
                                _primaryBlue.withOpacity(0.04),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _primaryBlue.withOpacity(0.2),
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
                                    color: _primaryBlue,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'تنظیمات پیش‌فرض',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: _darkBlue,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _buildDefaultRow('ساعت شروع', '09:00'),
                              _buildDefaultRow('ساعت پایان', '17:00'),
                              _buildDefaultRow(
                                'استراحت ناهار',
                                '13:00 - 14:00',
                              ),
                              _buildDefaultRow('مدت هر نوبت', '۳۰ دقیقه'),
                              _buildDefaultRow('فاصله بین نوبت‌ها', '۱۰ دقیقه'),
                              _buildDefaultRow(
                                'استراحت بعد از ۴ نوبت',
                                '۳۰ دقیقه',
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
                                  backgroundColor: _primaryBlue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'فعال‌سازی',
                                  style: TextStyle(fontSize: 15),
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

    setState(() {
      _isInitializing = true;
      _isLoading = true;
    });

    try {
      for (int i = 1; i <= 7; i++) {
        await getIt<WorkingHourRepository>().createWorkingHour(
          profileId: getIt<UserLocalStorage>().userId,
          dayOfWeek: i,
          startTime: '09:00',
          endTime: '17:00',
          isActive: 1,
          lunchBreak: '13:00-14:00',
          breakDuration: 30,
          slotDuration: 30,
          slotGap: 10,
          breakAfterSlots: 4,
        );
      }

      await _loadData();
      _hasShownDeleteDialog = true;

      if (mounted) {
        setState(() {
          _isInitializing = false;
          _isLoading = false;
        });
      }

      _showSuccessSnackbar('ساعات کاری با موفقیت فعال شد');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializing = false;
        _isLoading = false;
      });
      _showErrorSnackbar('خطا در فعال‌سازی: $e');
    }
  }

  Widget _buildDefaultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: _primaryBlue,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _darkBlue,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 📥 بارگذاری
  // ============================================================
  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      await _loadWorkingHours();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
      _showErrorSnackbar('خطا در بارگذاری: $e');
    }
  }

  Future<void> _loadWorkingHours() async {
    final hours = await getIt<WorkingHourRepository>()
        .getWorkingHours(getIt<UserLocalStorage>().userId)
        .then((r) => r.fold((_) => <WorkingHourModel>[], (h) => h));

    if (hours.isEmpty) {
      if (!mounted) return;
      setState(() => _workingHours = []);
      return;
    }

    final mapped = hours.map((h) => h.toMap()).toList();
    mapped.sort(
      (a, b) => (a['day_of_week'] ?? '0').compareTo(b['day_of_week'] ?? '0'),
    );
    if (!mounted) return;
    setState(() => _workingHours = mapped);
  }

  // ============================================================
  // ✏️ ویرایش
  // ============================================================
  void _showEditBottomSheet(Map<String, dynamic> hour) {
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    final dayKey = hour['day_of_week']?.toString() ?? '1';
    final dayName = _days[dayKey] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _EditWorkingHourSheet(
          hour: hour,
          dayName: dayName,
          slotDurationOptions: _slotDurationOptions,
          breakDurationOptions: _breakDurationOptions,
          slotGapOptions: _slotGapOptions,
          breakAfterSlotsOptions: _breakAfterSlotsOptions,
          onSave: (result) async {
            await _updateWorkingHour(
              documentId: hour['id'],
              startTime: result.startTime,
              endTime: result.endTime,
              isActive: result.isActive,
              lunchBreak: result.lunchBreak,
              breakDuration: result.breakDuration,
              slotDuration: result.slotDuration,
              slotGap: result.slotGap,
              breakAfterSlots: result.breakAfterSlots,
            );
          },
          onValidationError: (msg) => _showErrorSnackbar(msg),
        );
      },
    );
  }

  Future<void> _updateWorkingHour({
    required String documentId,
    required String startTime,
    required String endTime,
    required bool isActive,
    required String lunchBreak,
    required int breakDuration,
    required int slotDuration,
    required int slotGap,
    required int breakAfterSlots,
  }) async {
    setState(() => _isLoading = true);

    try {
      final success = (await getIt<WorkingHourRepository>().updateWorkingHour(
        documentId: documentId,
        startTime: startTime,
        endTime: endTime,
        isActive: isActive ? 1 : 0,
        lunchBreak: lunchBreak,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      )).isRight();

      if (!mounted) return;

      if (success) {
        setState(() {
          final index = _workingHours.indexWhere((h) => h['id'] == documentId);
          if (index != -1) {
            _workingHours[index]['start_time'] = startTime;
            _workingHours[index]['end_time'] = endTime;
            _workingHours[index]['is_active'] = isActive ? 1 : 0;
            _workingHours[index]['lunch_break'] = lunchBreak;
            _workingHours[index]['break_duration'] = breakDuration;
            _workingHours[index]['slot_duration'] = slotDuration;
            _workingHours[index]['slot_gap'] = slotGap;
            _workingHours[index]['break_after_slots'] = breakAfterSlots;
          }
          _isLoading = false;
        });
        _showSuccessSnackbar('ساعات کاری با موفقیت به‌روزرسانی شد');
      } else {
        setState(() => _isLoading = false);
        _showErrorSnackbar('خطا در به‌روزرسانی');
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
        'ساعات کاری',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryBlue, _darkBlue],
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
            onPressed: () async {
              _hasShownDeleteDialog = false;
              await _loadData();
              if (_hasDuplicateDays()) {
                _showDeleteDuplicateDaysDialog();
              } else {
                _showSuccessSnackbar('همه روزها سالم هستند');
              }
            },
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
          : _workingHours.isEmpty
          ? _buildEmptyState()
          : _buildWorkingHoursList(),
      floatingActionButton: _workingHours.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () async {
                _hasShownDeleteDialog = false;
                await _loadData();
                if (_hasDuplicateDays()) {
                  _showDeleteDuplicateDaysDialog();
                } else {
                  _showSuccessSnackbar('همه روزها سالم هستند');
                }
              },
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
                    colors: [_primaryBlue, _darkBlue],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryBlue.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Typicons.arrows_cw, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'بررسی روزها',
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
  // 🎯 Empty State (فعال‌سازی)
  // ============================================================
  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: _primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Typicons.clock, size: 60, color: _primaryBlue),
            ),
            const SizedBox(height: 20),
            const Text(
              'ساعات کاری تنظیم نشده',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'برای شروع، ساعات کاری خود را فعال کن',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _primaryBlue.withOpacity(0.08),
                    _primaryBlue.withOpacity(0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _primaryBlue.withOpacity(0.2),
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
                        color: _primaryBlue,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'تنظیمات پیش‌فرض',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _darkBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildDefaultRow('۷ روز هفته', 'شنبه تا جمعه'),
                  _buildDefaultRow('ساعت کاری', '09:00 تا 17:00'),
                  _buildDefaultRow('هر نوبت', '۳۰ دقیقه'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 220,
              height: 56,
              child: ElevatedButton(
                onPressed: _isInitializing ? null : _initializeWorkingHours,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                ),
                child: _isInitializing
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Typicons.play, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'فعال‌سازی',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 📋 لیست ساعات کاری
  // ============================================================
  Widget _buildWorkingHoursList() {
    final activeCount = _workingHours
        .where((h) => (h['is_active'] ?? 1) == 1)
        .length;
    final inactiveCount = _workingHours.length - activeCount;

    return RefreshIndicator(
      onRefresh: () async {
        _hasShownDeleteDialog = false;
        await _loadData();
      },
      color: _primaryBlue,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // 📊 آمار
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Typicons.check_outline,
                  label: 'روزهای فعال',
                  value: '$activeCount',
                  color: const Color(0xFF00897B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Typicons.cancel,
                  label: 'تعطیل',
                  value: '$inactiveCount',
                  color: const Color(0xFFE53935),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 📋 لیست
          ..._workingHours.map((hour) => _buildWorkingHourCard(hour)),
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

  Widget _buildWorkingHourCard(Map<String, dynamic> hour) {
    final dayKey = hour['day_of_week']?.toString() ?? '0';
    final dayName = _days[dayKey] ?? '';
    final isActive = (hour['is_active'] ?? 1) == 1;

    final startTime = hour['start_time'] ?? '09:00';
    final endTime = hour['end_time'] ?? '17:00';
    final slotDuration = hour['slot_duration'] ?? 0;
    final slotGap = hour['slot_gap'] ?? 0;
    final breakDuration = hour['break_duration'] ?? 0;
    final breakAfterSlots = hour['break_after_slots'] ?? 0;

    return Container(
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
          // هدر
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // دایره حرف روز
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isActive
                          ? [_primaryBlue, _darkBlue]
                          : [Colors.grey.shade400, Colors.grey.shade600],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    dayName.isNotEmpty ? dayName.substring(0, 1) : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // اطلاعات
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            dayName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Text(
                                'تعطیل',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red.shade700,
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: Colors.green.shade200,
                                ),
                              ),
                              child: Text(
                                'فعال',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (isActive)
                        Row(
                          children: [
                            const Icon(
                              Typicons.clock,
                              size: 12,
                              color: Color(0xFF0288D1),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$startTime - $endTime',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A237E),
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
                    onTap: () => _showEditBottomSheet(hour),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Typicons.pencil,
                        color: _primaryBlue,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // اطلاعات تکمیلی
          if (isActive)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoPill(
                            icon: Typicons.clock,
                            label: 'نوبت',
                            value: '$slotDuration د',
                            color: const Color(0xFF0288D1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildInfoPill(
                            icon: Typicons.arrows_cw_outline,
                            label: 'فاصله',
                            value: '$slotGap د',
                            color: const Color(0xFF7B1FA2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoPill(
                            icon: Typicons.coffee,
                            label: 'استراحت',
                            value: '$breakDuration د',
                            color: const Color(0xFFF57C00),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildInfoPill(
                            icon: Typicons.loop,
                            label: 'بعد از',
                            value: '$breakAfterSlots ن',
                            color: const Color(0xFF00897B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditWorkingHourResult {
  final String startTime;
  final String endTime;
  final bool isActive;
  final String lunchBreak;
  final int breakDuration;
  final int slotDuration;
  final int slotGap;
  final int breakAfterSlots;

  _EditWorkingHourResult({
    required this.startTime,
    required this.endTime,
    required this.isActive,
    required this.lunchBreak,
    required this.breakDuration,
    required this.slotDuration,
    required this.slotGap,
    required this.breakAfterSlots,
  });
}

class _EditWorkingHourSheet extends StatefulWidget {
  final Map<String, dynamic> hour;
  final String dayName;
  final List<int> slotDurationOptions;
  final List<int> breakDurationOptions;
  final List<int> slotGapOptions;
  final List<int> breakAfterSlotsOptions;
  final void Function(_EditWorkingHourResult result) onSave;
  final void Function(String message) onValidationError;

  const _EditWorkingHourSheet({
    required this.hour,
    required this.dayName,
    required this.slotDurationOptions,
    required this.breakDurationOptions,
    required this.slotGapOptions,
    required this.breakAfterSlotsOptions,
    required this.onSave,
    required this.onValidationError,
  });

  @override
  State<_EditWorkingHourSheet> createState() => _EditWorkingHourSheetState();
}

class _EditWorkingHourSheetState extends State<_EditWorkingHourSheet> {
  late final TextEditingController startController;
  late final TextEditingController endController;
  late final TextEditingController lunchBreakController;
  late final TextEditingController slotDurationController;
  late final TextEditingController breakDurationController;
  late final TextEditingController slotGapController;
  late final TextEditingController breakAfterSlotsController;

  late bool isActive;
  late int slotDuration;
  late int breakDuration;
  late int slotGap;
  late int breakAfterSlots;

  @override
  void initState() {
    super.initState();
    final hour = widget.hour;

    startController = TextEditingController(
      text: hour['start_time'] ?? '09:00',
    );
    endController = TextEditingController(text: hour['end_time'] ?? '17:00');
    lunchBreakController = TextEditingController(
      text: hour['lunch_break'] ?? '13:00-14:00',
    );

    isActive = (hour['is_active'] ?? 1) == 1;
    slotDuration = hour['slot_duration'] ?? 30;
    breakDuration = hour['break_duration'] ?? 30;
    slotGap = hour['slot_gap'] ?? 10;
    breakAfterSlots = hour['break_after_slots'] ?? 4;

    slotDurationController = TextEditingController(
      text: slotDuration.toString(),
    );
    breakDurationController = TextEditingController(
      text: breakDuration.toString(),
    );
    slotGapController = TextEditingController(text: slotGap.toString());
    breakAfterSlotsController = TextEditingController(
      text: breakAfterSlots.toString(),
    );
  }

  @override
  void dispose() {
    startController.dispose();
    endController.dispose();
    lunchBreakController.dispose();
    slotDurationController.dispose();
    breakDurationController.dispose();
    slotGapController.dispose();
    breakAfterSlotsController.dispose();
    super.dispose();
  }

  void _onSavePressed() {
    final start = startController.text.trim();
    final end = endController.text.trim();
    final lunch = lunchBreakController.text.trim();

    if (start.isEmpty || end.isEmpty) {
      widget.onValidationError('لطفاً ساعت شروع و پایان را وارد کنید');
      return;
    }

    Navigator.pop(context);
    widget.onSave(
      _EditWorkingHourResult(
        startTime: start,
        endTime: end,
        isActive: isActive,
        lunchBreak: lunch,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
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
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: const Center(
                    child: Icon(Typicons.clock, size: 48, color: Colors.blue),
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'تنظیم ساعات کاری ${widget.dayName}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                SwitchListTile(
                  title: const Text('وضعیت روز'),
                  subtitle: Text(isActive ? 'فعال ✅' : 'تعطیل ❌'),
                  value: isActive,
                  onChanged: (value) => setState(() => isActive = value),
                  secondary: Icon(
                    isActive ? Typicons.check_outline : Typicons.cancel,
                    color: isActive ? Colors.green : Colors.red,
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),

                const Text(
                  'ساعت کاری روز',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Flexible(
                      child: _buildTimeField(
                        controller: startController,
                        label: 'ساعت شروع',
                        icon: Typicons.play,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: _buildTimeField(
                        controller: endController,
                        label: 'ساعت پایان',
                        icon: Typicons.stop,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text(
                  'استراحت ناهار',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lunchBreakController,
                  decoration: const InputDecoration(
                    labelText: 'زمان استراحت',
                    prefixIcon: Icon(Typicons.coffee, color: Colors.orange),
                    border: OutlineInputBorder(),
                    hintText: '13:00-14:00',
                  ),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: slotDurationController,
                  value: slotDuration,
                  options: widget.slotDurationOptions,
                  label: '⏱️ مدت هر نوبت (مدت زمان هر مشتری)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => slotDuration = v ?? 30),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: breakDurationController,
                  value: breakDuration,
                  options: widget.breakDurationOptions,
                  label: '☕ مدت هر استراحت (زمان استراحت بعد هر سرویس)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => breakDuration = v ?? 30),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: slotGapController,
                  value: slotGap,
                  options: widget.slotGapOptions,
                  label: '⏳ فاصله بین نوبت‌ها (زمان آماده‌سازی سرویس بعدی)',
                  unit: 'دقیقه',
                  onChanged: (v) => setState(() => slotGap = v ?? 10),
                ),
                const SizedBox(height: 16),

                _buildDropdownField(
                  controller: breakAfterSlotsController,
                  value: breakAfterSlots,
                  options: widget.breakAfterSlotsOptions,
                  label: '🔄 بعد از نوبت چندم استراحت میکنی؟',
                  unit: 'سرویس بعد',
                  onChanged: (v) => setState(() => breakAfterSlots = v ?? 4),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _onSavePressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'ذخیره تغییرات',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // یک تابع مشترک برای هر دو نوع دراپ‌داون (slot/break/gap/afterSlots)
  Widget _buildDropdownField({
    required TextEditingController controller,
    required int value,
    required List<int> options,
    required String label,
    required String unit,
    required Function(int?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'مقدار را وارد کنید',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixText: unit,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onChanged: (text) {
                  final intValue = int.tryParse(text);
                  if (intValue != null) onChanged(intValue);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                value: options.contains(value) ? value : null,
                hint: const Text('انتخاب'),
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                items: options
                    .map(
                      (o) => DropdownMenuItem(
                        value: o,
                        child: Text(
                          '$o $unit',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (selected) {
                  if (selected != null) {
                    controller.text = selected.toString();
                    onChanged(selected);
                  }
                },
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'مقدار فعلی: $value $unit',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: color),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        hintText: '09:00',
        suffixIcon: IconButton(
          icon: Icon(Typicons.clock, color: color),
          onPressed: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
              builder: (context, child) => Theme(
                data: ThemeData.light().copyWith(
                  colorScheme: ColorScheme.light(primary: color),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              final h = picked.hour.toString().padLeft(2, '0');
              final m = picked.minute.toString().padLeft(2, '0');
              controller.text = '$h:$m';
            }
          },
        ),
      ),
    );
  }
}
