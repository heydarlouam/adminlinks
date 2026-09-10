import 'package:adminlinks/api_bucket.dart';
import 'package:adminlinks/auth.dart';
import 'package:adminlinks/client.dart';
import 'package:adminlinks/http.dart';
import 'package:adminlinks/profiles.dart';
import 'package:adminlinks/seo_profiles.dart';
import 'package:adminlinks/tickets.dart';
import 'package:adminlinks/user.dart';

import 'package:flutter/material.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:heic_to_png_jpg/heic_to_png_jpg.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:html' as html;
import 'dart:convert';
import 'dart:typed_data';
import 'dart:convert' as convert;
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import 'package:adminlinks/profile_categories.dart';
import 'package:adminlinks/category_items.dart';

import 'package:url_launcher/url_launcher.dart';



import 'package:adminlinks/appointments.dart';
import 'package:adminlinks/working_hours.dart';


// main_screen.dart
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  // ============================================================
  // 📋 لیست تمام صفحات با عنوان‌هایشان
  // ============================================================
  final List<Map<String, dynamic>> _pages = [
    {'widget': const DashboardScreen(), 'title': 'داشبورد'},
    {'widget': const ProfileScreen(), 'title': 'پروفایل'},
    {'widget': const LinksScreen(), 'title': 'لینک‌ها'},
    {'widget': const BankCardsScreen(), 'title': 'کارت‌های بانکی'},
    {'widget': const MenuScreen(), 'title': 'منو'},
    {'widget': const PortfolioScreen(), 'title': 'نمونه کار'},
    {'widget': const WorkingHoursScreen(), 'title': 'ساعات کاری'},
    {'widget': const AppointmentsScreen(), 'title': 'نوبت‌ها'},
    {'widget': const ApiBucketScreen(), 'title': 'تنظیمات Arvan'},
    {'widget': const SeoProfileScreen(), 'title': 'سئو پروفایل'},
  ];

  // ============================================================
  // 📋 آیتم‌های منوی Drawer
  // ============================================================
  final List<Map<String, dynamic>> _drawerItems = [
    {'icon': Typicons.box, 'label': 'داشبورد', 'index': 0},
    {'icon': Typicons.user, 'label': 'پروفایل', 'index': 1},
    {'icon': Typicons.link, 'label': 'لینک‌ها', 'index': 2},
    {'icon': Typicons.credit_card, 'label': 'کارت‌های بانکی', 'index': 3},
    {'icon': Typicons.menu, 'label': 'منو', 'index': 4},
    {'icon': Typicons.briefcase, 'label': 'نمونه کار', 'index': 5},
    {'icon': Typicons.clock, 'label': 'ساعات کاری', 'index': 6},
    {'icon': Typicons.calendar, 'label': 'نوبت‌ها', 'index': 7},
    {'icon': Typicons.cloud, 'label': 'تنظیمات Arvan', 'index': 8},
    {'icon': Typicons.flow_parallel, 'label': 'سئو پروفایل', 'index': 9},
  ];

  // ============================================================
  // 🚪 خروج از حساب
  // ============================================================
  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
    }
  }

  // ============================================================
  // 📂 ساخت Drawer (سمت راست)
  // ============================================================
  Widget _buildDrawer() {
    final hasLogo = SharedPrefManager.userLogoUrl.isNotEmpty;

    return Drawer(
      elevation: 16,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          bottomLeft: Radius.circular(16),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ===== Header با عکس پروفایل =====
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade700, Colors.blue.shade500],
                ),
              ),
              child: Column(

                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: hasLogo
                          ? Image.network(
                        SharedPrefManager.userLogoUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildAvatarPlaceholder();
                        },
                      )
                          : _buildAvatarPlaceholder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    SharedPrefManager.userFullName.isNotEmpty
                        ? SharedPrefManager.userFullName
                        : 'کاربر',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    SharedPrefManager.userPathUrl.isNotEmpty
                        ? '@${SharedPrefManager.userPathUrl}'
                        : '',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // ===== آیتم‌های منو =====
            ..._drawerItems.map(
                  (item) => ListTile(
                leading: Icon(
                  item['icon'],
                  color: _selectedIndex == item['index']
                      ? Colors.blue.shade700
                      : Colors.grey.shade700,
                ),
                title: Text(
                  item['label'],
                  style: TextStyle(
                    fontWeight: _selectedIndex == item['index']
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: _selectedIndex == item['index']
                        ? Colors.blue.shade700
                        : Colors.grey.shade800,
                  ),
                ),
                trailing: _selectedIndex == item['index']
                    ? Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedIndex = item['index'];
                  });
                },
              ),
            ),

            const Divider(),

            // ===== خروج =====
            ListTile(
              leading: const Icon(Typicons.power_outline, color: Colors.red),
              title: const Text(
                'خروج از حساب',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              onTap: _logout,
            ),
            // ===== نسخه =====
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'نسخه ۱.۰.۰',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 📝 placeholder برای زمانی که عکس وجود ندارد
  // ============================================================
  Widget _buildAvatarPlaceholder() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.blue.shade100,
      child: Center(
        child: Text(
          SharedPrefManager.userFullName.isNotEmpty
              ? SharedPrefManager.userFullName[0].toUpperCase()
              : 'U',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 🏗️ Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    // عنوان صفحه فعلی
    final String currentTitle = _pages[_selectedIndex]['title'] as String;

    return Scaffold(
      // ✅ Drawer سمت راست
      endDrawer: _buildDrawer(),
      body: _pages[_selectedIndex]['widget'] as Widget,
      appBar: AppBar(
        title: Text(currentTitle),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        // ✅ دکمه باز کردن منوی سمت راست با Builder
        actions: [
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Typicons.menu),
                onPressed: () {
                  // ✅ اینجا context درست است چون داخل Builder است
                  Scaffold.of(context).openEndDrawer();
                },
                tooltip: 'باز کردن منو',
              );
            },
          ),
        ],
        // leading: IconButton(
        //   icon: const Icon(Typicons.left_open),
        //   onPressed: () {
        //     if (_selectedIndex != 0) {
        //       setState(() {
        //         _selectedIndex = 0;
        //       });
        //     }
        //   },
        //   tooltip: 'صفحه اصلی',
        // ),
      ),
    );
  }
}
class WorkingHoursScreen extends StatefulWidget {
  const WorkingHoursScreen({super.key});

  @override
  State<WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _WorkingHoursScreenState extends State<WorkingHoursScreen> {
  bool _isLoading = false;
  bool _isInitializing = false;
  bool _hasShownDeleteDialog = false;

  // ============================================================
  // متغیرهای ساعات کاری
  // ============================================================
  List<WorkingHours> _workingHours = [];

  final Map<String, String> _days = {
    '1': 'شنبه',
    '2': 'یک‌شنبه',
    '3': 'دوشنبه',
    '4': 'سه‌شنبه',
    '5': 'چهارشنبه',
    '6': 'پنج‌شنبه',
    '7': 'جمعه',
  };

  // ============================================================
  // لیست گزینه‌ها برای هر فیلد
  // ============================================================

  final List<int> _slotDurationOptions = [
    5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60,
    70, 80, 90, 100, 110, 120,
  ];

  final List<int> _breakDurationOptions = [
    5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60,
    70, 80, 90, 100, 110, 120,
  ];

  final List<int> _slotGapOptions = [
    0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60,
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
      final dayKey = hour.dayOfWeek ?? '';
      if (dayKey.isNotEmpty) {
        if (days.contains(dayKey)) {
          return true;
        }
        days.add(dayKey);
      }
    }
    return false;
  }

  // ============================================================
  // 📥 بارگذاری داده‌ها
  // ============================================================
  Future<void> _checkAndLoadData() async {
    print('🔍 _checkAndLoadData: START');
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      final profileId = SharedPrefManager.documentId;

      final hoursResponse = await client.workingHours.list(
        filter: {'profiles_id': profileId},
      );

      print('📊 _checkAndLoadData: hours count = ${hoursResponse.data.length}');

      if (hoursResponse.data.isEmpty) {
        print('📊 _checkAndLoadData: hours is EMPTY');
        setState(() {
          _workingHours = [];
          _isLoading = false;
          _isInitializing = false;
          _hasShownDeleteDialog = false;
        });
      } else {
        print('📊 _checkAndLoadData: loading data...');
        _workingHours = hoursResponse.data;

        print('📊 _checkAndLoadData: _hasShownDeleteDialog = $_hasShownDeleteDialog');
        print('📊 _checkAndLoadData: _hasDuplicateDays() = ${_hasDuplicateDays()}');

        if (_hasDuplicateDays() && !_hasShownDeleteDialog) {
          print('📊 _checkAndLoadData: ✅ calling _showDeleteDuplicateDaysDialog');
          _showDeleteDuplicateDaysDialog();
        } else {
          print('📊 _checkAndLoadData: ❌ NOT calling dialog');
          print('   - hasDuplicate: ${_hasDuplicateDays()}');
          print('   - !_hasShownDeleteDialog: ${!_hasShownDeleteDialog}');
        }

        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ _checkAndLoadData: ERROR = $e');
      setState(() {
        _isLoading = false;
        _isInitializing = false;
      });
      _showSnackbar('خطا', 'خطا در بررسی داده‌ها: $e', isError: true);
    }
    print('🔍 _checkAndLoadData: END');
  }

// ============================================================
// 🗑️ حذف روزهای تکراری
// ============================================================
  Future<void> _showDeleteDuplicateDaysDialog() async {
    print('🔍 _showDeleteDuplicateDaysDialog: START');
    print('   _hasShownDeleteDialog = $_hasShownDeleteDialog');

    if (_hasShownDeleteDialog) {
      print('🔍 _showDeleteDuplicateDaysDialog: ❌ ALREADY DELETED, RETURN');
      return;
    }

    final Map<String, List<WorkingHours>> groupedDays = {};
    for (final hour in _workingHours) {
      final dayKey = hour.dayOfWeek ?? '';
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

    print('   duplicateDays = $duplicateDays');

    if (duplicateDays.isEmpty) {
      print('🔍 _showDeleteDuplicateDaysDialog: ✅ NO DUPLICATES, setting true');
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.warning, size: 48, color: Colors.orange),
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
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Typicons.cancel_circled,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    day,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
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
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(Typicons.info, color: Colors.blue, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '💡 با حذف، فقط یک نسخه از هر روز باقی می‌ماند.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Typicons.warning,
                                color: Colors.red,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '⚠️ آیا مایل به حذف روزهای تکراری هستید؟',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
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
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  foregroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 16),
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
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'حذف تکراری‌ها',
                                  style: TextStyle(fontSize: 16),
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

    print('🔍 _showDeleteDuplicateDaysDialog: confirm = $confirm');

    if (confirm != true) {
      print('🔍 _showDeleteDuplicateDaysDialog: ❌ USER CANCELLED');
      return;
    }

    print('🔍 _showDeleteDuplicateDaysDialog: ✅ USER CONFIRMED, deleting...');
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      int deletedCount = 0;
      final Set<String> keptDays = {};
      final List<String> idsToDelete = [];

      final sortedHours = List<WorkingHours>.from(_workingHours)
        ..sort(
              (a, b) => (a.dayOfWeek ?? '0').compareTo(b.dayOfWeek ?? '0'),
        );

      for (final hour in sortedHours) {
        final dayKey = hour.dayOfWeek ?? '';
        if (keptDays.contains(dayKey)) {
          idsToDelete.add(hour.id);
        } else {
          keptDays.add(dayKey);
        }
      }

      print('🔍 _showDeleteDuplicateDaysDialog: idsToDelete = $idsToDelete');

      for (final id in idsToDelete) {
        try {
          await client.workingHours.delete(id);
          deletedCount++;
        } catch (e) {
          print('⚠️ Error deleting working hour $id: $e');
        }
      }

      print('🔍 _showDeleteDuplicateDaysDialog: deletedCount = $deletedCount');

      final Set<String> keptDaySet = {};
      final List<WorkingHours> newWorkingHours = [];

      for (final hour in _workingHours) {
        final dayKey = hour.dayOfWeek ?? '';
        if (!keptDaySet.contains(dayKey)) {
          keptDaySet.add(dayKey);
          newWorkingHours.add(hour);
        }
      }

      setState(() {
        _workingHours = newWorkingHours;
        _hasShownDeleteDialog = true;
        _isLoading = false;
      });

      print(
        '🔍 _showDeleteDuplicateDaysDialog: ✅ DELETION COMPLETE, _hasShownDeleteDialog = $_hasShownDeleteDialog',
      );
      print(
        '🔍 _showDeleteDuplicateDaysDialog: NEW _workingHours length = ${_workingHours.length}',
      );

      // ✅ دیالوگ موفقیت
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('✅ حذف کامل شد!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تعداد $deletedCount روز تکراری حذف شد.',
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Typicons.info, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '💡 اکنون هر روز فقط یک بار در لیست ساعات کاری شما وجود دارد.',
                        style: TextStyle(fontSize: 13, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Typicons.calendar, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '📋 تعداد کل روزهای باقی‌مانده: ${_workingHours.length} روز',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('متوجه شدم'),
            ),
          ],
        ),
      );

      _showSnackbar('موفقیت', '✅ $deletedCount روز تکراری حذف شد');
    } catch (e) {
      print('❌ _showDeleteDuplicateDaysDialog: ERROR = $e');
      setState(() {
        _isLoading = false;
        _hasShownDeleteDialog = false;
      });

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('❌ خطا در حذف'),
          content: Text('خطا در حذف روزهای تکراری:\n$e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('متوجه شدم'),
            ),
          ],
        ),
      );

      _showSnackbar('خطا', '❌ خطا در حذف: $e', isError: true);
    }
    print('🔍 _showDeleteDuplicateDaysDialog: END');
  }

  // ============================================================
// 🚀 فعال‌سازی ساعات کاری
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
                          'با فعال‌سازی ساعات کاری، تنظیمات پیش‌فرض برای ۷ روز هفته ایجاد می‌شود.',
                          style: TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '📋 تنظیمات پیش‌فرض:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text('• ساعت شروع: 09:00'),
                              Text('• ساعت پایان: 17:00'),
                              Text('• استراحت ناهار: 13:00-14:00'),
                              Text('• مدت هر نوبت: ۳۰ دقیقه'),
                              Text('• فاصله بین نوبت‌ها: ۱۰ دقیقه'),
                              Text('• استراحت بعد از ۴ نوبت: ۳۰ دقیقه'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  foregroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'فعال‌سازی',
                                  style: TextStyle(fontSize: 16),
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
      final client = TmlinksClient();
      final profileId = SharedPrefManager.documentId;

      for (int i = 1; i <= 7; i++) {
        await client.workingHours.create(
          WorkingHoursInput(
            dayOfWeek: i.toString(),
            startTime: '09:00',
            endTime: '17:00',
            isActive: 1.0,
            lunchBreak: '13:00-14:00',
            breakDuration: 30.0,
            slotDuration: 30.0,
            slotGap: 10.0,
            breakAfterSlots: 4.0,
            profilesId: profileId,
          ),
        );
      }

      await _checkAndLoadData();
      _hasShownDeleteDialog = true;

      // ✅ دیالوگ موفقیت
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('✅ فعال‌سازی کامل شد!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ساعات کاری شما با موفقیت فعال شد.',
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📋 تنظیمات زیر برای ۷ روز هفته ایجاد شد:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('✅ ساعت کاری: 09:00 تا 17:00'),
                    Text('✅ استراحت ناهار: 13:00-14:00'),
                    Text('✅ هر نوبت: ۳۰ دقیقه'),
                    Text('✅ فاصله بین نوبت‌ها: ۱۰ دقیقه'),
                    Text('✅ استراحت بعد از ۴ نوبت: ۳۰ دقیقه'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Typicons.info, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '💡 می‌توانید هر روز را به‌صورت جداگانه ویرایش کنید.',
                        style: TextStyle(fontSize: 13, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _isInitializing = false;
                  _isLoading = false;
                });
              },
              child: const Text('متوجه شدم'),
            ),
          ],
        ),
      );

      _showSnackbar('موفقیت', '✅ ساعات کاری با موفقیت فعال شد');
    } catch (e) {
      setState(() {
        _isInitializing = false;
        _isLoading = false;
      });

      // ✅ دیالوگ خطا
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('❌ خطا در فعال‌سازی'),
          content: Text('خطا در فعال‌سازی ساعات کاری:\n$e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('متوجه شدم'),
            ),
          ],
        ),
      );

      _showSnackbar('خطا', '❌ خطا در فعال‌سازی: $e', isError: true);
    }
  }
  // ============================================================
  // 📝 ویرایش ساعات کاری
  // ============================================================
  void _showEditBottomSheet(WorkingHours hour) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _EditWorkingHourSheet(
          hour: hour,
          dayName: _days[hour.dayOfWeek ?? ''] ?? '',
          slotDurationOptions: _slotDurationOptions,
          breakDurationOptions: _breakDurationOptions,
          slotGapOptions: _slotGapOptions,
          breakAfterSlotsOptions: _breakAfterSlotsOptions,
          onSave: (result) async {
            await _updateWorkingHour(
              documentId: hour.id,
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
          onValidationError: (msg) => _showSnackbar('خطا', msg, isError: true),
        );
      },
    );
  }

  // ============================================================
  // 📝 به‌روزرسانی ساعات کاری
  // ============================================================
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
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.workingHours.update(
        documentId,
        WorkingHoursInput(
          startTime: startTime,
          endTime: endTime,
          isActive: isActive ? 1.0 : 0.0,
          lunchBreak: lunchBreak,
          breakDuration: breakDuration.toDouble(),
          slotDuration: slotDuration.toDouble(),
          slotGap: slotGap.toDouble(),
          breakAfterSlots: breakAfterSlots.toDouble(),
        ),
      );

      setState(() {
        final index = _workingHours.indexWhere((h) => h.id == documentId);
        if (index != -1) {
          final updated = _workingHours[index];
          _workingHours[index] = WorkingHours(
            id: updated.id,
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            dayOfWeek: updated.dayOfWeek,
            startTime: startTime,
            endTime: endTime,
            isActive: isActive ? 1.0 : 0.0,
            lunchBreak: lunchBreak,
            breakDuration: breakDuration.toDouble(),
            slotDuration: slotDuration.toDouble(),
            slotGap: slotGap.toDouble(),
            breakAfterSlots: breakAfterSlots.toDouble(),
            profilesId: updated.profilesId,
          );
        }
        _isLoading = false;
      });
      _showSnackbar('موفقیت', '✅ ساعات کاری با موفقیت به‌روزرسانی شد');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', '❌ خطا در به‌روزرسانی', isError: true);
    }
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

  // ============================================================
  // 📱 ویجت صفحه خالی
  // ============================================================
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.clock, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              'ساعات کاری تنظیم نشده است',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'برای شروع، ساعات کاری خود را فعال کنید',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  const Text(
                    '📋 تنظیمات پیش‌فرض ایجاد می‌شود:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ۷ روز هفته (شنبه تا جمعه)',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  Text(
                    '• ساعت کاری: 09:00 تا 17:00',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  Text(
                    '• هر نوبت ۳۰ دقیقه',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: ElevatedButton(
                onPressed: _isInitializing ? null : _initializeWorkingHours,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isInitializing
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'فعال‌سازی ساعات کاری',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🏗️ Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    if (_workingHours.isEmpty && !_isLoading) {
      return Scaffold(
        // appBar: AppBar(
        //   title: const Text('ساعات کاری'),
        //   backgroundColor: Colors.blue.shade700,
        //   foregroundColor: Colors.white,
        // ),
        body: _buildEmptyState(),
        floatingActionButton: null,
      );
    }

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('ساعات کاری'),
      //   backgroundColor: Colors.blue.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw, color: Colors.white),
      //       onPressed: _checkAndLoadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _workingHours.length,
        itemBuilder: (context, index) {
          final hour = _workingHours[index];
          final dayKey = hour.dayOfWeek ?? '0';
          final dayName = _days[dayKey] ?? '';
          final isActive = (hour.isActive ?? 0.0) == 1.0;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isActive
                  ? BorderSide(color: Colors.green.shade300, width: 2)
                  : BorderSide(color: Colors.red.shade300, width: 2),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isActive
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                child: Text(
                  dayName.isNotEmpty ? dayName.substring(0, 1) : '?',
                  style: TextStyle(
                    color: isActive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Row(
                children: [
                  Text(
                    dayName,
                    style: TextStyle(
                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  if (!isActive) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'تعطیل',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: isActive
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${hour.startTime} - ${hour.endTime} ✅'),
                  Text(
                    'نوبت: ${(hour.slotDuration ?? 0).toInt()}دقیقه | '
                        'فاصله: ${(hour.slotGap ?? 0).toInt()}دقیقه',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    'استراحت: ${(hour.breakDuration ?? 0).toInt()}دقیقه | '
                        'بعد از ${(hour.breakAfterSlots ?? 0).toInt()} نوبت',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              )
                  : const Text('روز تعطیل ❌'),
              trailing: IconButton(
                icon: Icon(
                  Typicons.pencil,
                  color: isActive ? Colors.blue : Colors.red,
                ),
                onPressed: () {
                  _showEditBottomSheet(hour);
                },
                tooltip: 'ویرایش',
              ),
            ),
          );
        },
      ),
      floatingActionButton: _workingHours.isNotEmpty
          ? FloatingActionButton(
        onPressed: () async {
          _hasShownDeleteDialog = false;
          await _checkAndLoadData();
          if (_hasDuplicateDays()) {
            _showDeleteDuplicateDaysDialog();
          } else {
            _showSnackbar('✅', 'همه روزها سالم هستند', isError: false);
          }
        },
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Typicons.arrows_cw, color: Colors.white),
        tooltip: 'به‌روزرسانی',
      )
          : null,
    );
  }
}

// ============================================================
// 📝 کلاس Result
// ============================================================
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

// ============================================================
// 📝 Sheet ویرایش ساعات کاری
// ============================================================
class _EditWorkingHourSheet extends StatefulWidget {
  final WorkingHours hour;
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

    startController = TextEditingController(text: hour.startTime ?? '09:00');
    endController = TextEditingController(text: hour.endTime ?? '17:00');
    lunchBreakController = TextEditingController(
      text: hour.lunchBreak ?? '13:00-14:00',
    );

    isActive = (hour.isActive ?? 0.0) == 1.0;
    slotDuration = (hour.slotDuration ?? 30).toInt();
    breakDuration = (hour.breakDuration ?? 30).toInt();
    slotGap = (hour.slotGap ?? 10).toInt();
    breakAfterSlots = (hour.breakAfterSlots ?? 4).toInt();

    slotDurationController = TextEditingController(text: slotDuration.toString());
    breakDurationController = TextEditingController(text: breakDuration.toString());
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
                items: options.map(
                      (o) => DropdownMenuItem(
                    value: o,
                    child: Text('$o $unit', overflow: TextOverflow.ellipsis),
                  ),
                ).toList(),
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
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 0;
  final int _limit = 20;

  // ============================================================
  // متغیرهای نوبت‌ها
  // ============================================================
  List<Appointments> _appointments = [];
  List<Appointments> _filteredAppointments = [];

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
        _currentPage = 0;
        _appointments = [];
        _filteredAppointments = [];
        _hasMoreData = true;
        _isLoadingMore = false;
        _isLoading = true;
      });
    }

    try {
      final client = TmlinksClient();
      final profileId = SharedPrefManager.documentId;

      final response = await client.appointments.list(
        filter: {'profiles_id': profileId},
        limit: _limit,
      );

      _hasMoreData = false;

      setState(() {
        if (reset) {
          _appointments = response.data;
        } else {
          _appointments.addAll(response.data);
        }
        _filteredAppointments = List.from(_appointments);
        _currentPage++;
        _isLoadingMore = false;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading appointments: $e');
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      _showSnackbar('خطا', 'خطا در بارگذاری نوبت‌ها: $e', isError: true);
    }
  }

  Future<void> _loadMoreAppointments() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    await _loadAppointments(reset: false);
  }

  // ============================================================
  // تبدیل تاریخ شمسی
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

  // رنگ و آیکون وضعیت
  Color _getStatusColor(String? status) {
    switch (status) {
      case 'registered':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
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

  // ============================================================
  // ✏️ ویرایش زمان نوبت
  // ============================================================
  void _showEditTimeDialog(Appointments appointment) {
    final TextEditingController startController = TextEditingController(
      text: appointment.appointmentTimeStart ?? '',
    );
    final TextEditingController endController = TextEditingController(
      text: appointment.appointmentTimeEnd ?? '',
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
                          decoration: const InputDecoration(
                            labelText: 'ساعت شروع',
                            prefixIcon: Icon(Typicons.clock),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: 09:00',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: endController,
                          decoration: const InputDecoration(
                            labelText: 'ساعت پایان',
                            prefixIcon: Icon(Typicons.clock),
                            border: OutlineInputBorder(),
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
                                _showSnackbar(
                                  'خطا',
                                  'لطفاً ساعت شروع و پایان را وارد کنید',
                                  isError: true,
                                );
                                return;
                              }

                              Navigator.of(modalSheetContext).pop();
                              await _updateAppointment(
                                documentId: appointment.id,
                                startTime: start,
                                endTime: end,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'ذخیره',
                              style: TextStyle(fontSize: 16),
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
  // 📤 به‌روزرسانی نوبت
  // ============================================================
  Future<void> _updateAppointment({
    required String documentId,
    required String startTime,
    required String endTime,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.appointments.update(
        documentId,
        AppointmentsInput(
          appointmentTimeStart: startTime,
          appointmentTimeEnd: endTime,
        ),
      );

      setState(() {
        final index = _appointments.indexWhere((item) => item.id == documentId);
        if (index != -1) {
          final updated = _appointments[index];
          _appointments[index] = Appointments(
            id: updated.id,
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            userFullname: updated.userFullname,
            userPhone: updated.userPhone,
            appointmentDateOnly: updated.appointmentDateOnly,
            status: updated.status,
            appointmentTimeStart: startTime,
            appointmentTimeEnd: endTime,
            serviceDuration: updated.serviceDuration,
            profilesId: updated.profilesId,
          );
        }
        _filteredAppointments = List.from(_appointments);
        _isLoading = false;
      });
      _showSnackbar('موفقیت', '✅ زمان نوبت با موفقیت ویرایش شد');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', '❌ خطا در ویرایش زمان', isError: true);
    }
  }

  // ============================================================
  // 🗑️ حذف نوبت با تایید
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.trash, size: 48, color: Colors.red),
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
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Typicons.warning,
                                color: Colors.red,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'این عملیات قابل بازگشت نیست!',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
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
                              child: ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(modalSheetContext).pop(false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey.shade200,
                                  foregroundColor: Colors.grey.shade800,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'لغو',
                                  style: TextStyle(fontSize: 16),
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
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'حذف',
                                  style: TextStyle(fontSize: 16),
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
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.appointments.delete(documentId);

      setState(() {
        _appointments.removeWhere((item) => item.id == documentId);
        _filteredAppointments = List.from(_appointments);
        _isLoading = false;
      });
      _showSnackbar('موفقیت', '✅ نوبت با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', '❌ خطا در حذف نوبت', isError: true);
    }
  }

  // ============================================================
  // 🏗️ Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('نوبت‌ها'),
      //   backgroundColor: Colors.blue.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw, color: Colors.white),
      //       onPressed: () => _loadAppointments(reset: true),
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredAppointments.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.calendar, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'هیچ نوبتی یافت نشد',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      )
          : NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo.metrics.pixels >=
              scrollInfo.metrics.maxScrollExtent - 100 &&
              !_isLoadingMore &&
              _hasMoreData) {
            _loadMoreAppointments();
          }
          return true;
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount:
          _filteredAppointments.length + (_hasMoreData ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == _filteredAppointments.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final item = _filteredAppointments[index];
            final date = _formatShamsiDate(
              item.appointmentDateOnly ?? '',
            );

            return Card(
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: _getStatusColor(item.status),
                  width: 2,
                ),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getStatusColor(
                    item.status,
                  ).withOpacity(0.2),
                  child: Icon(
                    _getStatusIcon(item.status),
                    color: _getStatusColor(item.status),
                  ),
                ),
                title: Text(
                  item.userFullname ?? 'بدون نام',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📞 ${item.userPhone ?? ''}'),
                    Text(
                      '📅 $date',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Typicons.clock,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${item.appointmentTimeStart ?? ''} - ${item.appointmentTimeEnd ?? ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              item.status,
                            ).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.status ?? 'registered',
                            style: TextStyle(
                              fontSize: 10,
                              color: _getStatusColor(item.status),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Typicons.pencil,
                        color: Colors.blue,
                      ),
                      onPressed: () => _showEditTimeDialog(item),
                      tooltip: 'ویرایش زمان',
                    ),
                    IconButton(
                      icon: const Icon(
                        Typicons.trash,
                        color: Colors.red,
                      ),
                      onPressed: () =>
                          _deleteAppointmentWithConfirm(item.id),
                      tooltip: 'حذف نوبت',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


class LinksScreen extends StatefulWidget {
  const LinksScreen({super.key});

  @override
  State<LinksScreen> createState() => _LinksScreenState();
}

class _LinksScreenState extends State<LinksScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _userLinks = [];
  List<Map<String, dynamic>> _categories = [];

  // ============================================================
  // 📋 انواع و لیبل‌ها
  // ============================================================
  final List<String> _types = [
    'social',
    'audio',
    'video',
    'messenger',
    'custom',
    'address',
  ];

  final Map<String, String> _typeLabels = {
    'social': 'شبکه‌های اجتماعی',
    'audio': 'صوتی',
    'video': 'ویدیویی',
    'messenger': 'پیام‌رسان',
    'custom': 'سفارشی',
    'address': 'مکان‌یاب',
  };

  final Map<String, IconData> _typeIcons = {
    'social': Typicons.users,
    'audio': Typicons.music,
    'video': Typicons.video,
    'messenger': Typicons.chat,
    'custom': Typicons.cog,
    'address': Typicons.location,
  };

  final Map<String, Color> _typeColors = {
    'social': Colors.purple,
    'audio': Colors.orange,
    'video': Colors.red,
    'messenger': Colors.green,
    'custom': Colors.blue,
    'address': Colors.teal,
  };

  // ============================================================
  // 🔑 دریافت توکن
  // ============================================================
  Future<String> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fikaro_access') ?? '';
  }

  // ============================================================
  // 📥 بارگذاری داده‌ها
  // ============================================================
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profileId = SharedPrefManager.documentId;
      final token = await _getAccessToken();

      // دریافت لینک‌های کاربر
      final linksResponse = await http.get(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/profile_links?filter[profiles_id]=$profileId&limit=100'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // دریافت دسته‌بندی‌ها (بدون card)
      final List<Map<String, dynamic>> allCategories = [];
      for (final type in _types) {
        final catsResponse = await http.get(
          Uri.parse('https://api.fikaro.ir/tmlinks/v1/categories_link?filter[type]=$type&limit=100'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (catsResponse.statusCode == 200 || catsResponse.statusCode == 201) {
          final data = jsonDecode(catsResponse.body) as Map<String, dynamic>;
          final items = data['data'] as List;
          allCategories.addAll(items.map((e) => e as Map<String, dynamic>).toList());
        }
      }

      // پردازش لینک‌ها
      List<Map<String, dynamic>> userLinks = [];
      if (linksResponse.statusCode == 200 || linksResponse.statusCode == 201) {
        final data = jsonDecode(linksResponse.body) as Map<String, dynamic>;
        final items = data['data'] as List;
        userLinks = items.map((e) => e as Map<String, dynamic>).toList();
      }

      setState(() {
        _userLinks = userLinks;
        _categories = allCategories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
    }
  }

  // ============================================================
  // ۳. متدهای کمکی
  // ============================================================
  bool get _isProfileOnly {
    final types = SharedPrefManager.userPageType;
    return types.length == 1 && types.contains('profile');
  }

  bool get _hasBasic {
    return SharedPrefManager.userPageType.contains('basic');
  }

  bool get _canAddMoreLinks {
    if (_hasBasic) return true;
    if (_isProfileOnly) return _userLinks.length < 2;
    return true;
  }

  Map<String, List<Map<String, dynamic>>> _getGroupedUserLinks() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (final type in _types) {
      grouped[type] = [];
    }
    for (final link in _userLinks) {
      final type = link['type'] as String;
      if (grouped.containsKey(type)) {
        grouped[type]!.add(link);
      }
    }
    return grouped;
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

  // ============================================================
  // 📤 ایجاد لینک جدید
  // ============================================================
  Future<void> _createLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) async {
    if (!_canAddMoreLinks) {
      final message = _isProfileOnly
          ? '❌ کاربران پروفایل فقط می‌توانند ۲ لینک داشته باشند'
          : '❌ محدودیت لینک';
      _showSnackbar('خطا', message, isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _getAccessToken();

      final response = await http.post(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/profile_links'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'profiles_id': profileId,
          'icon_url': iconUrl,
          'name_fa': nameFa,
          'link_url': linkUrl,
          'type': type,
          'visit': 0,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _userLinks.add(data);
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ لینک با موفقیت اضافه شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در افزودن لینک', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📝 ویرایش لینک
  // ============================================================
  Future<void> _updateLink({
    required String documentId,
    required String nameFa,
    required String linkUrl,
    String? iconUrl,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _getAccessToken();

      final Map<String, dynamic> data = {
        'name_fa': nameFa,
        'link_url': linkUrl,
      };
      if (iconUrl != null) data['icon_url'] = iconUrl;

      final response = await http.patch(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/profile_links/$documentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final updatedData = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          final index = _userLinks.indexWhere((link) => link['id'] == documentId);
          if (index != -1) {
            _userLinks[index] = updatedData;
          }
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ لینک با موفقیت ویرایش شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در ویرایش لینک', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 🗑️ حذف لینک
  // ============================================================
  Future<void> _deleteLink(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _getAccessToken();

      final response = await http.delete(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/profile_links/$documentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _userLinks.removeWhere((link) => link['id'] == documentId);
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ لینک با موفقیت حذف شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در حذف لینک', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📝 ویجت محدودیت‌ها
  // ============================================================
  Widget _buildLimitInfo() {
    if (!_isProfileOnly) {
      if (_hasBasic) {
        return Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Typicons.check_outline, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                '✅ دسترسی کامل به لینک‌ها (بیسیک)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final remainingLinks = 2 - _userLinks.length;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Typicons.info_outline, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                '🔒 محدودیت‌های پروفایل:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('📌 لینک‌های باقی‌مانده: $remainingLinks از ۲'),
          if (remainingLinks == 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '⚠️ به حداکثر محدودیت رسیده‌اید',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // 🏗️ Build اصلی
  // ============================================================
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final groupedLinks = _getGroupedUserLinks();

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('لینک‌ها'),
      //   backgroundColor: Colors.blue.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw, color: Colors.white),
      //       onPressed: _loadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userLinks.isEmpty
          ? Column(
        children: [
          _buildLimitInfo(),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Typicons.link, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'هنوز لینکی اضافه نکرده‌اید',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'روی دکمه + پایین صفحه کلیک کنید',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      )
          : Column(
        children: [
          _buildLimitInfo(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _types.length,
              itemBuilder: (context, index) {
                final type = _types[index];
                final links = groupedLinks[type] ?? [];

                if (links.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            _typeIcons[type] ?? Typicons.link,
                            color: _typeColors[type] ?? Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _typeLabels[type] ?? type,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${links.length}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: links.map((link) {
                        return SizedBox(
                          width: 100,
                          height: 120,
                          child: GestureDetector(
                            onTap: () {
                              _showEditLinkBottomSheet(link);
                            },
                            child: Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      _typeColors[type]?.withOpacity(0.1) ??
                                          Colors.blue.shade50,
                                      Colors.white,
                                    ],
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        link['icon_url'] ?? '',
                                        height: 40,
                                        width: 40,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            height: 40,
                                            width: 40,
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade100,
                                              borderRadius:
                                              BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              _typeIcons[type] ??
                                                  Typicons.link,
                                              size: 24,
                                              color:
                                              _typeColors[type] ??
                                                  Colors.blue,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      link['name_fa'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Typicons.eye,
                                          size: 12,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${link['visit'] ?? 0}',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddLinkBottomSheet,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }

  // ============================================================
  // 📝 باتم‌شیت افزودن لینک
  // ============================================================
  void _showAddLinkBottomSheet() {
    final Map<String, List<Map<String, dynamic>>> groupedCategories = {};
    for (final category in _categories) {
      final type = category['type'] as String;
      if (type == 'card') continue;
      if (!groupedCategories.containsKey(type)) {
        groupedCategories[type] = [];
      }
      groupedCategories[type]!.add(category);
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.link, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن لینک جدید',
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
                        ..._types.map((type) {
                          final categories = groupedCategories[type] ?? [];
                          if (categories.isEmpty)
                            return const SizedBox.shrink();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _typeIcons[type] ?? Typicons.link,
                                      size: 20,
                                      color: _typeColors[type] ?? Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _typeLabels[type] ?? type,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: categories.map((category) {
                                  final linkCount = _userLinks
                                      .where(
                                        (link) =>
                                    link['icon_url'] ==
                                        category['icon_url'] &&
                                        link['type'] == category['type'],
                                  )
                                      .length;

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.of(modalSheetContext).pop();
                                      _showCreateLinkBottomSheet(category);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: linkCount > 0
                                            ? Colors.blue.shade50
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(8),
                                        border: linkCount > 0
                                            ? Border.all(
                                          color: Colors.blue.shade400,
                                        )
                                            : null,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            child: Image.network(
                                              category['icon_url'] ?? '',
                                              height: 24,
                                              width: 24,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                return Container(
                                                  height: 24,
                                                  width: 24,
                                                  color: Colors.blue.shade100,
                                                  child: const Icon(
                                                    Typicons.link,
                                                    size: 16,
                                                    color: Colors.blue,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            category['name_fa'] ?? '',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: linkCount > 0
                                                  ? Colors.blue.shade700
                                                  : Colors.grey.shade800,
                                              fontWeight: linkCount > 0
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                          if (linkCount > 0) ...[
                                            const SizedBox(width: 4),
                                            Container(
                                              padding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                                vertical: 1,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.blue.shade100,
                                                borderRadius:
                                                BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                '$linkCount',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.blue.shade700,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        }),
                        const SizedBox(height: 16),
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
  // 📝 باتم‌شیت ایجاد لینک
  // ============================================================
  void _showCreateLinkBottomSheet(Map<String, dynamic> category) {
    final TextEditingController nameController = TextEditingController(
      text: category['name_fa'] ?? '',
    );
    final TextEditingController linkController = TextEditingController();

    final bool isCustom = category['type'] == 'custom';
    String uploadedImageUrl = '';
    bool useCustomImage = false;

    final existingCount = _userLinks
        .where(
          (link) =>
      link['icon_url'] == category['icon_url'] &&
          link['type'] == category['type'],
    )
        .length;

    if (existingCount > 0) {
      nameController.text = '${category['name_fa']} ${existingCount + 1}';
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    useCustomImage && uploadedImageUrl.isNotEmpty
                        ? uploadedImageUrl
                        : (category['icon_url'] ?? ''),
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.blue.shade100,
                        child: const Icon(
                          Typicons.link,
                          size: 30,
                          color: Colors.blue,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: const Text(
              'ایجاد لینک جدید',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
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
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Typicons.info,
                                    size: 16,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'تعداد لینک‌های ساخته شده: $existingCount',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (isCustom) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.blue.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          useCustomImage
                                              ? Typicons.check_outline
                                              : Typicons.cancel_circled,
                                          color: useCustomImage
                                              ? Colors.green
                                              : Colors.grey,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'آپلود عکس شخصی',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: useCustomImage
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: useCustomImage
                                                  ? Colors.green.shade700
                                                  : Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'فعال کردن آپلود عکس',
                                          style: TextStyle(fontSize: 13),
                                        ),
                                        Switch(
                                          value: useCustomImage,
                                          onChanged: (value) {
                                            setState(() {
                                              useCustomImage = value;
                                              if (!value) {
                                                uploadedImageUrl = '';
                                              }
                                            });
                                          },
                                          activeColor: Colors.green,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (useCustomImage) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '🖼️ انتخاب عکس از دستگاه',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ImagePickerWithUpload(
                                        initialImageUrl: uploadedImageUrl.isNotEmpty
                                            ? uploadedImageUrl
                                            : null,
                                        onImageUploaded: (url) {
                                          setState(() {
                                            uploadedImageUrl = url;
                                          });
                                        },
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        placeHolderIcon: Icons.cloud_outlined,
                                        uploadFolder: 'custom_links',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'برای انتخاب یا آپلود عکس کلیک کنید',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      if (uploadedImageUrl.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            '✅ عکس آپلود شد',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                            TextField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                labelText: 'نام فارسی',
                                prefixIcon: Icon(
                                  Typicons.pencil,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                                hintText: 'مثال: اینستاگرام من',
                              ),
                              autofocus: true,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: linkController,
                              decoration: const InputDecoration(
                                labelText: 'آدرس لینک',
                                prefixIcon: Icon(
                                  Typicons.link,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                                hintText:
                                'مثال: https://instagram.com/username',
                              ),
                              keyboardType: TextInputType.url,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Typicons.tag,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'نوع: ${_typeLabels[category['type']] ?? category['type']}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final newName = nameController.text.trim();
                                  final newLink = linkController.text.trim();

                                  if (newName.isEmpty) {
                                    _showSnackbar(
                                      'خطا',
                                      'لطفاً نام فارسی را وارد کنید',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  if (newLink.isEmpty) {
                                    _showSnackbar(
                                      'خطا',
                                      'لطفاً آدرس لینک را وارد کنید',
                                      isError: true,
                                    );
                                    return;
                                  }

                                  Navigator.of(modalSheetContext).pop();

                                  final finalImageUrl =
                                  (isCustom &&
                                      useCustomImage &&
                                      uploadedImageUrl.isNotEmpty)
                                      ? uploadedImageUrl
                                      : (category['icon_url'] ?? '');

                                  await _createLink(
                                    profileId: SharedPrefManager.documentId,
                                    iconUrl: finalImageUrl,
                                    nameFa: newName,
                                    linkUrl: newLink,
                                    type: category['type'] ?? '',
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'ایجاد لینک',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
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
  // 📝 باتم‌شیت ویرایش لینک
  // ============================================================
  void _showEditLinkBottomSheet(Map<String, dynamic> link) {
    final TextEditingController nameController = TextEditingController(
      text: link['name_fa'] ?? '',
    );
    final TextEditingController linkController = TextEditingController(
      text: link['link_url'] ?? '',
    );

    final bool isCustom = link['type'] == 'custom';
    String uploadedImageUrl = link['icon_url'] ?? '';
    bool useCustomImage = false;

    if (isCustom && link['icon_url']?.isNotEmpty == true) {
      useCustomImage = true;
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    useCustomImage && uploadedImageUrl.isNotEmpty
                        ? uploadedImageUrl
                        : (link['icon_url'] ?? ''),
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.blue.shade100,
                        child: const Icon(
                          Typicons.link,
                          size: 30,
                          color: Colors.blue,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: const Text(
              'ویرایش لینک',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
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
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            if (isCustom) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.blue.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          useCustomImage
                                              ? Typicons.check_outline
                                              : Typicons.cancel_circled,
                                          color: useCustomImage
                                              ? Colors.green
                                              : Colors.grey,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'آپلود عکس شخصی',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: useCustomImage
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                              color: useCustomImage
                                                  ? Colors.green.shade700
                                                  : Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'فعال کردن آپلود عکس',
                                          style: TextStyle(fontSize: 13),
                                        ),
                                        Switch(
                                          value: useCustomImage,
                                          onChanged: (value) {
                                            setState(() {
                                              useCustomImage = value;
                                              if (!value) {
                                                uploadedImageUrl = link[
                                                'icon_url'] ??
                                                    '';
                                              }
                                            });
                                          },
                                          activeColor: Colors.green,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (useCustomImage) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        '🖼️ انتخاب عکس از دستگاه',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ImagePickerWithUpload(
                                        initialImageUrl: uploadedImageUrl.isNotEmpty
                                            ? uploadedImageUrl
                                            : null,
                                        onImageUploaded: (url) {
                                          setState(() {
                                            uploadedImageUrl = url;
                                          });
                                        },
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        placeHolderIcon: Icons.cloud_outlined,
                                        uploadFolder: 'custom_links',
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'برای انتخاب یا آپلود عکس کلیک کنید',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      if (uploadedImageUrl.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            '✅ عکس آپلود شد',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                            TextField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                labelText: 'نام فارسی',
                                prefixIcon: Icon(
                                  Typicons.pencil,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: linkController,
                              decoration: const InputDecoration(
                                labelText: 'آدرس لینک',
                                prefixIcon: Icon(
                                  Typicons.link,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.url,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Typicons.eye,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'بازدید: ${link['visit'] ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final newName = nameController.text.trim();
                                      final newLink = linkController.text.trim();

                                      if (newName.isEmpty) {
                                        _showSnackbar(
                                          'خطا',
                                          'لطفاً نام فارسی را وارد کنید',
                                          isError: true,
                                        );
                                        return;
                                      }
                                      if (newLink.isEmpty) {
                                        _showSnackbar(
                                          'خطا',
                                          'لطفاً آدرس لینک را وارد کنید',
                                          isError: true,
                                        );
                                        return;
                                      }

                                      Navigator.of(modalSheetContext).pop();

                                      final finalImageUrl =
                                      (isCustom &&
                                          useCustomImage &&
                                          uploadedImageUrl.isNotEmpty)
                                          ? uploadedImageUrl
                                          : (link['icon_url'] ?? '');

                                      await _updateLink(
                                        documentId: link['id'],
                                        nameFa: newName,
                                        linkUrl: newLink,
                                        iconUrl: finalImageUrl,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('ذخیره تغییرات'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.of(modalSheetContext).pop();
                                      await _deleteLink(link['id']);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('حذف'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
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
}
class BankCardsScreen extends StatefulWidget {
  const BankCardsScreen({super.key});

  @override
  State<BankCardsScreen> createState() => _BankCardsScreenState();
}

class _BankCardsScreenState extends State<BankCardsScreen> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _bankCards = [];
  List<Map<String, dynamic>> _bankCategories = [];

  // ============================================================
  // 🔑 دریافت توکن
  // ============================================================
  Future<String> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fikaro_access') ?? '';
  }

  // ============================================================
  // 📥 بارگذاری داده‌ها
  // ============================================================
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profileId = SharedPrefManager.documentId;
      final token = await _getAccessToken();

      // دریافت کارت‌های بانکی
      final cardsResponse = await http.get(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/bank_cards?filter[profiles_id]=$profileId&limit=100'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // دریافت دسته‌بندی کارت‌ها
      final bankCatsResponse = await http.get(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/categories_link?filter[type]=card&limit=100'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      List<Map<String, dynamic>> bankCategories = [];
      if (bankCatsResponse.statusCode == 200 || bankCatsResponse.statusCode == 201) {
        final data = jsonDecode(bankCatsResponse.body) as Map<String, dynamic>;
        final items = data['data'] as List;
        bankCategories = items.map((e) => e as Map<String, dynamic>).toList();
      }

      // پردازش کارت‌ها
      List<Map<String, dynamic>> bankCards = [];
      if (cardsResponse.statusCode == 200 || cardsResponse.statusCode == 201) {
        final data = jsonDecode(cardsResponse.body) as Map<String, dynamic>;
        final items = data['data'] as List;
        bankCards = items
            .where((e) => e is Map<String, dynamic> && e['card_number'] != null && e['card_number'].toString().isNotEmpty)
            .map((e) => e as Map<String, dynamic>)
            .toList();
      }

      setState(() {
        _bankCards = bankCards;
        _bankCategories = bankCategories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
    }
  }

  // ============================================================
  // متدهای کمکی
  // ============================================================
  bool get _isProfileOnly {
    final types = SharedPrefManager.userPageType;
    return types.length == 1 && types.contains('profile');
  }

  bool get _hasBasic {
    return SharedPrefManager.userPageType.contains('basic');
  }

  bool get _canAddMoreCards {
    if (_hasBasic) return true;
    if (_isProfileOnly) return _bankCards.length < 1;
    return true;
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

  // ============================================================
  // 💳 ایجاد کارت بانکی
  // ============================================================
  Future<void> _createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) async {
    if (!_canAddMoreCards) {
      final message = _isProfileOnly
          ? '❌ کاربران پروفایل فقط می‌توانند ۱ کارت بانکی داشته باشند'
          : '❌ محدودیت کارت';
      _showSnackbar('خطا', message, isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _getAccessToken();
      final safeShaba = shabaNumber.trim().isEmpty ? '' : shabaNumber.trim();

      final response = await http.post(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/bank_cards'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'profiles_id': profileId,
          'card_number': cardNumber,
          'shaba_number': safeShaba,
          'icon_url': iconUrl,
          'name_fa': nameFa,
          'fullname': fullname,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _bankCards.add(data);
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ کارت با موفقیت اضافه شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در افزودن کارت', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📝 ویرایش کارت بانکی
  // ============================================================
  Future<void> _updateBankCard({
    required String documentId,
    required String cardNumber,
    required String shabaNumber,
    required String fullname,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _getAccessToken();
      final safeShaba = shabaNumber.trim().isEmpty ? '' : shabaNumber.trim();

      final response = await http.patch(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/bank_cards/$documentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'card_number': cardNumber,
          'shaba_number': safeShaba,
          'fullname': fullname,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final updatedData = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          final index = _bankCards.indexWhere((card) => card['id'] == documentId);
          if (index != -1) {
            _bankCards[index] = updatedData;
          }
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ کارت با موفقیت ویرایش شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در ویرایش کارت', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 🗑️ حذف کارت بانکی
  // ============================================================
  Future<void> _deleteBankCard(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final token = await _getAccessToken();

      final response = await http.delete(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/bank_cards/$documentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _bankCards.removeWhere((card) => card['id'] == documentId);
          _isLoading = false;
        });
        _showSnackbar('موفقیت', '✅ کارت با موفقیت حذف شد');
      } else {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', '❌ خطا در حذف کارت', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📝 ویجت محدودیت‌ها
  // ============================================================
  Widget _buildLimitInfo() {
    if (!_isProfileOnly) {
      if (_hasBasic) {
        return Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            children: [
              Icon(Typicons.check_outline, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                '✅ دسترسی کامل به کارت‌های بانکی (بیسیک)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final remainingCards = 1 - _bankCards.length;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Typicons.info_outline, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                '🔒 محدودیت‌های پروفایل:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('💳 کارت‌های باقی‌مانده: $remainingCards از ۱'),
          if (remainingCards == 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '⚠️ به حداکثر محدودیت رسیده‌اید',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // 🏗️ Build اصلی
  // ============================================================
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('کارت‌های بانکی'),
      //   backgroundColor: Colors.amber.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw, color: Colors.white),
      //       onPressed: _loadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bankCards.isEmpty
          ? Column(
        children: [
          _buildLimitInfo(),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Typicons.credit_card, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'هنوز کارتی اضافه نکرده‌اید',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'روی دکمه + پایین صفحه کلیک کنید',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      )
          : Column(
        children: [
          _buildLimitInfo(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(Typicons.credit_card, color: Colors.amber),
                        const SizedBox(width: 8),
                        const Text(
                          'کارت‌های بانکی',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_bankCards.length}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _bankCards.map((card) {
                      final String shaba = card['shaba_number']?.toString() ?? '';
                      final bool hasShaba = shaba.isNotEmpty;

                      return SizedBox(
                        width: 100,
                        height: 120,
                        child: GestureDetector(
                          onTap: () {
                            _showEditBankCardBottomSheet(card);
                          },
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      card['icon_url'] ?? '',
                                      height: 40,
                                      width: 40,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          height: 40,
                                          width: 40,
                                          decoration: BoxDecoration(
                                            color: Colors.amber.shade100,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Typicons.credit_card,
                                            size: 24,
                                            color: Colors.amber,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    card['name_fa'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    card['card_number'] ?? '',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey.shade600,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (hasShaba)
                                    Text(
                                      shaba,
                                      style: TextStyle(
                                        fontSize: 8,
                                        color: Colors.grey.shade500,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBankCardBottomSheet,
        backgroundColor: Colors.amber,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }

  // ============================================================
  // 📝 باتم‌شیت افزودن کارت
  // ============================================================
  void _showAddBankCardBottomSheet() {
    if (_bankCategories.isEmpty) {
      _showSnackbar('⚠️', 'هیچ بانکی برای انتخاب وجود ندارد', isError: true);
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(
                  Typicons.credit_card,
                  size: 48,
                  color: Colors.amber,
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'انتخاب بانک',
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
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            '${_bankCategories.length} بانک موجود',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount = (constraints.maxWidth / 80).floor();
                            if (crossAxisCount < 2) crossAxisCount = 2;
                            if (crossAxisCount > 5) crossAxisCount = 5;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.75,
                              ),
                              itemCount: _bankCategories.length,
                              itemBuilder: (context, index) {
                                final bank = _bankCategories[index];
                                final isAdded = _bankCards.any(
                                      (card) => card['icon_url'] == bank['icon_url'],
                                );
                                final linkCount = _bankCards
                                    .where(
                                      (card) => card['icon_url'] == bank['icon_url'],
                                )
                                    .length;

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.of(modalSheetContext).pop();
                                    _showCreateBankCardBottomSheet(bank);
                                  },
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: isAdded
                                              ? Border.all(
                                            color: Colors.green,
                                            width: 3,
                                          )
                                              : Border.all(
                                            color: Colors.grey.shade300,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.grey.withOpacity(0.2),
                                              spreadRadius: 2,
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: ClipOval(
                                          child: Image.network(
                                            bank['icon_url'] ?? '',
                                            height: 60,
                                            width: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Container(
                                                height: 60,
                                                width: 60,
                                                color: Colors.amber.shade100,
                                                child: const Icon(
                                                  Typicons.credit_card,
                                                  size: 30,
                                                  color: Colors.amber,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        bank['name_fa'] ?? '',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: isAdded
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                          color: isAdded
                                              ? Colors.green.shade700
                                              : Colors.grey.shade800,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (isAdded) ...[
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade100,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '$linkCount',
                                            style: TextStyle(
                                              fontSize: 8,
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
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
  // 📝 باتم‌شیت ایجاد کارت
  // ============================================================
  void _showCreateBankCardBottomSheet(Map<String, dynamic> bank) {
    final TextEditingController cardNumberController = TextEditingController();
    final TextEditingController shabaController = TextEditingController();
    final TextEditingController fullnameController = TextEditingController(
      text: SharedPrefManager.userFullName,
    );

    final existingCount = _bankCards
        .where((card) => card['icon_url'] == bank['icon_url'])
        .length;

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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    bank['icon_url'] ?? '',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.amber.shade100,
                        child: const Icon(
                          Typicons.credit_card,
                          size: 30,
                          color: Colors.amber,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: Text(
              bank['name_fa'] ?? 'افزودن کارت بانکی',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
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
                        if (existingCount > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Center(
                              child: Text(
                                'تعداد کارت‌های این بانک: $existingCount',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                          ),
                        TextField(
                          controller: cardNumberController,
                          decoration: const InputDecoration(
                            labelText: 'شماره کارت',
                            prefixIcon: Icon(
                              Typicons.credit_card,
                              color: Colors.amber,
                            ),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: 6104-3386-8921-2872',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: shabaController,
                          decoration: const InputDecoration(
                            labelText: 'شماره شبا (اختیاری)',
                            prefixIcon: Icon(
                              Typicons.vcard,
                              color: Colors.amber,
                            ),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: IR160120010000005060632627',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: fullnameController,
                          decoration: const InputDecoration(
                            labelText: 'نام کامل',
                            prefixIcon: Icon(
                              Typicons.user,
                              color: Colors.amber,
                            ),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: میلاد حیدرلو',
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              final cardNumber = cardNumberController.text.trim();
                              final shaba = shabaController.text.trim();
                              final fullname = fullnameController.text.trim();

                              if (cardNumber.isEmpty) {
                                _showSnackbar(
                                  'خطا',
                                  'لطفاً شماره کارت را وارد کنید',
                                  isError: true,
                                );
                                return;
                              }
                              if (fullname.isEmpty) {
                                _showSnackbar(
                                  'خطا',
                                  'لطفاً نام کامل را وارد کنید',
                                  isError: true,
                                );
                                return;
                              }

                              Navigator.of(modalSheetContext).pop();
                              await _createBankCard(
                                profileId: SharedPrefManager.documentId,
                                cardNumber: cardNumber,
                                shabaNumber: shaba,
                                iconUrl: bank['icon_url'] ?? '',
                                nameFa: bank['name_fa'] ?? '',
                                fullname: fullname,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'افزودن کارت',
                              style: TextStyle(fontSize: 16),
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
  // 📝 باتم‌شیت ویرایش کارت
  // ============================================================
  void _showEditBankCardBottomSheet(Map<String, dynamic> card) {
    final TextEditingController cardNumberController = TextEditingController(
      text: card['card_number'] ?? '',
    );
    final TextEditingController shabaController = TextEditingController(
      text: card['shaba_number'] ?? '',
    );
    final TextEditingController fullnameController = TextEditingController(
      text: card['fullname'] ?? '',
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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    card['icon_url'] ?? '',
                    height: 48,
                    width: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 48,
                        width: 48,
                        color: Colors.amber.shade100,
                        child: const Icon(
                          Typicons.credit_card,
                          size: 30,
                          color: Colors.amber,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            pageTitle: Text(
              card['name_fa'] ?? 'ویرایش کارت بانکی',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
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
                          controller: cardNumberController,
                          decoration: const InputDecoration(
                            labelText: 'شماره کارت',
                            prefixIcon: Icon(
                              Typicons.credit_card,
                              color: Colors.amber,
                            ),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: shabaController,
                          decoration: const InputDecoration(
                            labelText: 'شماره شبا (اختیاری)',
                            prefixIcon: Icon(
                              Typicons.vcard,
                              color: Colors.amber,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: fullnameController,
                          decoration: const InputDecoration(
                            labelText: 'نام کامل',
                            prefixIcon: Icon(
                              Typicons.user,
                              color: Colors.amber,
                            ),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final cardNumber = cardNumberController.text.trim();
                                  final shaba = shabaController.text.trim();
                                  final fullname = fullnameController.text.trim();

                                  if (cardNumber.isEmpty) {
                                    _showSnackbar(
                                      'خطا',
                                      'لطفاً شماره کارت را وارد کنید',
                                      isError: true,
                                    );
                                    return;
                                  }

                                  Navigator.of(modalSheetContext).pop();
                                  await _updateBankCard(
                                    documentId: card['id'],
                                    cardNumber: cardNumber,
                                    shabaNumber: shaba,
                                    fullname: fullname,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('ذخیره تغییرات'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.of(modalSheetContext).pop();
                                  await _deleteBankCard(card['id']);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('حذف'),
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
  }
}


//
// class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final String title;
//   final Color? backgroundColor;
//   final Color? foregroundColor;
//   final List<Widget>? actions;
//   final bool showBackButton;
//   final VoidCallback? onBackPressed;
//
//   const CustomAppBar({
//     super.key,
//     required this.title,
//     this.backgroundColor,
//     this.foregroundColor,
//     this.actions,
//     this.showBackButton = true,
//     this.onBackPressed,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       title: Text(
//         title,
//         style: TextStyle(color: foregroundColor ?? Colors.white),
//       ),
//       backgroundColor: backgroundColor ?? Colors.blue.shade700,
//       foregroundColor: foregroundColor ?? Colors.white,
//       actions: actions,
//       leading: showBackButton
//           ? IconButton(
//         icon: const Icon(Typicons.left_open),
//         onPressed: onBackPressed ?? () => Navigator.pop(context),
//         tooltip: 'بازگشت',
//       )
//           : null,
//     );
//   }
//
//   @override
//   Size get preferredSize => const Size.fromHeight(kToolbarHeight);
// }
class CategoryItemsScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String type; // 'menu' یا 'portfolio'

  const CategoryItemsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.type,
  });

  @override
  State<CategoryItemsScreen> createState() => _CategoryItemsScreenState();
}

class _CategoryItemsScreenState extends State<CategoryItemsScreen> {
  bool _isLoading = false;
  List<CategoryItems> _items = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      final response = await client.categoryItems.list(
        filter: {'profile_categories_id': widget.categoryId},
      );

      setState(() {
        _items = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildImagePickerField({
    required String? currentImageUrl,
    required Function(String) onImageUploaded,
    required VoidCallback onImageDeleted,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '🖼️ تصویر',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (currentImageUrl != null && currentImageUrl.isNotEmpty)
                TextButton.icon(
                  onPressed: onImageDeleted,
                  icon: const Icon(Typicons.trash, color: Colors.red, size: 16),
                  label: const Text(
                    'حذف عکس',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ImagePickerWithUpload(
            initialImageUrl: currentImageUrl,
            onImageUploaded: onImageUploaded,
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            placeHolderIcon: Typicons.picture,
            uploadFolder: widget.type,
          ),
          const SizedBox(height: 4),
          Text(
            currentImageUrl != null && currentImageUrl.isNotEmpty
                ? '✅ عکس انتخاب شده است - برای تغییر کلیک کنید'
                : 'برای انتخاب تصویر کلیک کنید',
            style: TextStyle(
              fontSize: 11,
              color: currentImageUrl != null && currentImageUrl.isNotEmpty
                  ? Colors.green.shade700
                  : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemBottomSheet() {
    final bool isMenu = widget.type == 'menu';
    final Color primaryColor = isMenu ? Colors.blue : Colors.purple;

    final TextEditingController titleController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController imageUrlController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController clickUrlController = TextEditingController();

    bool isActive = true;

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
              height: 80,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Icon(
                  isMenu ? Typicons.menu : Typicons.briefcase,
                  size: 48,
                  color: primaryColor,
                ),
              ),
            ),
            pageTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                isMenu ? 'افزودن آیتم منو' : 'افزودن نمونه کار',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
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
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            TextField(
                              controller: titleController,
                              decoration: const InputDecoration(
                                labelText: 'عنوان *',
                                prefixIcon: Icon(
                                  Typicons.pencil,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                                hintText: 'عنوان آیتم را وارد کنید',
                              ),
                              autofocus: true,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: descriptionController,
                              decoration: const InputDecoration(
                                labelText: 'توضیحات',
                                prefixIcon: Icon(
                                  Typicons.doc_text,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                                hintText: 'توضیحات مربوط به آیتم',
                              ),
                              maxLines: 3,
                            ),
                            const SizedBox(height: 12),
                            _buildImagePickerField(
                              currentImageUrl: imageUrlController.text.isNotEmpty
                                  ? imageUrlController.text
                                  : null,
                              onImageUploaded: (url) {
                                setState(() {
                                  imageUrlController.text = url;
                                });
                              },
                              onImageDeleted: () {
                                setState(() {
                                  imageUrlController.clear();
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: priceController,
                              decoration: const InputDecoration(
                                labelText: 'قیمت (اختیاری)',
                                prefixIcon: Icon(
                                  Typicons.vcard,
                                  color: Colors.green,
                                ),
                                border: OutlineInputBorder(),
                                hintText: 'مثال: 2000000',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: clickUrlController,
                              decoration: const InputDecoration(
                                labelText: 'لینک (اختیاری)',
                                prefixIcon: Icon(
                                  Typicons.link,
                                  color: Colors.purple,
                                ),
                                border: OutlineInputBorder(),
                                hintText: 'https://example.com',
                              ),
                              keyboardType: TextInputType.url,
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              title: const Text('فعال'),
                              subtitle: Text(
                                isActive ? 'فعال ✅' : 'غیرفعال ❌',
                              ),
                              value: isActive,
                              onChanged: (value) {
                                setState(() {
                                  isActive = value;
                                });
                              },
                              secondary: Icon(
                                isActive
                                    ? Typicons.check_outline
                                    : Typicons.cancel,
                                color: isActive ? Colors.green : Colors.red,
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final title = titleController.text.trim();
                                  final imageUrl = imageUrlController.text.trim();

                                  if (title.isEmpty && imageUrl.isEmpty) {
                                    _showSnackbar('خطا', 'لطفاً حداقل عنوان یا تصویر را پر کنید', isError: true);
                                    return;
                                  }

                                  Navigator.of(modalSheetContext).pop();
                                  await _createItem(
                                    title: title,
                                    description: descriptionController.text.trim(),
                                    imageUrl: imageUrl,
                                    price: priceController.text.trim(),
                                    clickUrl: clickUrlController.text.trim(),
                                    isActive: isActive,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'ذخیره آیتم',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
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

  void _showEditItemBottomSheet(CategoryItems item) {
    final bool isMenu = widget.type == 'menu';
    final Color primaryColor = isMenu ? Colors.blue : Colors.purple;

    final TextEditingController titleController = TextEditingController(
      text: item.title ?? '',
    );
    final TextEditingController descriptionController = TextEditingController(
      text: item.description ?? '',
    );
    final TextEditingController imageUrlController = TextEditingController(
      text: item.imageUrl ?? '',
    );
    final TextEditingController priceController = TextEditingController(
      text: item.price ?? '',
    );
    final TextEditingController clickUrlController = TextEditingController(
      text: item.clickUrl ?? '',
    );

    bool isActive = item.isActive ?? false;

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
              height: 80,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Center(
                child: Icon(
                  isMenu ? Typicons.menu : Typicons.briefcase,
                  size: 48,
                  color: primaryColor,
                ),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش آیتم',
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
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            TextField(
                              controller: titleController,
                              decoration: const InputDecoration(
                                labelText: 'عنوان',
                                prefixIcon: Icon(
                                  Typicons.pencil,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: descriptionController,
                              decoration: const InputDecoration(
                                labelText: 'توضیحات',
                                prefixIcon: Icon(
                                  Typicons.doc_text,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 3,
                            ),
                            const SizedBox(height: 12),
                            _buildImagePickerField(
                              currentImageUrl: imageUrlController.text.isNotEmpty
                                  ? imageUrlController.text
                                  : null,
                              onImageUploaded: (url) {
                                setState(() {
                                  imageUrlController.text = url;
                                });
                              },
                              onImageDeleted: () {
                                setState(() {
                                  imageUrlController.clear();
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: priceController,
                              decoration: const InputDecoration(
                                labelText: 'قیمت',
                                prefixIcon: Icon(
                                  Typicons.vcard,
                                  color: Colors.green,
                                ),
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: clickUrlController,
                              decoration: const InputDecoration(
                                labelText: 'لینک',
                                prefixIcon: Icon(
                                  Typicons.link,
                                  color: Colors.purple,
                                ),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              title: const Text('فعال'),
                              subtitle: Text(
                                isActive ? 'فعال ✅' : 'غیرفعال ❌',
                              ),
                              value: isActive,
                              onChanged: (value) {
                                setState(() {
                                  isActive = value;
                                });
                              },
                              secondary: Icon(
                                isActive
                                    ? Typicons.check_outline
                                    : Typicons.cancel,
                                color: isActive ? Colors.green : Colors.red,
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final title = titleController.text.trim();
                                      final description = descriptionController.text.trim();
                                      final imageUrl = imageUrlController.text.trim();
                                      final price = priceController.text.trim();
                                      final clickUrl = clickUrlController.text.trim();

                                      if (title.isEmpty &&
                                          description.isEmpty &&
                                          imageUrl.isEmpty &&
                                          price.isEmpty &&
                                          clickUrl.isEmpty) {
                                        _showSnackbar('خطا', 'لطفاً حداقل یکی از فیلدها را پر کنید', isError: true);
                                        return;
                                      }

                                      Navigator.of(modalSheetContext).pop();
                                      await _updateItem(
                                        documentId: item.id,
                                        title: title,
                                        description: description.isEmpty ? null : description,
                                        imageUrl: imageUrl.isEmpty ? null : imageUrl,
                                        price: price.isEmpty ? null : price,
                                        clickUrl: clickUrl.isEmpty ? null : clickUrl,
                                        isActive: isActive,
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('ذخیره تغییرات'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.of(modalSheetContext).pop();
                                      await _deleteItem(item.id);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('حذف'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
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

  Future<void> _launchUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('خطا در باز کردن لینک'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('آدرس لینک نامعتبر است'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _createItem({
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    required bool isActive,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      final newItem = await client.categoryItems.create(
        CategoryItemsInput(
          title: title,
          description: description,
          imageUrl: imageUrl,
          price: price,
          clickUrl: clickUrl,
          isActive: isActive,
          profileCategoriesId: widget.categoryId,
        ),
      );

      setState(() {
        _items.add(newItem);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ آیتم با موفقیت اضافه شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _updateItem({
    required String documentId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    required bool isActive,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.categoryItems.update(
        documentId,
        CategoryItemsInput(
          title: title,
          description: description,
          imageUrl: imageUrl,
          price: price,
          clickUrl: clickUrl,
          isActive: isActive,
        ),
      );

      setState(() {
        final index = _items.indexWhere((i) => i.id == documentId);
        if (index != -1) {
          final updated = _items[index];
          _items[index] = CategoryItems(
            id: updated.id,
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            title: title,
            description: description,
            imageUrl: imageUrl,
            price: price,
            clickUrl: clickUrl,
            isActive: isActive,
            profileCategoriesId: updated.profileCategoriesId,
          );
        }
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ آیتم با موفقیت ویرایش شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteItem(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.categoryItems.delete(documentId);

      setState(() {
        _items.removeWhere((i) => i.id == documentId);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ آیتم با موفقیت حذف شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMenu = widget.type == 'menu';
    final Color primaryColor = isMenu
        ? Colors.blue.shade700
        : Colors.purple.shade700;

    return Scaffold(
      // appBar: CustomAppBar(
      //   title: widget.categoryName,
      //   backgroundColor: primaryColor,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw),
      //       onPressed: _loadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isMenu ? Typicons.menu : Typicons.briefcase,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'هیچ آیتمی در این دسته‌بندی وجود ندارد',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'روی دکمه + پایین صفحه کلیک کنید',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final isActive = item.isActive ?? false;
          final hasImage = item.imageUrl != null && item.imageUrl!.isNotEmpty;
          final hasDescription = item.description != null && item.description!.isNotEmpty;
          final hasPrice = item.price != null && item.price!.isNotEmpty;
          final hasClickUrl = item.clickUrl != null && item.clickUrl!.isNotEmpty;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isActive
                  ? BorderSide(color: Colors.green.shade300, width: 2)
                  : BorderSide(color: Colors.red.shade300, width: 2),
            ),
            child: ListTile(
              leading: hasImage
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl!,
                  height: 50,
                  width: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 50,
                      width: 50,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isMenu ? Typicons.menu : Typicons.briefcase,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              )
                  : Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isMenu ? Typicons.menu : Typicons.briefcase,
                  color: Colors.grey,
                ),
              ),
              title: Text(
                item.title ?? 'بدون عنوان',
                style: TextStyle(
                  fontWeight: isActive
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasDescription)
                    Text(
                      item.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  if (hasPrice)
                    Text(
                      '💰 ${item.price}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (hasClickUrl)
                    GestureDetector(
                      onTap: () => _launchUrl(item.clickUrl!),
                      child: Text(
                        '🔗 ${item.clickUrl}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Text(
                    isActive ? 'فعال ✅' : 'غیرفعال ❌',
                    style: TextStyle(
                      fontSize: 11,
                      color: isActive ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasClickUrl)
                    IconButton(
                      icon: const Icon(Typicons.link, color: Colors.blue),
                      onPressed: () => _launchUrl(item.clickUrl!),
                      tooltip: 'باز کردن لینک',
                    ),
                  IconButton(
                    icon: const Icon(
                      Typicons.pencil,
                      color: Colors.orange,
                    ),
                    onPressed: () => _showEditItemBottomSheet(item),
                    tooltip: 'ویرایش',
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemBottomSheet,
        backgroundColor: primaryColor,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }
}
class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _isLoading = false;
  List<ProfileCategories> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      final response = await client.profileCategories.list(
        filter: {
          'profiles_id': SharedPrefManager.documentId,
          'type': 'portfolio',
        },
      );

      setState(() {
        _categories = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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

  void _showAddCategoryBottomSheet() {
    final TextEditingController nameController = TextEditingController();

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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.briefcase, size: 48, color: Colors.purple),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن دسته‌بندی نمونه کار',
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
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'نام دسته‌بندی',
                            prefixIcon: Icon(
                              Typicons.tag,
                              color: Colors.purple,
                            ),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: پروژه‌های موبایل',
                          ),
                          autofocus: true,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              final name = nameController.text.trim();
                              if (name.isEmpty) {
                                _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
                                return;
                              }
                              Navigator.of(modalSheetContext).pop();
                              await _createCategory(name);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'افزودن',
                              style: TextStyle(fontSize: 16),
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

  Future<void> _createCategory(String name) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      final newCategory = await client.profileCategories.create(
        ProfileCategoriesInput(
          nameFa: name,
          type: ProfileCategoriesType.portfolio,
          isActive: true,
          profilesId: SharedPrefManager.documentId,
        ),
      );

      setState(() {
        _categories.add(newCategory);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ دسته‌بندی با موفقیت اضافه شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showEditCategoryBottomSheet(ProfileCategories category) {
    final TextEditingController nameController = TextEditingController(
      text: category.nameFa ?? '',
    );
    bool isActive = category.isActive ?? false;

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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.pencil, size: 48, color: Colors.purple),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش دسته‌بندی نمونه کار',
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
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            TextField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                labelText: 'نام دسته‌بندی',
                                prefixIcon: Icon(
                                  Typicons.tag,
                                  color: Colors.purple,
                                ),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              title: const Text('فعال'),
                              subtitle: Text(
                                isActive ? 'فعال ✅' : 'غیرفعال ❌',
                              ),
                              value: isActive,
                              onChanged: (value) {
                                setState(() {
                                  isActive = value;
                                });
                              },
                              secondary: Icon(
                                isActive
                                    ? Typicons.check_outline
                                    : Typicons.cancel,
                                color: isActive ? Colors.green : Colors.red,
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final name = nameController.text.trim();
                                      if (name.isEmpty) {
                                        _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
                                        return;
                                      }
                                      Navigator.of(modalSheetContext).pop();
                                      await _updateCategory(category.id, name, isActive);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('ذخیره تغییرات'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.of(modalSheetContext).pop();
                                      await _deleteCategory(category.id);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('حذف'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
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

  Future<void> _updateCategory(
      String documentId,
      String name,
      bool isActive,
      ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.profileCategories.update(
        documentId,
        ProfileCategoriesInput(
          nameFa: name,
          isActive: isActive,
        ),
      );

      setState(() {
        final index = _categories.indexWhere((c) => c.id == documentId);
        if (index != -1) {
          final updated = _categories[index];
          _categories[index] = ProfileCategories(
            id: updated.id,
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            nameFa: name,
            type: updated.type,
            isActive: isActive,
            profilesId: updated.profilesId,
          );
        }
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ دسته‌بندی با موفقیت ویرایش شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteCategory(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.profileCategories.delete(documentId);

      setState(() {
        _categories.removeWhere((c) => c.id == documentId);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ دسته‌بندی با موفقیت حذف شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _goToItems(ProfileCategories category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryItemsScreen(
          categoryId: category.id,
          categoryName: category.nameFa ?? '',
          type: 'portfolio',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('نمونه کارها'),
      //   backgroundColor: Colors.purple.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw, color: Colors.white),
      //       onPressed: _loadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.briefcase, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'هیچ دسته‌بندی نمونه کاری ندارید',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'روی دکمه + پایین صفحه کلیک کنید',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isActive = category.isActive ?? false;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isActive
                  ? BorderSide(color: Colors.green.shade300, width: 2)
                  : BorderSide(color: Colors.red.shade300, width: 2),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isActive
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                child: Icon(
                  Typicons.briefcase,
                  color: isActive ? Colors.green : Colors.red,
                  size: 20,
                ),
              ),
              title: Text(
                category.nameFa ?? '',
                style: TextStyle(
                  fontWeight: isActive
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              subtitle: Text(
                isActive ? 'فعال ✅' : 'غیرفعال ❌',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.red,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Typicons.th_list,
                      color: Colors.purple,
                    ),
                    onPressed: () => _goToItems(category),
                    tooltip: 'مشاهده آیتم‌ها',
                  ),
                  IconButton(
                    icon: const Icon(
                      Typicons.pencil,
                      color: Colors.orange,
                    ),
                    onPressed: () =>
                        _showEditCategoryBottomSheet(category),
                    tooltip: 'ویرایش',
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryBottomSheet,
        backgroundColor: Colors.purple.shade700,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }
}
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _isLoading = false;
  List<ProfileCategories> _categories = [];
  bool _hasApiBucket = false;

  @override
  void initState() {
    super.initState();
    _checkApiBucketAndLoad();
  }

  // ============================================================
  // ✅ چک کردن api_bucket قبل از بارگذاری
  // ============================================================
  Future<void> _checkApiBucketAndLoad() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();

      // بررسی وجود دسته‌بندی‌ها برای این کاربر
      final response = await client.profileCategories.list(
        filter: {
          'profiles_id': SharedPrefManager.documentId,
          'type': 'menu',
        },
      );

      if (response.data.isNotEmpty) {
        setState(() {
          _hasApiBucket = true;
        });
        await _loadData();
      } else {
        setState(() {
          _hasApiBucket = false;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '⚠️ هیچ دسته‌بندی منویی یافت نشد. لطفاً یک دسته‌بندی جدید ایجاد کنید.',
            ),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('❌ Error checking api_bucket: $e');
    }
  }

  Future<void> _loadData() async {
    try {
      final client = TmlinksClient();
      final response = await client.profileCategories.list(
        filter: {
          'profiles_id': SharedPrefManager.documentId,
          'type': 'menu',
        },
      );

      setState(() {
        _categories = response.data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا در بارگذاری: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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

  void _showAddCategoryBottomSheet() {
    final TextEditingController nameController = TextEditingController();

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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.menu, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'افزودن دسته‌بندی منو',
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
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'نام دسته‌بندی',
                            prefixIcon: Icon(
                              Typicons.tag,
                              color: Colors.blue,
                            ),
                            border: OutlineInputBorder(),
                            hintText: 'مثال: غذاهای ایرانی',
                          ),
                          autofocus: true,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              final name = nameController.text.trim();
                              if (name.isEmpty) {
                                _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
                                return;
                              }
                              Navigator.of(modalSheetContext).pop();
                              await _createCategory(name);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'افزودن',
                              style: TextStyle(fontSize: 16),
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

  Future<void> _createCategory(String name) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      final newCategory = await client.profileCategories.create(
        ProfileCategoriesInput(
          nameFa: name,
          type: ProfileCategoriesType.menu,
          isActive: true,
          profilesId: SharedPrefManager.documentId,
        ),
      );

      setState(() {
        _categories.add(newCategory);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ دسته‌بندی با موفقیت اضافه شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showEditCategoryBottomSheet(ProfileCategories category) {
    final TextEditingController nameController = TextEditingController(
      text: category.nameFa ?? '',
    );
    bool isActive = category.isActive ?? false;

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
              height: 80,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: const Center(
                child: Icon(Typicons.pencil, size: 48, color: Colors.blue),
              ),
            ),
            pageTitle: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش دسته‌بندی منو',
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
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            TextField(
                              controller: nameController,
                              decoration: const InputDecoration(
                                labelText: 'نام دسته‌بندی',
                                prefixIcon: Icon(
                                  Typicons.tag,
                                  color: Colors.blue,
                                ),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              title: const Text('فعال'),
                              subtitle: Text(
                                isActive ? 'فعال ✅' : 'غیرفعال ❌',
                              ),
                              value: isActive,
                              onChanged: (value) {
                                setState(() {
                                  isActive = value;
                                });
                              },
                              secondary: Icon(
                                isActive
                                    ? Typicons.check_outline
                                    : Typicons.cancel,
                                color: isActive ? Colors.green : Colors.red,
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final name = nameController.text.trim();
                                      if (name.isEmpty) {
                                        _showSnackbar('خطا', 'لطفاً نام دسته‌بندی را وارد کنید', isError: true);
                                        return;
                                      }
                                      Navigator.of(modalSheetContext).pop();
                                      await _updateCategory(category.id, name, isActive);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('ذخیره تغییرات'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.of(modalSheetContext).pop();
                                      await _deleteCategory(category.id);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('حذف'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                          ],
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

  Future<void> _updateCategory(
      String documentId,
      String name,
      bool isActive,
      ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.profileCategories.update(
        documentId,
        ProfileCategoriesInput(
          nameFa: name,
          isActive: isActive,
        ),
      );

      setState(() {
        final index = _categories.indexWhere((c) => c.id == documentId);
        if (index != -1) {
          final updated = _categories[index];
          _categories[index] = ProfileCategories(
            id: updated.id,
            createdAt: updated.createdAt,
            updatedAt: updated.updatedAt,
            nameFa: name,
            type: updated.type,
            isActive: isActive,
            profilesId: updated.profilesId,
          );
        }
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ دسته‌بندی با موفقیت ویرایش شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteCategory(String documentId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final client = TmlinksClient();
      await client.profileCategories.delete(documentId);

      setState(() {
        _categories.removeWhere((c) => c.id == documentId);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ دسته‌بندی با موفقیت حذف شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _goToItems(ProfileCategories category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryItemsScreen(
          categoryId: category.id,
          categoryName: category.nameFa ?? '',
          type: 'menu',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('منوها'),
      //   backgroundColor: Colors.blue.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw, color: Colors.white),
      //       onPressed: _loadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.menu, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'هیچ دسته‌بندی منویی ندارید',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'روی دکمه + پایین صفحه کلیک کنید',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isActive = category.isActive ?? false;

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isActive
                  ? BorderSide(color: Colors.green.shade300, width: 2)
                  : BorderSide(color: Colors.red.shade300, width: 2),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isActive
                    ? Colors.green.shade100
                    : Colors.red.shade100,
                child: Icon(
                  Typicons.menu,
                  color: isActive ? Colors.green : Colors.red,
                  size: 20,
                ),
              ),
              title: Text(
                category.nameFa ?? '',
                style: TextStyle(
                  fontWeight: isActive
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
              subtitle: Text(
                isActive ? 'فعال ✅' : 'غیرفعال ❌',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.red,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Typicons.th_list,
                      color: Colors.blue,
                    ),
                    onPressed: () => _goToItems(category),
                    tooltip: 'مشاهده آیتم‌ها',
                  ),
                  IconButton(
                    icon: const Icon(
                      Typicons.pencil,
                      color: Colors.orange,
                    ),
                    onPressed: () =>
                        _showEditCategoryBottomSheet(category),
                    tooltip: 'ویرایش',
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddCategoryBottomSheet,
        backgroundColor: Colors.blue.shade700,
        child: const Icon(Typicons.plus_outline, color: Colors.white),
      ),
    );
  }
}


class ImagePickerWithUpload extends StatefulWidget {
  final String? initialImageUrl;
  final Function(String) onImageUploaded;
  final Function()? onImageDeleted;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final IconData? placeHolderIcon;
  final String? uploadFolder;

  const ImagePickerWithUpload({
    super.key,
    this.initialImageUrl,
    required this.onImageUploaded,
    this.onImageDeleted,
    this.width,
    this.height,
    this.fit,
    this.placeHolderIcon,
    this.uploadFolder = 'uploads',
  });

  @override
  State<ImagePickerWithUpload> createState() => _ImagePickerWithUploadState();
}

class _ImagePickerWithUploadState extends State<ImagePickerWithUpload> {
  String? _currentImageUrl;
  bool _isUploading = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    print('🔄 ImagePickerWithUpload: initState called');
    print('   📍 initialImageUrl: ${widget.initialImageUrl}');
    _currentImageUrl = widget.initialImageUrl;
  }
// ============================================================
// 📤 آپلود به Arvan (از طریق سرور up.tmapp.ir)
// ============================================================
  Future<Map<String, dynamic>?> _uploadToArvan({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required Map<String, String> config,
  }) async {
    print('📤 _uploadToArvan: Starting upload process');
    print('   📄 File: $fileName');
    print('   📊 Size: ${bytes.length} bytes');

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final safeFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final finalFileName = '$timestamp-$safeFileName';

      // ✅ دریافت توکن کاربر
      final token = await _getAccessToken();

      // ✅ آدرس واقعی سرور Express
      final String serverUrl = 'https://up.tmapp.ir';

      // ✅ ارسال درخواست با متد POST
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final response = await dio.post(
        '$serverUrl/get-upload-url',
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
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token', // برای احراز هویت (اختیاری)
          },
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final uploadUrl = response.data['data']['uploadUrl'];
        final publicUrl = response.data['data']['publicUrl'];

        // 📤 آپلود فایل به Arvan با PUT (لینک موقت)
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
          print('✅ Upload successful!');
          print('   🌐 Public URL: $publicUrl');
          return {'publicUrl': publicUrl, 'key': response.data['data']['key']};
        } else {
          print('❌ Upload failed with status: ${uploadResponse.statusCode}');
          return null;
        }
      }

      print('❌ Error getting upload URL: ${response.data}');
      return null;
    } catch (e) {
      print('❌ Upload error: $e');
      return null;
    }
  }

// ============================================================
// 🗑️ حذف عکس قدیمی (از طریق سرور up.tmapp.ir)
// ============================================================
  Future<void> _deleteOldImage(
      String imageUrl,
      Map<String, String> config,
      ) async {
    print('🗑️ _deleteOldImage: $imageUrl');
    try {
      final uri = Uri.parse(imageUrl);
      final path = uri.path;
      final objectKey = path.startsWith('/') ? path.substring(1) : path;

      // ✅ آدرس واقعی سرور Express
      final String serverUrl = 'https://up.tmapp.ir';

      // ✅ دریافت توکن کاربر
      final token = await _getAccessToken();

      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      // ✅ ارسال درخواست حذف با متد DELETE
      final response = await dio.delete(
        '$serverUrl/delete-file',
        data: {
          'accessKey': config['accessKey'],
          'secretKey': config['secretKey'],
          'bucket': config['bucket'],
          'region': config['region'],
          'endpoint': config['endpoint'],
          'objectKey': objectKey,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token', // برای احراز هویت (اختیاری)
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Old image deleted: $objectKey');
      } else {
        print('⚠️ Delete response: ${response.statusCode} - ${response.data}');
      }
    } catch (e) {
      print('❌ Error deleting old image: $e');
    }
  }
  // ============================================================
  // دریافت اطلاعات از SharedPreferences
  // ============================================================
  Future<Map<String, String>> _getArvanConfig() async {
    print('📂 _getArvanConfig: Starting...');
    try {
      final config = {
        'accessKey': SharedPrefManager.arvanAccessKey,
        'secretKey': SharedPrefManager.arvanSecretKey,
        'bucket': SharedPrefManager.arvanBucket,
        'region': SharedPrefManager.arvanRegion,
        'endpoint': SharedPrefManager.arvanEndpoint,
        'serverUrl': 'https://up.tmapp.ir', // ✅ تغییر به سرور واسط
        'publicBaseUrl': SharedPrefManager.arvanPublicBaseUrl,
        'profileId': SharedPrefManager.arvanProfileId,
      };

      print('📂 Config loaded:');
      print(
        '   🔑 accessKey: ${config['accessKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
      );
      print(
        '   🔐 secretKey: ${config['secretKey']!.isNotEmpty ? '✅ موجود' : '❌ خالی'}',
      );
      print('   📦 bucket: ${config['bucket']}');

      return config;
    } catch (e) {
      print('❌ _getArvanConfig: Error - $e');
      rethrow;
    }
  }

  // ============================================================
  // تشخیص فایل HEIC
  // ============================================================
  bool _isHeicFile(String fileName, String mimeType, Uint8List bytes) {
    // ۱. بررسی پسوند فایل
    final extension = fileName.split('.').last.toLowerCase();
    if (extension == 'heic' || extension == 'heif') {
      print('🔍 Detected HEIC by file extension: .$extension');
      return true;
    }

    // ۲. بررسی MIME type
    if (mimeType.toLowerCase() == 'image/heic' ||
        mimeType.toLowerCase() == 'image/heif') {
      print('🔍 Detected HEIC by MIME type: $mimeType');
      return true;
    }

    // ۳. بررسی magic bytes با HeicConverter.isHeic (بهترین روش)
    try {
      if (HeicConverter.isHeic(bytes)) {
        print('🔍 Detected HEIC by magic bytes (HeicConverter)');
        return true;
      }
    } catch (e) {
      // اگر خطایی رخ داد، نادیده بگیر
      print('⚠️ HeicConverter.isHeic check failed: $e');
    }

    return false;
  }

  // ============================================================
  // تبدیل HEIC به JPG با heic_to_png_jpg
  // ============================================================
  Future<Uint8List> _convertHeicToJpg(Uint8List heicBytes) async {
    print('🔄 _convertHeicToJpg: Starting HEIC to JPG conversion...');

    try {
      // تبدیل HEIC به JPG با کیفیت ۹۰
      final jpgBytes = await HeicConverter.convertToJPG(
        heicData: heicBytes,
        quality: 100,
      );

      print('✅ HEIC converted successfully!');
      print('   📊 Original size: ${heicBytes.length} bytes');
      print('   📊 New size: ${jpgBytes.length} bytes');

      return jpgBytes;
    } catch (e) {
      print('❌ HEIC conversion failed: $e');
      throw Exception('تبدیل HEIC به JPG ناموفق بود: $e');
    }
  }

  // ============================================================
  // انتخاب و آپلود عکس - با dart:html + تبدیل HEIC
  // ============================================================
  Future<void> _pickAndUploadImage() async {
    print('🖱️ _pickAndUploadImage: User clicked on image picker');
    print('   📍 Current image URL: $_currentImageUrl');

    try {
      // ============================================================
      // ۱. انتخاب فایل با dart:html
      // ============================================================
      print('📁 STEP 1: Opening HTML File Input...');

      final input = html.FileUploadInputElement()..accept = 'image/*';
      input.style.display = 'none';
      html.document.body!.append(input);
      input.click();

      html.File? file;
      try {
        await input.onChange.first;
        final selectedFiles = input.files;

        if (selectedFiles == null || selectedFiles.isEmpty) {
          print('❌ User cancelled file selection');
          return;
        }
        file = selectedFiles.first;
      } finally {
        input.remove();
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      Uint8List bytes = Uint8List.fromList(reader.result as List<int>);
      String fileName = file.name;
      String mimeType = file.type.isNotEmpty
          ? file.type
          : _getMimeType(fileName);

      print('✅ File selected:');
      print('   📄 File name: $fileName');
      print('   📊 Size: ${bytes.length} bytes');
      print('   🏷️ Mime type: $mimeType');

      // ============================================================
      // 🆕 تبدیل HEIC به JPG اگر نیاز باشد
      // ============================================================
      if (_isHeicFile(fileName, mimeType, bytes)) {
        print('🔄 STEP 1.5: Converting HEIC to JPG using heic_to_png_jpg...');

        try {
          // تبدیل HEIC به JPG
          bytes = await _convertHeicToJpg(bytes);

          // تغییر نام فایل و MIME type
          fileName = fileName.replaceAll(
            RegExp(r'\.heic$', caseSensitive: false),
            '.jpg',
          );
          fileName = fileName.replaceAll(
            RegExp(r'\.heif$', caseSensitive: false),
            '.jpg',
          );
          mimeType = 'image/jpeg';

          print('✅ File converted successfully!');
          print('   📄 New file name: $fileName');
          print('   🏷️ New mime type: $mimeType');
        } catch (e) {
          print('❌ HEIC conversion failed: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '❌ ${e.toString().replaceFirst('Exception: ', '')}',
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 4),
              ),
            );
          }
          return;
        }
      } else {
        print('✅ File is not HEIC, skipping conversion');
      }

      if (bytes.isEmpty) {
        print('❌ ERROR: File bytes is empty!');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در خواندن فایل'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      if (mounted) {
        setState(() {
          _isUploading = true;
        });
        print('🔄 setState: _isUploading = true');
      }

      // ============================================================
      // ۲. دریافت تنظیمات Arvan
      // ============================================================
      print('📂 STEP 2: Getting Arvan config...');
      final config = await _getArvanConfig();

      // ============================================================
      // ۳. بررسی تنظیمات Arvan
      // ============================================================
      print('🔍 STEP 3: Validating Arvan config...');
      if (config['accessKey']!.isEmpty || config['secretKey']!.isEmpty) {
        print('❌ ERROR: Arvan config is incomplete!');
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '⚠️ لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید',
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }
      print('✅ Arvan config is valid');

      // ============================================================
      // ۴. آپلود به Arvan
      // ============================================================
      print('📤 STEP 4: Uploading to Arvan...');
      final resultUpload = await _uploadToArvan(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
        config: config,
      );

      if (resultUpload != null) {
        print('✅ Upload successful!');
        print('   🌐 Public URL: ${resultUpload['publicUrl']}');

        if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
          print('🗑️ Deleting old image: $_currentImageUrl');
          await _deleteOldImage(_currentImageUrl!, config);
        }

        if (mounted) {
          setState(() {
            _currentImageUrl = resultUpload['publicUrl'];
            _isUploading = false;
          });
          print('🔄 setState: _currentImageUrl updated');
        }

        widget.onImageUploaded(resultUpload['publicUrl']);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ تصویر با موفقیت آپلود شد'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        print('❌ Upload failed - resultUpload is null');
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ خطا در آپلود تصویر'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌❌❌ CRITICAL ERROR in _pickAndUploadImage:');
      print('   Error: $e');
      print('   StackTrace: $stackTrace');

      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ خطا: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
// ============================================================
// 🔑 دریافت توکن از SharedPreferences
// ============================================================
  Future<String> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fikaro_access') ?? '';
  }
  // ============================================================
  // آپلود به Arvan (از طریق سرور واسط up.tmapp.ir)
  // ============================================================


  // ============================================================
  // حذف عکس فعلی
  // ============================================================
  Future<void> _deleteCurrentImage() async {
    if (_currentImageUrl == null || _currentImageUrl!.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تصویر'),
        content: const Text('آیا از حذف این تصویر مطمئن هستید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (mounted) {
      setState(() {
        _isDeleting = true;
      });
    }

    try {
      final config = await _getArvanConfig();
      await _deleteOldImage(_currentImageUrl!, config);

      if (mounted) {
        setState(() {
          _currentImageUrl = null;
          _isDeleting = false;
        });
      }

      widget.onImageUploaded('');
      if (widget.onImageDeleted != null) {
        widget.onImageDeleted!();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تصویر با موفقیت حذف شد'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ خطا در حذف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ============================================================
  // تشخیص Mime Type
  // ============================================================
  String _getMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'svg':
        return 'image/svg+xml';
      case 'heic':
      case 'heif':
        return 'image/heic';
      default:
        return 'application/octet-stream';
    }
  }

  // ============================================================
  // Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final hasImage = _currentImageUrl != null && _currentImageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: _pickAndUploadImage,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.width ?? 120,
            height: widget.height ?? 120,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasImage ? Colors.green : Colors.grey.shade300,
                width: hasImage ? 3 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: hasImage
                ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                _currentImageUrl!,
                width: widget.width,
                height: widget.height,
                fit: widget.fit ?? BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder();
                },
              ),
            )
                : _buildPlaceholder(),
          ),
          if (_isUploading || _isDeleting)
            Container(
              width: widget.width ?? 120,
              height: widget.height ?? 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.black.withOpacity(0.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    _isUploading ? 'در حال آپلود...' : 'در حال حذف...',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          if (hasImage && !_isUploading && !_isDeleting)
            Positioned(
              top: 4,
              right: 4,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.red.shade100,
                child: IconButton(
                  icon: Icon(
                    Typicons.cancel_circled,
                    size: 16,
                    color: Colors.red.shade700,
                  ),
                  onPressed: _deleteCurrentImage,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          if (!_isUploading && !_isDeleting)
            Positioned(
              bottom: 4,
              right: 4,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.blue.shade600,
                child: Icon(Typicons.camera, size: 18, color: Colors.white),
              ),
            ),
          if (!hasImage && !_isUploading && !_isDeleting)
            Positioned(
              bottom: 8,
              child: Text(
                'برای انتخاب کلیک کنید',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // Placeholder
  // ============================================================
  Widget _buildPlaceholder() {
    return Container(
      width: widget.width ?? 120,
      height: widget.height ?? 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
      ),
      child: Icon(
        widget.placeHolderIcon ?? Typicons.picture,
        size: 50,
        color: Colors.grey.shade400,
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isLoggedIn = false;

  // ============================================================
  // 📋 داده‌های کاربر
  // ============================================================
  String _userFullName = '';
  String _userBrandName = '';
  String _userPhone = '';
  String _userPathUrl = '';
  String _userLogoUrl = '';
  String _userBio = '';
  String _userDomainUrl = '';
  String _userFont = 'vazir';
  List<String> _userPageType = [];
  int _userVisit = 0;
  bool _userChangeLogoColor = false;
  bool _userSaveContact = false;
  bool _userViewPhoneNumber = false;
  String _userExpireDate = '';
  String _documentId = '';

  // ============================================================
  // 📋 کلیدهای فیلدها
  // ============================================================
  static const String _fieldFullname = 'fullname';
  static const String _fieldBrandName = 'brand_name';
  static const String _fieldPhone = 'phone';
  static const String _fieldBio = 'bio';
  static const String _fieldDomainUrl = 'domain_url';
  static const String _fieldFont = 'font';
  static const String _fieldChangeLogoColor = 'change_logo_color';
  static const String _fieldSaveContact = 'save_contact';
  static const String _fieldViewPhoneNumber = 'view_phone_number';

  // ============================================================
  // ۱. مقداردهی اولیه
  // ============================================================
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    setState(() {
      _isLoggedIn = SharedPrefManager.isLoggedIn;
      if (_isLoggedIn) {
        _loadUserData();
        _refreshUserData();
      }
    });
  }

  void _loadUserData() {
    setState(() {
      _userFullName = SharedPrefManager.userFullName;
      _userBrandName = SharedPrefManager.userBrandName;
      _userPhone = SharedPrefManager.userPhone;
      _userPathUrl = SharedPrefManager.userPathUrl;
      _userLogoUrl = SharedPrefManager.userLogoUrl;
      _userBio = SharedPrefManager.userBio;
      _userDomainUrl = SharedPrefManager.userDomainUrl;
      _userFont = SharedPrefManager.userFont;
      _userPageType = SharedPrefManager.userPageType;
      _userVisit = SharedPrefManager.userVisit;
      _userChangeLogoColor = SharedPrefManager.userChangeLogoColor;
      _userSaveContact = SharedPrefManager.userSaveContact;
      _userViewPhoneNumber = SharedPrefManager.userViewPhoneNumber;
      _userExpireDate = SharedPrefManager.userExpireDate;
      _documentId = SharedPrefManager.documentId;
    });
  }

  // ============================================================
  // ۲. به‌روزرسانی اطلاعات از سرور
  // ============================================================
  Future<void> _refreshUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = SharedPrefManager.userId;

      if (userId.isEmpty) {
        print('❌ userId is empty!');
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final token = await _getAccessToken();

      final response = await http.get(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/profiles?filter[user_id]=$userId&limit=1'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📊 Profile response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final profiles = data['data'] as List;

        if (profiles.isNotEmpty) {
          final profile = profiles.first as Map<String, dynamic>;

          print('📊 Profile found: ${profile['id']}');
          print('📊 Fullname: ${profile['fullname']}');
          print('📊 Phone: ${profile['phone']}');

          final String newDocumentId = profile['id'] ?? '';
          _documentId = newDocumentId;

          List<String> pageTypeList = [];
          final pageType = profile['page_type'] as String? ?? '';
          if (pageType.isNotEmpty) {
            if (pageType.contains(',')) {
              pageTypeList = pageType.split(',').map((e) => e.trim()).toList();
            } else {
              pageTypeList = [pageType];
            }
          }

          await SharedPrefManager.saveUserSession(
            userId: SharedPrefManager.userId,
            email: SharedPrefManager.userEmail,
            fullName: profile['fullname'] ?? _userFullName,
            phone: profile['phone'] ?? _userPhone,
            pathUrl: profile['path_url'] ?? _userPathUrl,
            documentId: newDocumentId,
            brandName: profile['brand_name'] ?? _userBrandName,
            logoUrl: profile['logo_url'] ?? _userLogoUrl,
            bio: profile['bio'] ?? _userBio,
            domainUrl: profile['domain_url'] ?? _userDomainUrl,
            font: profile['fonts'] ?? _userFont,
            pageType: pageTypeList,
            visit: (profile['visit'] as num?)?.toInt() ?? _userVisit,
            changeLogoColor: profile['change_logo_color'] ?? _userChangeLogoColor,
            saveContact: profile['save_contact'] ?? _userSaveContact,
            viewPhoneNumber: profile['view_phone_number'] ?? _userViewPhoneNumber,
            expireDate: profile['expire_date'] ?? _userExpireDate,
          );

          _loadUserData();
          _showSnackbar('موفقیت', 'اطلاعات با موفقیت به‌روزرسانی شد');
        } else {
          print('⚠️ No profile found for user_id: $userId');
        }
      } else {
        print('❌ Failed to get profile: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error refreshing user data: $e');
      _showSnackbar('خطا', 'خطا در به‌روزرسانی اطلاعات: $e', isError: true);
    }

    setState(() {
      _isLoading = false;
    });
  }

  // ============================================================
  // ۳. به‌روزرسانی فیلد تکی (با http - بدون Dio و بدون TmlinksClient)
  // ============================================================
  Future<void> _updateSingleField(String fieldKey, dynamic newValue) async {
    setState(() => _isLoading = true);

    try {
      if (_documentId.isEmpty) {
        _showSnackbar('خطا', 'شناسه پروفایل یافت نشد', isError: true);
        setState(() => _isLoading = false);
        return;
      }

      // مقادیر جدید
      String newFullname = _userFullName;
      String newBrandName = _userBrandName;
      String newPhone = _userPhone;
      String newPathUrl = _userPathUrl;
      String newBio = _userBio;
      String newLogoUrl = _userLogoUrl;
      String newDomainUrl = _userDomainUrl;
      String newFont = _userFont;
      bool newChangeLogoColor = _userChangeLogoColor;
      bool newSaveContact = _userSaveContact;
      bool newViewPhoneNumber = _userViewPhoneNumber;
      String newExpireDate = _userExpireDate;

      switch (fieldKey) {
        case _fieldFullname:
          newFullname = newValue.toString();
          break;
        case _fieldBrandName:
          newBrandName = newValue.toString();
          break;
        case _fieldPhone:
          newPhone = newValue.toString();
          break;
        case _fieldBio:
          newBio = newValue.toString();
          break;
        case _fieldDomainUrl:
          newDomainUrl = newValue.toString();
          break;
        case _fieldFont:
          newFont = newValue.toString();
          break;
        case _fieldChangeLogoColor:
          newChangeLogoColor = _parseBool(newValue);
          break;
        case _fieldSaveContact:
          newSaveContact = _parseBool(newValue);
          break;
        case _fieldViewPhoneNumber:
          newViewPhoneNumber = _parseBool(newValue);
          break;
      }

      // ✅ فقط فیلدهایی که تغییر کردن رو بفرست (بدون page_type)
      final Map<String, dynamic> data = {};

      if (newFullname != _userFullName) data['fullname'] = newFullname;
      if (newBrandName != _userBrandName) data['brand_name'] = newBrandName;
      if (newPhone != _userPhone) data['phone'] = newPhone;
      if (newPathUrl != _userPathUrl) data['path_url'] = newPathUrl;
      if (newBio != _userBio) data['bio'] = newBio;
      if (newLogoUrl != _userLogoUrl) data['logo_url'] = newLogoUrl;
      if (newDomainUrl != _userDomainUrl) data['domain_url'] = newDomainUrl;
      if (newFont != _userFont) data['fonts'] = newFont;
      if (newChangeLogoColor != _userChangeLogoColor) data['change_logo_color'] = newChangeLogoColor;
      if (newSaveContact != _userSaveContact) data['save_contact'] = newSaveContact;
      if (newViewPhoneNumber != _userViewPhoneNumber) data['view_phone_number'] = newViewPhoneNumber;
      if (newExpireDate != _userExpireDate) data['expire_date'] = newExpireDate;
      // ❌ page_type رو نفرست! کاربر نمیتونه تغییرش بده

      if (data.isEmpty) {
        _showSnackbar('اطلاعات', 'تغییری اعمال نشده است');
        setState(() => _isLoading = false);
        return;
      }

      print('📤 Updating profile: $_documentId');
      print('📤 Data to send: $data');

      final token = await _getAccessToken();

      // ✅ ارسال با http (ساده و بدون مشکل)
      final response = await http.patch(
        Uri.parse('https://api.fikaro.ir/tmlinks/v1/profiles/$_documentId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      print('📊 Response status: ${response.statusCode}');
      print('📊 Response body: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ Profile updated successfully');

        await SharedPrefManager.saveUserSession(
          userId: SharedPrefManager.userId,
          email: SharedPrefManager.userEmail,
          fullName: newFullname,
          phone: newPhone,
          pathUrl: newPathUrl,
          documentId: _documentId,
          brandName: newBrandName,
          logoUrl: newLogoUrl,
          bio: newBio,
          domainUrl: newDomainUrl,
          font: newFont,
          pageType: _userPageType,  // ← مقدار قبلی رو نگه دار
          visit: _userVisit,
          changeLogoColor: newChangeLogoColor,
          saveContact: newSaveContact,
          viewPhoneNumber: newViewPhoneNumber,
          expireDate: newExpireDate,
        );

        _loadUserData();
        _showSnackbar('موفقیت', 'اطلاعات با موفقیت به‌روزرسانی شد');
      } else {
        print('❌ Profile update failed');
        _showSnackbar('خطا', 'به‌روزرسانی ناموفق بود', isError: true);
      }
    } catch (e) {
      print('❌ Error updating profile: $e');
      _showSnackbar('خطا', 'خطا در به‌روزرسانی: $e', isError: true);
    }

    setState(() => _isLoading = false);
  }

  // ============================================================
  // 🔑 دریافت توکن
  // ============================================================
  Future<String> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fikaro_access') ?? '';
  }

  // ============================================================
  // 🔧 متدهای کمکی
  // ============================================================
  bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) {
      return value == 1;
    }
    return false;
  }

  String _getFontDisplayName(String fontKey) {
    switch (fontKey) {
      case 'vazir':
        return 'وزیر (پیش‌فرض)';
      case 'dm':
        return 'Dana';
      case 'mh':
        return 'Mehr';
      case 'vb':
        return 'vb';
      default:
        return fontKey;
    }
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

  // ============================================================
  // ۴. خروج از حساب
  // ============================================================
  Future<void> _logout() async {
    setState(() => _isLoading = true);
    await _authService.logout();
    setState(() {
      _isLoggedIn = false;
      _isLoading = false;
    });
    _showSnackbar('موفقیت', 'خروج با موفقیت انجام شد');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  // ============================================================
  // ۵. مودال ویرایش فیلد
  // ============================================================
  void _showEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hintText,
    bool isSwitch = false,
    bool switchValue = false,
    List<String>? chipOptions,
    List<String>? selectedChips,
    bool isMultiSelectChip = false,
  }) {
    bool tempSwitchValue = switchValue;
    String tempSingleChipValue = selectedChips?.isNotEmpty == true
        ? selectedChips!.first
        : (chipOptions?.isNotEmpty == true ? chipOptions!.first : '');
    List<String> tempMultiChipValues = List.from(selectedChips ?? []);

    final TextEditingController textController =
    TextEditingController(text: currentValue);
    final FocusNode focusNode = FocusNode();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ویرایش $label',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: 16),

                        if (isSwitch) ...[
                          Container(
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
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        label,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        tempSwitchValue
                                            ? '✅ فعال'
                                            : '❌ غیرفعال',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: tempSwitchValue
                                              ? Colors.green
                                              : Colors.red,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: tempSwitchValue,
                                  onChanged: (value) {
                                    setState(() {
                                      tempSwitchValue = value;
                                    });
                                  },
                                  activeColor: Colors.blue,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ] else if (chipOptions != null &&
                            chipOptions.isNotEmpty &&
                            !isMultiSelectChip) ...[
                          Text(
                            'گزینه مورد نظر را انتخاب کنید:',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: chipOptions.map((chip) {
                              final isSelected = tempSingleChipValue == chip;
                              return FilterChip(
                                label: Text(_getFontDisplayName(chip)),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() {
                                      tempSingleChipValue = chip;
                                    });
                                  }
                                },
                                selectedColor: Colors.blue.shade100,
                                backgroundColor: Colors.grey.shade50,
                                side: BorderSide(
                                  color: isSelected
                                      ? Colors.blue.shade400
                                      : Colors.grey.shade300,
                                  width: 1.5,
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ] else if (chipOptions != null &&
                            chipOptions.isNotEmpty &&
                            isMultiSelectChip) ...[
                          Text(
                            'گزینه‌های مورد نظر را انتخاب کنید:',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: chipOptions.map((chip) {
                              final isSelected =
                              tempMultiChipValues.contains(chip);
                              return FilterChip(
                                label: Text(chip),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      if (!tempMultiChipValues.contains(chip)) {
                                        tempMultiChipValues.add(chip);
                                      }
                                    } else {
                                      tempMultiChipValues.remove(chip);
                                    }
                                  });
                                },
                                selectedColor: Colors.blue.shade100,
                                backgroundColor: Colors.grey.shade50,
                                side: BorderSide(
                                  color: isSelected
                                      ? Colors.blue.shade400
                                      : Colors.grey.shade300,
                                  width: 1.5,
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                        ] else ...[
                          TextField(
                            controller: textController,
                            focusNode: focusNode,
                            autofocus: true,
                            decoration: InputDecoration(
                              labelText: label,
                              prefixIcon: Icon(icon, color: Colors.blue),
                              border: const OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(12)),
                              ),
                              hintText: hintText ?? 'لطفاً $label را وارد کنید',
                              counterText: maxLength != null ? null : '',
                              filled: true,
                              fillColor: Colors.grey.shade50,
                            ),
                            keyboardType: keyboardType,
                            maxLines: maxLines,
                            maxLength: maxLength,
                            textDirection: TextDirection.rtl,
                          ),
                          const SizedBox(height: 16),
                        ],

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(context);

                                  if (isSwitch) {
                                    await _updateSingleField(
                                      fieldKey,
                                      tempSwitchValue.toString(),
                                    );
                                  } else if (chipOptions != null &&
                                      chipOptions.isNotEmpty) {
                                    if (!isMultiSelectChip) {
                                      await _updateSingleField(
                                        fieldKey,
                                        tempSingleChipValue,
                                      );
                                    } else {
                                      await _updateSingleField(
                                        fieldKey,
                                        tempMultiChipValues,
                                      );
                                    }
                                  } else {
                                    final newValue = textController.text.trim();
                                    if (newValue.isNotEmpty ||
                                        fieldKey == _fieldBio) {
                                      await _updateSingleField(
                                        fieldKey,
                                        newValue,
                                      );
                                    } else {
                                      _showSnackbar(
                                        'خطا',
                                        'لطفاً مقدار را وارد کنید',
                                        isError: true,
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                child: const Text(
                                  '💾 ذخیره',
                                  style: TextStyle(
                                    fontSize: 16,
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
                                  style: TextStyle(fontSize: 16),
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
              ),
            );
          },
        );
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusNode.requestFocus();
    });
  }

  // ============================================================
  // ۶. Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('پروفایل'),
      //   backgroundColor: Colors.blue.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw),
      //       onPressed: _refreshUserData,
      //       tooltip: 'به‌روزرسانی اطلاعات',
      //     ),
      //   ],
      // ),
      body: _isLoggedIn
          ? _buildProfileContent()
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildProfileContent() {
    final editableFields = [
      _EditFieldConfig(
        key: _fieldFullname,
        label: 'نام کامل',
        value: _userFullName,
        icon: Typicons.user,
        type: _EditFieldType.text,
      ),
      _EditFieldConfig(
        key: _fieldBrandName,
        label: 'نام برند',
        value: _userBrandName,
        icon: Typicons.briefcase,
        type: _EditFieldType.text,
      ),
      _EditFieldConfig(
        key: _fieldPhone,
        label: 'شماره تماس',
        value: _userPhone,
        icon: Typicons.headphones,
        type: _EditFieldType.phone,
      ),
      _EditFieldConfig(
        key: _fieldBio,
        label: 'بیوگرافی',
        value: _userBio,
        icon: Typicons.pencil,
        type: _EditFieldType.multiline,
        maxLength: 800,
      ),
      _EditFieldConfig(
        key: _fieldDomainUrl,
        label: 'آدرس دامنه',
        value: _userDomainUrl,
        icon: Typicons.globe,
        type: _EditFieldType.text,
        hint: 'مثال: mysite.com',
      ),
      _EditFieldConfig(
        key: _fieldFont,
        label: 'فونت',
        value: _userFont,
        icon: Typicons.comment,
        type: _EditFieldType.chipSingle,
        options: ['vazir', 'dm', 'mh', 'vb'],
      ),
      _EditFieldConfig(
        key: _fieldChangeLogoColor,
        label: 'تغییر تم روی لوگو',
        value: _userChangeLogoColor ? 'فعال' : 'غیرفعال',
        icon: Typicons.bookmark,
        type: _EditFieldType.switchField,
        switchValue: _userChangeLogoColor,
      ),
      _EditFieldConfig(
        key: _fieldSaveContact,
        label: 'ذخیره در مخاطبین',
        value: _userSaveContact ? 'فعال' : 'غیرفعال',
        icon: Typicons.contacts,
        type: _EditFieldType.switchField,
        switchValue: _userSaveContact,
      ),
      _EditFieldConfig(
        key: _fieldViewPhoneNumber,
        label: 'نمایش شماره تماس',
        value: _userViewPhoneNumber ? 'فعال' : 'غیرفعال',
        icon: Typicons.eye,
        type: _EditFieldType.switchField,
        switchValue: _userViewPhoneNumber,
      ),
    ];

    String fontFamily = 'vazir';
    if (_userFont == 'dm') fontFamily = 'dm';
    else if (_userFont == 'mh') fontFamily = 'mh';
    else if (_userFont == 'vb') fontFamily = 'vb';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLogoPicker(),
              const SizedBox(height: 16),
              _buildPageTypeInfo(),
              Text(
                'پروفایل',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontFamily: fontFamily),
              ),
              const SizedBox(height: 4),
              Text(
                _userFullName,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontFamily: fontFamily),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  final url = 'https://tmlinks.ir/${_userPathUrl}';
                  _launchUrl(url);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Typicons.link, size: 16, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      'tmlinks.ir/${_userPathUrl}',
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Typicons.shuffle, size: 14, color: Colors.blue),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: editableFields.asMap().entries.map((entry) {
                      final index = entry.key;
                      final field = entry.value;
                      final isLast = index == editableFields.length - 1;

                      return Column(
                        children: [
                          ListTile(
                            leading: Icon(field.icon, color: Colors.blue),
                            title: Text(field.label),
                            subtitle: Text(
                              field.displayValue,
                              style: const TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(
                              Typicons.edit,
                              color: Colors.blue,
                            ),
                            onTap: () {
                              switch (field.type) {
                                case _EditFieldType.switchField:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: '',
                                    icon: field.icon,
                                    isSwitch: true,
                                    switchValue: field.switchValue ?? false,
                                  );
                                  break;

                                case _EditFieldType.chipSingle:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: '',
                                    icon: field.icon,
                                    chipOptions: field.options,
                                    selectedChips: [field.value],
                                    isMultiSelectChip: false,
                                  );
                                  break;

                                case _EditFieldType.chipMulti:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: '',
                                    icon: field.icon,
                                    chipOptions: field.options,
                                    selectedChips: field.value.split(','),
                                    isMultiSelectChip: true,
                                  );
                                  break;

                                case _EditFieldType.multiline:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: field.value,
                                    icon: field.icon,
                                    keyboardType: TextInputType.multiline,
                                    maxLines: 3,
                                    maxLength: field.maxLength,
                                    hintText: field.hint,
                                  );
                                  break;

                                case _EditFieldType.phone:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: field.value,
                                    icon: field.icon,
                                    keyboardType: TextInputType.phone,
                                    hintText: field.hint,
                                  );
                                  break;

                                default:
                                  _showEditModal(
                                    fieldKey: field.key,
                                    label: field.label,
                                    currentValue: field.value,
                                    icon: field.icon,
                                    keyboardType: TextInputType.text,
                                    hintText: field.hint,
                                  );
                              }
                            },
                          ),
                          if (!isLast) const Divider(height: 1),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _isLoading ? null : _logout,
                icon: const Icon(Typicons.power_outline),
                label: const Text('خروج از حساب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ۷. ویجت‌های کمکی
  // ============================================================
  Widget _buildLogoPicker() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _userLogoUrl.isNotEmpty
                  ? Colors.green.shade400
                  : Colors.blue.shade300,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: _userLogoUrl.isNotEmpty
                ? Image.network(
              _userLogoUrl,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildLogoPlaceholder();
              },
            )
                : _buildLogoPlaceholder(),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'برای تغییر عکس کلیک کنید',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'فقط JPG و PNG',
            style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoPlaceholder() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade100,
      ),
      child: Icon(
        Typicons.camera,
        size: 50,
        color: Colors.grey.shade400,
      ),
    );
  }

  Widget _buildPageTypeInfo() {
    final types = SharedPrefManager.userPageType;
    String status = '';
    Color color = Colors.grey;

    if (types.contains('profile') && types.length == 1) {
      status = '🔒 پروفایل (محدود: ۲ لینک + ۱ کارت)';
      color = Colors.blue;
    } else if (types.contains('basic')) {
      status = '✅ بیسیک (دسترسی کامل)';
      color = Colors.green;
    } else {
      status = '📌 ${types.join(' - ')}';
      color = Colors.purple;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Typicons.info_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ۸. باز کردن لینک
  // ============================================================
  Future<void> _launchUrl(String url) async {
    try {
      html.window.open(url, '_blank');
    } catch (e) {
      _showSnackbar('خطا', 'باز کردن لینک ناموفق بود', isError: true);
    }
  }
}

// ============================================================
// 📋 کلاس‌های کمکی برای فیلدها
// ============================================================
enum _EditFieldType {
  text,
  phone,
  multiline,
  switchField,
  chipSingle,
  chipMulti,
}

class _EditFieldConfig {
  final String key;
  final String label;
  final String value;
  final IconData icon;
  final _EditFieldType type;
  final int? maxLength;
  final String? hint;
  final List<String>? options;
  final bool? switchValue;

  _EditFieldConfig({
    required this.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.type,
    this.maxLength,
    this.hint,
    this.options,
    this.switchValue,
  });

  String get displayValue {
    if (type == _EditFieldType.switchField) {
      return switchValue == true ? 'فعال ✅' : 'غیرفعال ❌';
    }
    if (type == _EditFieldType.chipSingle ||
        type == _EditFieldType.chipMulti) {
      return value.isNotEmpty ? value : 'انتخاب نشده';
    }
    return value.isNotEmpty ? value : 'خالی';
  }
}

class SharedPrefManager {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get instance {
    if (_prefs == null) {
      throw Exception('SharedPrefManager not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ============================================================
  // 📋 کلیدهای کاربر
  // ============================================================
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserFullName = 'user_full_name';
  static const String keyUserBrandName = 'user_brand_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserPathUrl = 'user_path_url';
  static const String keyUserLogoUrl = 'user_logo_url';
  static const String keyUserBio = 'user_bio';
  static const String keyUserDomainUrl = 'user_domain_url';
  static const String keyUserFont = 'user_font';
  static const String keyUserPageType = 'user_page_type';
  static const String keyUserVisit = 'user_visit';
  static const String keyUserChangeLogoColor = 'user_change_logo_color';
  static const String keyUserSaveContact = 'user_save_contact';
  static const String keyUserViewPhoneNumber = 'user_view_phone_number';
  static const String keyUserExpireDate = 'user_expire_date';
  static const String keyDocumentId = 'document_id';
  static const String keyIsLoggedIn = 'is_logged_in';

  // ============================================================
  // 🆕 کلیدهای Arvan (اضافه شد)
  // ============================================================
  static const String keyArvanAccessKey = 'arvan_access_key';
  static const String keyArvanSecretKey = 'arvan_secret_key';
  static const String keyArvanBucket = 'arvan_bucket';
  static const String keyArvanRegion = 'arvan_region';
  static const String keyArvanEndpoint = 'arvan_endpoint';
  static const String keyArvanPublicBaseUrl = 'arvan_public_base_url';
  static const String keyArvanProfileId = 'arvan_profile_id';
  static const String keyArvanApiKeyPanel = 'arvan_api_key_panel';

  // ============================================================
  // ✅ Getters کاربر
  // ============================================================
  static String get userId => instance.getString(keyUserId) ?? '';
  static String get userEmail => instance.getString(keyUserEmail) ?? '';
  static String get userFullName => instance.getString(keyUserFullName) ?? '';
  static String get userBrandName => instance.getString(keyUserBrandName) ?? '';
  static String get userPhone => instance.getString(keyUserPhone) ?? '';
  static String get userPathUrl => instance.getString(keyUserPathUrl) ?? '';
  static String get userBio => instance.getString(keyUserBio) ?? '';
  static String get userDomainUrl => instance.getString(keyUserDomainUrl) ?? '';
  static String get userLogoUrl => instance.getString(keyUserLogoUrl) ?? '';
  static String get userFont => instance.getString(keyUserFont) ?? 'vazir';
  static List<String> get userPageType =>
      instance.getStringList(keyUserPageType) ?? [];
  static int get userVisit => instance.getInt(keyUserVisit) ?? 0;
  static bool get userChangeLogoColor =>
      instance.getBool(keyUserChangeLogoColor) ?? false;
  static bool get userSaveContact =>
      instance.getBool(keyUserSaveContact) ?? false;
  static bool get userViewPhoneNumber =>
      instance.getBool(keyUserViewPhoneNumber) ?? false;
  static String get userExpireDate =>
      instance.getString(keyUserExpireDate) ?? '';
  static String get documentId => instance.getString(keyDocumentId) ?? '';
  static bool get isLoggedIn => instance.getBool(keyIsLoggedIn) ?? false;

  // ============================================================
  // ✅ Getters Arvan (🆕 اضافه شد)
  // ============================================================
  static String get arvanAccessKey =>
      instance.getString(keyArvanAccessKey) ?? '';
  static String get arvanSecretKey =>
      instance.getString(keyArvanSecretKey) ?? '';
  static String get arvanBucket => instance.getString(keyArvanBucket) ?? '';
  static String get arvanRegion => instance.getString(keyArvanRegion) ?? '';
  static String get arvanEndpoint => instance.getString(keyArvanEndpoint) ?? '';
  static String get arvanPublicBaseUrl =>
      instance.getString(keyArvanPublicBaseUrl) ?? '';
  static String get arvanProfileId =>
      instance.getString(keyArvanProfileId) ?? '';
  static String get arvanApiKeyPanel =>
      instance.getString(keyArvanApiKeyPanel) ?? '';

  // ============================================================
  // ✅ Setters Arvan (🆕 اضافه شد)
  // ============================================================
  static Future<void> saveArvanConfig({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String endpoint,
    required String publicBaseUrl,
    required String profileId,
    String apiKeyPanel = '',
  }) async {
    final prefs = instance;
    await prefs.setString(keyArvanAccessKey, accessKey);
    await prefs.setString(keyArvanSecretKey, secretKey);
    await prefs.setString(keyArvanBucket, bucket);
    await prefs.setString(keyArvanRegion, region);
    await prefs.setString(keyArvanEndpoint, endpoint);
    await prefs.setString(keyArvanPublicBaseUrl, publicBaseUrl);
    await prefs.setString(keyArvanProfileId, profileId);
    await prefs.setString(keyArvanApiKeyPanel, apiKeyPanel);
  }

  static Future<void> clearArvanConfig() async {
    final prefs = instance;
    await prefs.remove(keyArvanAccessKey);
    await prefs.remove(keyArvanSecretKey);
    await prefs.remove(keyArvanBucket);
    await prefs.remove(keyArvanRegion);
    await prefs.remove(keyArvanEndpoint);
    await prefs.remove(keyArvanPublicBaseUrl);
    await prefs.remove(keyArvanProfileId);
    await prefs.remove(keyArvanApiKeyPanel);
  }

  // ============================================================
  // ذخیره اطلاعات کاربر
  // ============================================================
  static Future<void> saveUserSession({
    required String userId,
    required String email,
    required String fullName,
    required String phone,
    required String pathUrl,
    required String documentId,
    String brandName = '',
    String logoUrl = '',
    String bio = '',
    String domainUrl = '',
    String font = 'vazir',
    List<String> pageType = const [],
    int visit = 0,
    bool changeLogoColor = false,
    bool saveContact = false,
    bool viewPhoneNumber = false,
    String expireDate = '',
  }) async {
    final prefs = instance;
    await prefs.setString(keyUserId, userId);
    await prefs.setString(keyUserEmail, email);
    await prefs.setString(keyUserFullName, fullName);
    await prefs.setString(keyUserBrandName, brandName);
    await prefs.setString(keyUserPhone, phone);
    await prefs.setString(keyUserPathUrl, pathUrl);
    await prefs.setString(keyUserBio, bio);
    await prefs.setString(keyUserDomainUrl, domainUrl);
    await prefs.setString(keyUserLogoUrl, logoUrl);
    await prefs.setString(keyUserFont, font);
    await prefs.setStringList(keyUserPageType, pageType);
    await prefs.setInt(keyUserVisit, visit);
    await prefs.setBool(keyUserChangeLogoColor, changeLogoColor);
    await prefs.setBool(keyUserSaveContact, saveContact);
    await prefs.setBool(keyUserViewPhoneNumber, viewPhoneNumber);
    await prefs.setString(keyUserExpireDate, expireDate);
    await prefs.setString(keyDocumentId, documentId);
    await prefs.setBool(keyIsLoggedIn, true);
  }

  static Future<void> clearAll() async {
    final prefs = instance;
    await prefs.remove(keyUserId);
    await prefs.remove(keyUserEmail);
    await prefs.remove(keyUserFullName);
    await prefs.remove(keyUserBrandName);
    await prefs.remove(keyUserPhone);
    await prefs.remove(keyUserPathUrl);
    await prefs.remove(keyUserBio);
    await prefs.remove(keyUserDomainUrl);
    await prefs.remove(keyUserLogoUrl);
    await prefs.remove(keyUserFont);
    await prefs.remove(keyUserPageType);
    await prefs.remove(keyUserVisit);
    await prefs.remove(keyUserChangeLogoColor);
    await prefs.remove(keyUserSaveContact);
    await prefs.remove(keyUserViewPhoneNumber);
    await prefs.remove(keyUserExpireDate);
    await prefs.remove(keyDocumentId);
    await prefs.remove(keyIsLoggedIn);
    // 🆕 پاک کردن Arvan
    await clearArvanConfig();
  }
}
// ============================================================
// 📋 کلاس SeoProfileScreen
// ============================================================
class SeoProfileScreen extends StatefulWidget {
  const SeoProfileScreen({super.key});

  @override
  State<SeoProfileScreen> createState() => _SeoProfileScreenState();
}

class _SeoProfileScreenState extends State<SeoProfileScreen> {
  final TmlinksClient _client = TmlinksClient();

  // ============================================================
  // 📋 داده‌های تیبل seo_profiles
  // ============================================================
  String _documentId = '';

  // فیلدهای اصلی
  String _displayName = '';
  String _brandName = '';
  String _jobTitle = '';
  String _description = '';
  String _location = '';
  String _profileUrl = '';

  // فیلدهای سئو
  String _seoTitle = '';
  String _seoDescription = '';
  String _canonicalUrl = '';

  // فیلدهای JSON (به صورت List)
  List<String> _alternateNames = [];
  List<String> _searchTerms = [];
  List<String> _knowsAbout = [];

  // فیلدهای تصاویر
  String _launcherIcon = '';
  String _splashLogoLight = '';
  String _splashLogoDark = '';

  // فیلد PWA
  bool _pwaEnabled = true;

  // فیلد ارتباطی
  String _profileId = '';

  // فیلدهای مدیریت فایل‌های سئو
  String _googleVerificationUrl = '';
  String _robotsUrl = '';
  String _sitemapUrl = '';

  // ============================================================
  // 📋 وضعیت‌ها
  // ============================================================
  bool _isLoading = false;
  bool _isSaving = false;

  // وضعیت آپلود فایل‌ها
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
  // ۱. مقداردهی اولیه و بارگذاری داده
  // ============================================================
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profileId = SharedPrefManager.documentId;
      _profileId = profileId;

      final response = await _client.seoProfiles.list(
        filter: {'profiles_id': profileId},
        limit: 1,
      );

      if (response.data.isNotEmpty) {
        final seo = response.data.first;
        _documentId = seo.id;

        _displayName = seo.displayname ?? '';
        _brandName = seo.brandname ?? '';
        _jobTitle = seo.jobtitle ?? '';
        _description = seo.description ?? '';
        _location = seo.location ?? '';
        _profileUrl = seo.profileurl ?? '';
        _seoTitle = seo.seotitle ?? '';
        _seoDescription = seo.seodescription ?? '';
        _canonicalUrl = seo.canonicalurl ?? '';

        _alternateNames = _parseJsonArray(seo.alternatenames);
        _searchTerms = _parseJsonArray(seo.searchterms);
        _knowsAbout = _parseJsonArray(seo.knowsabout);

        _launcherIcon = seo.launchericon ?? '';
        _splashLogoLight = seo.splashlogolight ?? '';
        _splashLogoDark = seo.splashlogodark ?? '';
        _pwaEnabled = seo.pwaenabled ?? true;

        _googleVerificationUrl = seo.googleVerificationUrl ?? '';
        _robotsUrl = seo.robotsUrl ?? '';
        _sitemapUrl = seo.sitemapUrl ?? '';
      }
    } catch (e) {
      print('❌ Error loading SEO profile: $e');
      _showSnackbar('خطا', 'خطا در بارگذاری اطلاعات: $e', isError: true);
    }

    setState(() {
      _isLoading = false;
    });
  }

  // ============================================================
  // ۲. ذخیره فیلد
  // ============================================================
  Future<void> _saveField(String fieldKey, dynamic value) async {
    setState(() {
      _isSaving = true;
    });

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
        await _client.seoProfiles.update(_documentId, SeoProfilesInput(
          displayname: fieldKey == _fieldDisplayName ? value.toString() : null,
          brandname: fieldKey == _fieldBrandName ? value.toString() : null,
          jobtitle: fieldKey == _fieldJobTitle ? value.toString() : null,
          description: fieldKey == _fieldDescription ? value.toString() : null,
          location: fieldKey == _fieldLocation ? value.toString() : null,
          profileurl: fieldKey == _fieldProfileUrl ? value.toString() : null,
          seotitle: fieldKey == _fieldSeoTitle ? value.toString() : null,
          seodescription: fieldKey == _fieldSeoDescription ? value.toString() : null,
          canonicalurl: fieldKey == _fieldCanonicalUrl ? value.toString() : null,
          alternatenames: fieldKey == _fieldAlternateNames ? _listToJson(value as List) : null,
          searchterms: fieldKey == _fieldSearchTerms ? _listToJson(value as List) : null,
          knowsabout: fieldKey == _fieldKnowsAbout ? _listToJson(value as List) : null,
          launchericon: fieldKey == _fieldLauncherIcon ? value.toString() : null,
          splashlogolight: fieldKey == _fieldSplashLogoLight ? value.toString() : null,
          splashlogodark: fieldKey == _fieldSplashLogoDark ? value.toString() : null,
          pwaenabled: fieldKey == _fieldPwaEnabled ? value == 'true' || value == true : null,
          googleVerificationUrl: fieldKey == _fieldGoogleVerificationUrl ? value.toString() : null,
          robotsUrl: fieldKey == _fieldRobotsUrl ? value.toString() : null,
          sitemapUrl: fieldKey == _fieldSitemapUrl ? value.toString() : null,
        ));
      } else {
        final newSeo = await _client.seoProfiles.create(SeoProfilesInput(
          displayname: fieldKey == _fieldDisplayName ? value.toString() : null,
          brandname: fieldKey == _fieldBrandName ? value.toString() : null,
          profilesId: _profileId,
        ));
        _documentId = newSeo.id;
      }

      // به‌روزرسانی متغیر محلی
      _updateLocalField(fieldKey, value);

      _showSnackbar('موفقیت', '✅ اطلاعات با موفقیت ذخیره شد');
    } catch (e) {
      print('❌ Error saving field $fieldKey: $e');
      _showSnackbar('خطا', 'خطا در ذخیره: $e', isError: true);
    }

    setState(() {
      _isSaving = false;
    });
  }

  void _updateLocalField(String fieldKey, dynamic value) {
    switch (fieldKey) {
      case _fieldDisplayName:
        _displayName = value.toString();
        break;
      case _fieldBrandName:
        _brandName = value.toString();
        break;
      case _fieldJobTitle:
        _jobTitle = value.toString();
        break;
      case _fieldDescription:
        _description = value.toString();
        break;
      case _fieldLocation:
        _location = value.toString();
        break;
      case _fieldProfileUrl:
        _profileUrl = value.toString();
        break;
      case _fieldSeoTitle:
        _seoTitle = value.toString();
        break;
      case _fieldSeoDescription:
        _seoDescription = value.toString();
        break;
      case _fieldCanonicalUrl:
        _canonicalUrl = value.toString();
        break;
      case _fieldAlternateNames:
        _alternateNames = (value is List) ? value.cast<String>() : [];
        break;
      case _fieldSearchTerms:
        _searchTerms = (value is List) ? value.cast<String>() : [];
        break;
      case _fieldKnowsAbout:
        _knowsAbout = (value is List) ? value.cast<String>() : [];
        break;
      case _fieldLauncherIcon:
        _launcherIcon = value.toString();
        break;
      case _fieldSplashLogoLight:
        _splashLogoLight = value.toString();
        break;
      case _fieldSplashLogoDark:
        _splashLogoDark = value.toString();
        break;
      case _fieldPwaEnabled:
        _pwaEnabled = value == 'true' || value == true;
        break;
      case _fieldGoogleVerificationUrl:
        _googleVerificationUrl = value.toString();
        break;
      case _fieldRobotsUrl:
        _robotsUrl = value.toString();
        break;
      case _fieldSitemapUrl:
        _sitemapUrl = value.toString();
        break;
    }
  }

  // ============================================================
  // ۳. متدهای کمکی
  // ============================================================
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

  String _listToJson<T>(List<T> list) {
    final stringList = list.map((e) => e.toString()).toList();
    return jsonEncode(stringList);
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

  // ============================================================
  // ۴. متدهای ساخت URL
  // ============================================================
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

  // ============================================================
  // ۵. متدهای تولید محتوای فایل‌ها
  // ============================================================
  String _getRobotsContent() {
    final domain = _profileUrl.isNotEmpty ? _buildProfileUrl(_profileUrl) : '';
    return '''
User-agent: *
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

  // ============================================================
  // ۶. متدهای آپلود به Arvan
  // ============================================================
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
        print('❌ Error getting upload URL: ${response.data}');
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

      print('❌ Upload failed with status: ${uploadResponse.statusCode}');
      return null;
    } catch (e) {
      print('❌ Upload error: $e');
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
      final response = await dio.delete(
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

      if (response.statusCode == 200) {
        print('✅ File deleted successfully: $key');
      } else {
        print('⚠️ Delete response: ${response.statusCode} - ${response.data}');
      }
    } catch (e) {
      print('❌ Error deleting file: $e');
      rethrow;
    }
  }

  Future<bool?> _showDeleteConfirmDialog(String fileName) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('حذف $fileName'),
        content: Text('آیا از حذف $fileName اطمینان دارید؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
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
      _showSnackbar('خطا', 'خطا در باز کردن لینک', isError: true);
    }
  }

  // ============================================================
  // ۷. متدهای آپلود فایل‌ها
  // ============================================================

  // ============================================================
  // 📤 آپلود فایل تأیید گوگل
  // ============================================================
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
        _showSnackbar(
          'خطا',
          'نام فایل باید به صورت googledadb485b800783c0.html باشد',
          isError: true,
        );
        return;
      }

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;

      final bytes = Uint8List.fromList(reader.result as List<int>);

      setState(() {
        _isGoogleFileUploading = true;
      });

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'text/html',
        config: config,
        folder: 'seo',
      );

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
        _showSnackbar('موفقیت', '✅ فایل تأیید گوگل با موفقیت آپلود شد');
      } else {
        setState(() {
          _isGoogleFileUploading = false;
        });
        _showSnackbar('خطا', '❌ خطا در آپلود فایل', isError: true);
      }
    } catch (e) {
      setState(() {
        _isGoogleFileUploading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📤 آپلود robots.txt
  // ============================================================
  Future<void> _uploadRobotsFile() async {
    if (_profileUrl.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً ابتدا آدرس پروفایل را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() {
      _isRobotsUploading = true;
    });

    try {
      final content = _getRobotsContent();
      final bytes = convert.utf8.encode(content);
      final fileName = 'robots.txt';

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: Uint8List.fromList(bytes),
        fileName: fileName,
        mimeType: 'text/plain',
        config: config,
        folder: 'seo',
      );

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
        _showSnackbar('موفقیت', '✅ robots.txt با موفقیت آپلود شد');
      } else {
        setState(() {
          _isRobotsUploading = false;
        });
        _showSnackbar('خطا', '❌ خطا در آپلود robots.txt', isError: true);
      }
    } catch (e) {
      setState(() {
        _isRobotsUploading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 📤 آپلود sitemap.xml
  // ============================================================
  Future<void> _uploadSitemapFile() async {
    if (_profileUrl.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً ابتدا آدرس پروفایل را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSitemapUploading = true;
    });

    try {
      final content = _getSitemapContent();
      final bytes = convert.utf8.encode(content);
      final fileName = 'sitemap.xml';

      final config = await _getArvanConfig();
      final result = await _uploadToArvan(
        bytes: Uint8List.fromList(bytes),
        fileName: fileName,
        mimeType: 'application/xml',
        config: config,
        folder: 'seo',
      );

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
        _showSnackbar('موفقیت', '✅ sitemap.xml با موفقیت آپلود شد');
      } else {
        setState(() {
          _isSitemapUploading = false;
        });
        _showSnackbar('خطا', '❌ خطا در آپلود sitemap.xml', isError: true);
      }
    } catch (e) {
      setState(() {
        _isSitemapUploading = false;
      });
      _showSnackbar('خطا', 'خطا: $e', isError: true);
    }
  }

  // ============================================================
  // 🗑️ متدهای حذف فایل‌ها
  // ============================================================
  Future<void> _deleteGoogleVerificationFile() async {
    final confirm = await _showDeleteConfirmDialog('فایل تأیید گوگل');
    if (confirm != true) return;

    setState(() {
      _isGoogleFileUploading = true;
    });

    try {
      final urlToDelete = _googleVerificationUrl;
      await _deleteFileFromArvan(urlToDelete);

      setState(() {
        _googleVerificationUrl = '';
        _isGoogleFileUploading = false;
      });

      await _saveField(_fieldGoogleVerificationUrl, '');
      _showSnackbar('موفقیت', '✅ فایل تأیید گوگل با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isGoogleFileUploading = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  Future<void> _deleteRobotsFile() async {
    final confirm = await _showDeleteConfirmDialog('robots.txt');
    if (confirm != true) return;

    setState(() {
      _isRobotsUploading = true;
    });

    try {
      final urlToDelete = _robotsUrl;
      await _deleteFileFromArvan(urlToDelete);

      setState(() {
        _robotsUrl = '';
        _isRobotsUploading = false;
      });

      await _saveField(_fieldRobotsUrl, '');
      _showSnackbar('موفقیت', '✅ robots.txt با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isRobotsUploading = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  Future<void> _deleteSitemapFile() async {
    final confirm = await _showDeleteConfirmDialog('sitemap.xml');
    if (confirm != true) return;

    setState(() {
      _isSitemapUploading = true;
    });

    try {
      final urlToDelete = _sitemapUrl;
      await _deleteFileFromArvan(urlToDelete);

      setState(() {
        _sitemapUrl = '';
        _isSitemapUploading = false;
      });

      await _saveField(_fieldSitemapUrl, '');
      _showSnackbar('موفقیت', '✅ sitemap.xml با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isSitemapUploading = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  // ============================================================
  // ۸. دیالوگ‌ها و مودال‌ها
  // ============================================================

  // ============================================================
  // 📝 دیالوگ افزودن آیتم به Chips
  // ============================================================
  void _showAddChipDialog(String fieldKey, String label, List<String> items) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('افزودن به $label'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'مقدار را وارد کنید...',
              border: const OutlineInputBorder(),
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
                backgroundColor: Colors.indigo.shade700,
              ),
              child: const Text('افزودن'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // 🖼️ انتخابگر تصویر
  // ============================================================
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
                Text(
                  _getFieldLabel(fieldKey),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                // 🆕 اینجا باید از ImagePickerWithUpload استفاده کنی
                // که الان در پروژه داری
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: currentValue.isNotEmpty
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      currentValue,
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Icon(
                            Typicons.picture,
                            size: 50,
                            color: Colors.grey.shade400,
                          ),
                        );
                      },
                    ),
                  )
                      : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Typicons.picture,
                          size: 50,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'برای انتخاب کلیک کنید',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        // انتخاب فایل
                        final input = html.FileUploadInputElement()
                          ..accept = 'image/*';
                        input.click();
                        await input.onChange.first;
                        final files = input.files;
                        if (files == null || files.isEmpty) return;

                        final file = files.first;
                        final reader = html.FileReader();
                        reader.readAsArrayBuffer(file);
                        await reader.onLoad.first;

                        final bytes = Uint8List.fromList(reader.result as List<int>);

                        // آپلود به Arvan
                        final config = await _getArvanConfig();
                        final result = await _uploadToArvan(
                          bytes: bytes,
                          fileName: file.name,
                          mimeType: file.type.isNotEmpty ? file.type : 'image/jpeg',
                          config: config,
                          folder: 'seo_profiles',
                        );

                        if (result != null) {
                          final newUrl = result['publicUrl'] ?? '';
                          Navigator.pop(context);
                          await _saveField(fieldKey, newUrl);
                        } else {
                          _showSnackbar('خطا', '❌ خطا در آپلود تصویر', isError: true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo.shade700,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('انتخاب تصویر'),
                    ),
                    const SizedBox(width: 12),
                    if (currentValue.isNotEmpty)
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await _saveField(fieldKey, '');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('حذف تصویر'),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // 📝 مودال ویرایش URL
  // ============================================================
  void _showUrlEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
  }) {
    final TextEditingController controller = TextEditingController(
      text: currentValue,
    );

    String previewProfileUrl = '';
    String previewCanonicalUrl = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final input = controller.text.trim();
            if (input.isNotEmpty) {
              previewProfileUrl = _buildProfileUrl(input);
              previewCanonicalUrl = _buildCanonicalUrl(input);
            } else {
              previewProfileUrl = '';
              previewCanonicalUrl = '';
            }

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
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'آدرس دامنه',
                          prefixIcon: Icon(Typicons.link, color: Colors.indigo),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          hintText: 'مثال: tmlinks.ir',
                          filled: true,
                          fillColor: Colors.grey,
                        ),
                        onChanged: (_) => setState(() {}),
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
                              const Text(
                                '🔮 پیش‌نمایش آدرس‌های ساخته شده:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '📌 profileUrl:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      previewProfileUrl,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.indigo.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '📌 canonicalUrl:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      previewCanonicalUrl,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.indigo.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Typicons.info,
                                      size: 16,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '💡 با ذخیره، هر دو آدرس به صورت خودکار ساخته می‌شوند.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.blue.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final value = controller.text.trim();
                                if (value.isEmpty) {
                                  _showSnackbar(
                                    'خطا',
                                    'لطفاً آدرس را وارد کنید',
                                    isError: true,
                                  );
                                  return;
                                }

                                Navigator.pop(context);
                                await _saveField(_fieldProfileUrl, value);
                                final canonical = _buildCanonicalUrl(value);
                                await _saveField(_fieldCanonicalUrl, canonical);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: const Text(
                                '💾 ذخیره',
                                style: TextStyle(
                                  fontSize: 16,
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
                                style: TextStyle(fontSize: 16),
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

  // ============================================================
  // 📝 مودال ویرایش متن
  // ============================================================
  void _showEditModal({
    required String fieldKey,
    required String label,
    required String currentValue,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? hintText,
    bool isSwitch = false,
    bool switchValue = false,
  }) {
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
          isSwitch: isSwitch,
          switchValue: switchValue,
          onSave: _saveField,
        );
      },
    );
  }

  // ============================================================
  // ۹. ویجت‌ها
  // ============================================================

  // ============================================================
  // 📝 ویجت فیلد متنی
  // ============================================================
  Widget _buildTextFieldTile({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            value.isNotEmpty ? value : 'خالی',
            style: TextStyle(
              color: value.isNotEmpty ? Colors.black87 : Colors.grey.shade500,
            ),
          ),
          trailing: IconButton(
            icon: Icon(
              value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
              color: Colors.indigo,
            ),
            onPressed: () => _showEditModal(
              fieldKey: fieldKey,
              label: label,
              currentValue: value,
              icon: icon,
              keyboardType: keyboardType,
              maxLines: maxLines,
              maxLength: maxLength,
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 📝 ویجت فیلد ProfileUrl
  // ============================================================
  Widget _buildProfileUrlTile({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
  }) {
    String builtProfileUrl = '';
    String builtCanonicalUrl = '';

    if (value.isNotEmpty) {
      builtProfileUrl = _buildProfileUrl(value);
      builtCanonicalUrl = _buildCanonicalUrl(value);
    }

    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value.isNotEmpty ? value : 'خالی',
                style: TextStyle(
                  color: value.isNotEmpty ? Colors.black87 : Colors.grey.shade500,
                ),
              ),
              if (value.isNotEmpty) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '✅ آدرس‌های ساخته شده (فقط-خواندنی):',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Text(
                            '🔗 profileUrl: ',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            builtProfileUrl,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.indigo.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text(
                            '🔗 canonicalUrl: ',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            builtCanonicalUrl,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.indigo.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
              color: Colors.indigo,
            ),
            onPressed: () => _showUrlEditModal(
              fieldKey: fieldKey,
              label: label,
              currentValue: value,
              icon: icon,
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 📝 ویجت Chips
  // ============================================================
  Widget _buildChipsField({
    required String fieldKey,
    required String label,
    required List<String> items,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: items.isEmpty
              ? Text(
            'هیچ آیتمی اضافه نشده',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          )
              : Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items.map((item) {
              return Chip(
                label: Text(
                  item,
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  setState(() {
                    items.remove(item);
                  });
                  _saveField(fieldKey, items);
                },
                backgroundColor: Colors.indigo.shade50,
                side: BorderSide(color: Colors.indigo.shade200),
              );
            }).toList(),
          ),
          trailing: IconButton(
            icon: const Icon(Typicons.plus_outline, color: Colors.indigo),
            onPressed: () => _showAddChipDialog(fieldKey, label, items),
            tooltip: 'افزودن آیتم',
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 🖼️ ویجت تصویر
  // ============================================================
  Widget _buildImageField({
    required String fieldKey,
    required String label,
    required String value,
    required IconData icon,
    bool isDarkLogo = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: value.isEmpty
              ? Text(
            'تصویری انتخاب نشده',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          )
              : Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  value,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 50,
                      height: 50,
                      color: Colors.grey.shade200,
                      child: Icon(
                        Typicons.picture,
                        color: Colors.grey.shade400,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isDarkLogo ? 'لوگوی تم تاریک' : 'تصویر',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              value.isNotEmpty ? Typicons.pencil : Typicons.plus_outline,
              color: Colors.indigo,
            ),
            onPressed: () => _showImagePicker(fieldKey, value),
            tooltip: value.isNotEmpty ? 'ویرایش تصویر' : 'افزودن تصویر',
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // ⚙️ ویجت Switch
  // ============================================================
  Widget _buildSwitchTile({
    required String fieldKey,
    required String label,
    required bool value,
    required IconData icon,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.indigo.shade700),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            value ? 'فعال ✅' : 'غیرفعال ❌',
            style: TextStyle(color: value ? Colors.green : Colors.red),
          ),
          trailing: Switch(
            value: value,
            onChanged: (newValue) {
              _saveField(fieldKey, newValue);
            },
            activeColor: Colors.indigo,
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }

  // ============================================================
  // 📝 ویجت مدیریت فایل تأیید گوگل
  // ============================================================
  Widget _buildGoogleVerificationSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Typicons.archive, color: Colors.red.shade700),
                const SizedBox(width: 8),
                const Text(
                  '🔑 تأیید گوگل (Google Search Console)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'فایل تأیید گوگل را آپلود کنید تا بتوانید سایت خود را در Search Console ثبت کنید.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            if (_googleVerificationUrl.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✅ فایل تأیید آپلود شده است',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                          Text(
                            _googleVerificationUrl,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: _isGoogleFileUploading
                          ? null
                          : _deleteGoogleVerificationFile,
                      tooltip: 'حذف فایل',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGoogleFileUploading
                    ? null
                    : _uploadGoogleVerificationFile,
                icon: _isGoogleFileUploading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.upload_file),
                label: Text(
                  _googleVerificationUrl.isNotEmpty
                      ? '🔄 جایگزینی فایل تأیید'
                      : '📤 آپلود فایل تأیید گوگل',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _googleVerificationUrl.isNotEmpty
                      ? Colors.orange
                      : Colors.red.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Typicons.info, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '💡 نام فایل باید به صورت googledadb485b800783c0.html باشد',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 📝 ویجت مدیریت robots.txt
  // ============================================================
  Widget _buildRobotsSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Typicons.rss_outline, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                const Text(
                  '🤖 robots.txt',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'این فایل به ربات‌های گوگل می‌گوید که کدام صفحات را ایندکس کنند.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '📄 محتوای robots.txt:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      if (_robotsUrl.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: _isRobotsUploading
                              ? null
                              : _deleteRobotsFile,
                          tooltip: 'حذف فایل',
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: SelectableText(
                      _getRobotsContent(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (_robotsUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '✅ آپلود شده در: $_robotsUrl',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isRobotsUploading || _profileUrl.isEmpty
                        ? null
                        : _uploadRobotsFile,
                    icon: _isRobotsUploading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.cloud_upload),
                    label: Text(
                      _robotsUrl.isNotEmpty
                          ? '🔄 به‌روزرسانی'
                          : '📤 آپلود robots.txt',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (_robotsUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(_robotsUrl),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('مشاهده'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            if (_profileUrl.isEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚠️ ابتدا آدرس پروفایل را وارد کنید تا sitemap ساخته شود.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 📝 ویجت مدیریت sitemap.xml
  // ============================================================
  Widget _buildSitemapSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Typicons.map, color: Colors.green.shade700),
                const SizedBox(width: 8),
                const Text(
                  '🗺️ sitemap.xml',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'این فایل به گوگل می‌گوید که چه صفحاتی در سایت شما وجود دارند.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '📄 محتوای sitemap.xml:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      if (_sitemapUrl.isNotEmpty)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: _isSitemapUploading
                              ? null
                              : _deleteSitemapFile,
                          tooltip: 'حذف فایل',
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: SelectableText(
                      _getSitemapContent(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (_sitemapUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '✅ آپلود شده در: $_sitemapUrl',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSitemapUploading || _profileUrl.isEmpty
                        ? null
                        : _uploadSitemapFile,
                    icon: _isSitemapUploading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.cloud_upload),
                    label: Text(
                      _sitemapUrl.isNotEmpty
                          ? '🔄 به‌روزرسانی'
                          : '📤 آپلود sitemap.xml',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (_sitemapUrl.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _openUrl(_sitemapUrl),
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('مشاهده'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            if (_profileUrl.isEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.warning, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '⚠️ ابتدا آدرس پروفایل را وارد کنید تا sitemap ساخته شود.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ۱۰. Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('مدیریت سئو پروفایل'),
      //   backgroundColor: Colors.indigo.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw),
      //       onPressed: _loadData,
      //       tooltip: 'به‌روزرسانی',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== توضیحات =====
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.indigo.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Typicons.info_outline, color: Colors.indigo),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'این اطلاعات برای سئو و شخصی‌سازی صفحه شما استفاده می‌شود.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== تصاویر =====
            const Text(
              '📸 تصاویر',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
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
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== اطلاعات اصلی =====
            const Text(
              '📋 اطلاعات اصلی',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _buildTextFieldTile(
                    fieldKey: _fieldDisplayName,
                    label: 'نام نمایشی',
                    value: _displayName,
                    icon: Typicons.user,
                  ),
                  _buildTextFieldTile(
                    fieldKey: _fieldBrandName,
                    label: 'نام برند',
                    value: _brandName,
                    icon: Typicons.briefcase,
                  ),
                  _buildTextFieldTile(
                    fieldKey: _fieldJobTitle,
                    label: 'عنوان شغلی',
                    value: _jobTitle,
                    icon: Typicons.briefcase,
                  ),
                  _buildTextFieldTile(
                    fieldKey: _fieldDescription,
                    label: 'توضیحات',
                    value: _description,
                    icon: Typicons.pencil,
                    maxLines: 3,
                    maxLength: 5000,
                  ),
                  _buildTextFieldTile(
                    fieldKey: _fieldLocation,
                    label: 'موقعیت مکانی',
                    value: _location,
                    icon: Typicons.location,
                  ),
                  _buildProfileUrlTile(
                    fieldKey: _fieldProfileUrl,
                    label: 'آدرس پروفایل',
                    value: _profileUrl,
                    icon: Typicons.link,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== اطلاعات سئو =====
            const Text(
              '🔍 اطلاعات سئو',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _buildTextFieldTile(
                    fieldKey: _fieldSeoTitle,
                    label: 'عنوان سئو',
                    value: _seoTitle,
                    icon: Typicons.ticket,
                    maxLength: 200,
                  ),
                  _buildTextFieldTile(
                    fieldKey: _fieldSeoDescription,
                    label: 'توضیحات سئو',
                    value: _seoDescription,
                    icon: Typicons.doc_text,
                    maxLines: 2,
                    maxLength: 500,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== اطلاعات تکمیلی =====
            const Text(
              '📌 اطلاعات تکمیلی',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _buildChipsField(
                    fieldKey: _fieldAlternateNames,
                    label: 'نام‌های جایگزین',
                    items: _alternateNames,
                    icon: Typicons.user_add,
                  ),
                  _buildChipsField(
                    fieldKey: _fieldSearchTerms,
                    label: 'عبارات جستجو',
                    items: _searchTerms,
                    icon: Typicons.search,
                  ),
                  _buildChipsField(
                    fieldKey: _fieldKnowsAbout,
                    label: 'تخصص‌ها',
                    items: _knowsAbout,
                    icon: Typicons.flag,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== تنظیمات =====
            const Text(
              '⚙️ تنظیمات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _buildSwitchTile(
                    fieldKey: _fieldPwaEnabled,
                    label: 'فعال بودن PWA',
                    value: _pwaEnabled,
                    icon: Typicons.mobile,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            if (_documentId.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Typicons.check_outline,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'شناسه سند: $_documentId',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // ===== مدیریت فایل‌های سئو =====
            const Text(
              '🌐 مدیریت فایل‌های سئو',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            _buildGoogleVerificationSection(),
            _buildRobotsSection(),
            _buildSitemapSection(),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 📝 کلاس EditFieldBottomSheetSeo
// ============================================================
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


class ApiBucketScreen extends StatefulWidget {
  const ApiBucketScreen({super.key});

  @override
  State<ApiBucketScreen> createState() => _ApiBucketScreenState();
}

class _ApiBucketScreenState extends State<ApiBucketScreen> {
  final TmlinksClient _client = TmlinksClient();

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isDeleting = false;
  bool _obscureSecretKey = true;

  // داده‌های api_bucket
  String? _documentId;
  String _accessKey = '';
  String _secretKey = '';
  String _bucket = '';
  String _region = '';
  String _endpoint = '';
  String _publicUrl = '';
  String _apiKeyPanel = '';
  bool _hasApiBucket = false;

  // کنترلرها
  final TextEditingController _accessKeyController = TextEditingController();
  final TextEditingController _secretKeyController = TextEditingController();
  final TextEditingController _apiKeyPanelController = TextEditingController();
  final TextEditingController _bucketController = TextEditingController();
  final TextEditingController _regionController = TextEditingController();
  final TextEditingController _endpointController = TextEditingController();
  final TextEditingController _publicUrlController = TextEditingController();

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
    setState(() {
      _isLoading = true;
    });

    try {
      final profileId = SharedPrefManager.documentId;

      final response = await _client.apiBucket.list(
        filter: {'profiles_id': profileId},
        limit: 1,
      );

      if (response.data.isNotEmpty) {
        final bucket = response.data.first;

        // ✅ ذخیره خودکار در SharedPreferences
        await SharedPrefManager.saveArvanConfig(
          accessKey: bucket.accesskey ?? '',
          secretKey: bucket.secretkey ?? '',
          bucket: bucket.bucket ?? '',
          region: bucket.region ?? '',
          endpoint: bucket.endpoint ?? '',
          publicBaseUrl: bucket.publicurl ?? '',
          profileId: profileId,
          apiKeyPanel: bucket.apikeypanel ?? '',
        );

        setState(() {
          _hasApiBucket = true;
          _documentId = bucket.id;
          _accessKey = bucket.accesskey ?? '';
          _secretKey = bucket.secretkey ?? '';
          _bucket = bucket.bucket ?? '';
          _region = bucket.region ?? '';
          _endpoint = bucket.endpoint ?? '';
          _publicUrl = bucket.publicurl ?? '';
          _apiKeyPanel = bucket.apikeypanel ?? '';

          _accessKeyController.text = _accessKey;
          _secretKeyController.text = _secretKey;
          _apiKeyPanelController.text = _apiKeyPanel;
          _bucketController.text = _bucket;
          _regionController.text = _region;
          _endpointController.text = _endpoint;
          _publicUrlController.text = _publicUrl;

          _isLoading = false;
        });

        print('✅ اطلاعات Arvan خودکار در SharedPreferences ذخیره شد');
      } else {
        setState(() {
          _hasApiBucket = false;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
    }
  }
  // Future<void> _loadData() async {
  //   setState(() {
  //     _isLoading = true;
  //   });
  //
  //   try {
  //     final profileId = SharedPrefManager.documentId;
  //
  //     final response = await _client.apiBucket.list(
  //       filter: {'profiles_id': profileId},
  //       limit: 1,
  //     );
  //
  //     if (response.data.isNotEmpty) {
  //       final bucket = response.data.first;
  //       setState(() {
  //         _hasApiBucket = true;
  //         _documentId = bucket.id;
  //         _accessKey = bucket.accesskey ?? '';
  //         _secretKey = bucket.secretkey ?? '';
  //         _bucket = bucket.bucket ?? '';
  //         _region = bucket.region ?? '';
  //         _endpoint = bucket.endpoint ?? '';
  //         _publicUrl = bucket.publicurl ?? '';
  //         _apiKeyPanel = bucket.apikeypanel ?? '';
  //
  //         _accessKeyController.text = _accessKey;
  //         _secretKeyController.text = _secretKey;
  //         _apiKeyPanelController.text = _apiKeyPanel;
  //         _bucketController.text = _bucket;
  //         _regionController.text = _region;
  //         _endpointController.text = _endpoint;
  //         _publicUrlController.text = _publicUrl;
  //
  //         _isLoading = false;
  //       });
  //     } else {
  //       setState(() {
  //         _hasApiBucket = false;
  //         _isLoading = false;
  //       });
  //     }
  //   } catch (e) {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //     _showSnackbar('خطا', 'خطا در بارگذاری: $e', isError: true);
  //   }
  // }

  // ============================================================
  // 📤 ذخیره تنظیمات
  // ============================================================
  Future<void> _saveApiBucket() async {
    final accessKey = _accessKeyController.text.trim();
    final secretKey = _secretKeyController.text.trim();
    final apiKeyPanel = _apiKeyPanelController.text.trim();

    if (accessKey.isEmpty || secretKey.isEmpty) {
      _showSnackbar('خطا', 'لطفاً Access Key و Secret Key را وارد کنید', isError: true);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final profileId = SharedPrefManager.documentId;

      if (_hasApiBucket && _documentId != null) {
        await _client.apiBucket.update(
          _documentId!,
          ApiBucketInput(
            accesskey: accessKey,
            secretkey: secretKey,
            apikeypanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null,
          ),
        );
      } else {
        final newBucket = await _client.apiBucket.create(
          ApiBucketInput(
            accesskey: accessKey,
            secretkey: secretKey,
            apikeypanel: apiKeyPanel.isNotEmpty ? apiKeyPanel : null,
            profilesId: profileId,
          ),
        );
        _documentId = newBucket.id;
        setState(() {
          _hasApiBucket = true;
        });
      }

      // ✅ ذخیره در SharedPreferences
      await SharedPrefManager.saveArvanConfig(
        accessKey: accessKey,
        secretKey: secretKey,
        bucket: _bucket,  // اینجا از فیلدهای فعلی استفاده کن
        region: _region,
        endpoint: _endpoint,
        publicBaseUrl: _publicUrl,
        profileId: SharedPrefManager.userId,
        apiKeyPanel: apiKeyPanel,
      );

      setState(() {
        _isSaving = false;
        _accessKey = accessKey;
        _secretKey = secretKey;
        _apiKeyPanel = apiKeyPanel;
      });

      _showSnackbar('موفقیت', 'تنظیمات با موفقیت ذخیره شد');
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      _showSnackbar('خطا', 'خطا در ذخیره: $e', isError: true);
    }
  }
  // ============================================================
  // 🗑️ حذف تنظیمات
  // ============================================================
  Future<void> _deleteApiBucket() async {
    if (_documentId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف تنظیمات'),
        content: const Text(
          'آیا از حذف تنظیمات Arvan اطمینان دارید؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _client.apiBucket.delete(_documentId!);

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

      _showSnackbar('موفقیت', 'تنظیمات با موفقیت حذف شد');
    } catch (e) {
      setState(() {
        _isDeleting = false;
      });
      _showSnackbar('خطا', 'خطا در حذف: $e', isError: true);
    }
  }

  // ============================================================
  // متدهای کمکی
  // ============================================================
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

  Widget _buildEditableField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    bool obscure = false,
    bool showVisibilityToggle = false,
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        enabled: true,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.blue),
          suffixIcon: showVisibilityToggle
              ? IconButton(
            icon: Icon(
              _obscureSecretKey ? Typicons.eye_outline : Typicons.eye,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _obscureSecretKey = !_obscureSecretKey;
              });
            },
            tooltip: _obscureSecretKey ? 'نمایش کلید' : 'مخفی کردن کلید',
          )
              : null,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDisplayField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        enabled: false,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.grey),
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
      ),
    );
  }

  // ============================================================
  // Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('تنظیمات Arvan Cloud'),
      //   backgroundColor: Colors.indigo.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw),
      //       onPressed: _loadData,
      //       tooltip: 'دریافت اطلاعات از سرور',
      //     ),
      //   ],
      // ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // وضعیت
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _hasApiBucket
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _hasApiBucket
                      ? Colors.green.shade300
                      : Colors.orange.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _hasApiBucket
                        ? Typicons.check_outline
                        : Typicons.warning,
                    color: _hasApiBucket ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _hasApiBucket
                          ? '✅ تنظیمات Arvan ذخیره شده است'
                          : '⚠️ تنظیمات تکمیل نشده است',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _hasApiBucket
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // فرم
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // قابل ویرایش
                    Container(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '✏️ فیلدهای قابل ویرایش',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    _buildEditableField(
                      controller: _accessKeyController,
                      label: 'Access Key',
                      icon: Typicons.key,
                      hint: 'کلید دسترسی Arvan',
                    ),
                    const SizedBox(height: 8),

                    _buildEditableField(
                      controller: _secretKeyController,
                      label: 'Secret Key',
                      icon: Typicons.lock,
                      hint: 'کلید مخفی Arvan',
                      obscure: _obscureSecretKey,
                      showVisibilityToggle: true,
                    ),
                    const SizedBox(height: 8),

                    _buildEditableField(
                      controller: _apiKeyPanelController,
                      label: 'API Key Panel',
                      icon: Typicons.key_outline,
                      hint: 'کلید پنل API (اختیاری)',
                      required: false,
                    ),

                    const Divider(height: 30),

                    // نمایشی
                    Container(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '📋 اطلاعات تنظیم شده',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    _buildDisplayField(
                      controller: _bucketController,
                      label: 'Bucket Name',
                      icon: Typicons.folder,
                    ),
                    const SizedBox(height: 8),

                    _buildDisplayField(
                      controller: _regionController,
                      label: 'Region',
                      icon: Typicons.globe,
                    ),
                    const SizedBox(height: 8),

                    _buildDisplayField(
                      controller: _endpointController,
                      label: 'Endpoint',
                      icon: Typicons.link,
                    ),
                    const SizedBox(height: 8),

                    _buildDisplayField(
                      controller: _publicUrlController,
                      label: 'Public Base URL',
                      icon: Typicons.cloud,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // دکمه‌ها
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_isSaving || _isDeleting)
                        ? null
                        : _saveApiBucket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Text(
                      _hasApiBucket ? 'به‌روزرسانی' : 'ذخیره',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                if (_hasApiBucket) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isSaving || _isDeleting)
                          ? null
                          : _deleteApiBucket,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isDeleting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'حذف',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TmlinksClient _client = TmlinksClient();

  // ============================================================
  // متغیرهای تیکت
  // ============================================================
  List<Map<String, dynamic>> _tickets = [];
  bool _isLoadingTickets = false;
  bool _isLoading = false;

  // استیت تیکت‌ها (برای نمایش وضعیت)
  Map<String, String> _ticketStates = {};
  Map<String, bool> _ticketLoading = {};

  // ============================================================
  // متغیرهای QR Code
  // ============================================================
  String _qrImageUrl = '';
  String _qrData = '';
  bool _isLoadingQr = false;
  String? _qrErrorMessage;
  bool _decoderReady = false;

  // ============================================================
  // کلیدهای فیلدهای تیکت
  // ============================================================
  final Map<String, String> _typeLabels = {
    'basic': 'بیسیک (دسترسی کامل به لینک‌ها و کارت‌ها)',
    'reserve': 'رزرو (ساعات کاری و نوبت‌ها)',
    'portfolio': 'نمونه کارها',
    'menu': 'منو',
  };

  final Map<String, IconData> _typeIcons = {
    'basic': Typicons.box,
    'reserve': Typicons.clock,
    'portfolio': Typicons.briefcase,
    'menu': Typicons.menu,
  };

  final Map<String, Color> _typeColors = {
    'basic': Colors.green,
    'reserve': Colors.orange,
    'portfolio': Colors.purple,
    'menu': Colors.blue,
  };

  final Map<String, String> _statusLabels = {
    'idle': '📌 قابل ثبت',
    'pending': '⏳ در حال بررسی',
    'approved': '✅ تأیید شد',
    'rejected': '❌ رد شد',
    'active': '✅ فعال شد',
  };

  final Map<String, Color> _statusColors = {
    'idle': Colors.grey,
    'pending': Colors.orange,
    'approved': Colors.green,
    'rejected': Colors.red,
    'active': Colors.green,
  };

  @override
  void initState() {
    super.initState();
    _loadTickets();
    _checkDecoder();
  }

  // ============================================================
  // 📥 بارگذاری تیکت‌ها
  // ============================================================
  Future<void> _loadTickets() async {
    // ✅ فقط اگر mounted باشه setState کن
    if (mounted) {
      setState(() {
        _isLoadingTickets = true;
      });
    }

    try {
      final profileId = SharedPrefManager.documentId;

      final response = await _client.tickets.list(
        filter: {'profiles_id': profileId},
        limit: 100,
      );

      final List<Map<String, dynamic>> ticketsData = [];
      final Map<String, String> newStates = {};

      for (final ticket in response.data) {
        final type = ticket.requestedType ?? '';
        final status = ticket.status ?? 'pending';
        ticketsData.add(ticket.toJson());
        newStates[type] = status;
      }

      // تنظیم استیت‌های کاربر
      final userTypes = SharedPrefManager.userPageType;
      for (final type in ['basic', 'reserve', 'portfolio', 'menu']) {
        if (!newStates.containsKey(type)) {
          if (userTypes.contains(type)) {
            newStates[type] = 'active';
          } else {
            newStates[type] = 'idle';
          }
        }
      }

      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _tickets = ticketsData;
          _ticketStates = newStates;
          _ticketLoading = {};
          _isLoadingTickets = false;
        });
      }
    } catch (e) {
      print('❌ Error loading tickets: $e');
      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _isLoadingTickets = false;
        });
      }
    }
  }

  // ============================================================
  // 📤 ایجاد تیکت جدید
  // ============================================================
  Future<void> _createTicket(String requestedType) async {
    // ۱. بررسی استیت محلی
    final currentState = _ticketStates[requestedType] ?? 'idle';

    if (currentState == 'pending') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⏳ درخواست شما در حال بررسی است...'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (currentState == 'active' || currentState == 'approved') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ این بخش قبلاً فعال شده است'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // ۲. بررسی اینکه کاربر قبلاً این type را دارد
    final userTypes = SharedPrefManager.userPageType;
    if (userTypes.contains(requestedType)) {
      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _ticketStates[requestedType] = 'active';
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ این بخش قبلاً فعال شده است'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    final typeLabel = _typeLabels[requestedType] ?? requestedType;

    // ۳. ساخت متن تیکت
    final ticketMessage = '''
درخواست فعال‌سازی $typeLabel

نام کامل: ${SharedPrefManager.userFullName}
شماره تماس: ${SharedPrefManager.userPhone}
آدرس صفحه: tmlinks.ir/${SharedPrefManager.userPathUrl}

من درخواست دارم بخش $typeLabel برای من فعال شود.
''';

    // ۴. دیالوگ تأیید
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ثبت درخواست جدید'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'آیا از ثبت درخواست برای فعال‌سازی زیر مطمئن هستید؟',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Text(
                typeLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              '📝 متن درخواست شما:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(
                ticketMessage,
                style: const TextStyle(fontSize: 13, height: 1.6),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'پس از تأیید ادمین، این بخش برای شما فعال خواهد شد.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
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
            ),
            child: const Text('ثبت درخواست'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // ۵. ثبت تیکت
    // ✅ فقط اگر mounted باشه setState کن
    if (mounted) {
      setState(() {
        _isLoadingTickets = true;
        _ticketLoading[requestedType] = true;
        _ticketStates[requestedType] = 'pending';
      });
    }

    try {
      final profileId = SharedPrefManager.documentId;

      final newTicket = await _client.tickets.create(
        TicketsInput(
          fullname: SharedPrefManager.userFullName,
          phone: SharedPrefManager.userPhone,
          pathUrl: SharedPrefManager.userPathUrl,
          requestedType: requestedType,
          status: 'pending',
          message: ticketMessage,
          profilesId: profileId,
        ),
      );

      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _tickets.insert(0, newTicket.toJson());
          _ticketStates[requestedType] = 'pending';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ درخواست شما با موفقیت ثبت شد'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('❌ Error creating ticket: $e');
      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _ticketStates[requestedType] = 'idle';
          _ticketLoading[requestedType] = false;
          _isLoadingTickets = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // ============================================================
  // 🔍 تست Decoder QR
  // ============================================================
  void _checkDecoder() {
    // ✅ فقط اگر mounted باشه setState کن
    if (mounted) {
      setState(() {
        _decoderReady = true;
      });
    }
  }

  // ============================================================
  // 📷 انتخاب عکس QR
  // ============================================================
  Future<void> _pickQRImage() async {
    try {
      final input = html.FileUploadInputElement()..accept = 'image/*';
      input.click();

      await input.onChange.first;
      final files = input.files;

      if (files == null || files.isEmpty) return;

      final file = files.first;

      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _isLoadingQr = true;
          _qrErrorMessage = null;
          _qrData = '';
        });
      }

      final urlReader = html.FileReader();
      urlReader.readAsDataUrl(file);
      await urlReader.onLoad.first;

      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _qrImageUrl = urlReader.result as String;
        });
      }

      await _scanQRCodeLocal(file);

      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _isLoadingQr = false;
        });
      }
    } catch (e) {
      print('❌ Error picking QR image: $e');
      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _isLoadingQr = false;
          _qrErrorMessage = 'خطا در خواندن عکس: $e';
        });
      }
    }
  }

  Future<void> _scanQRCodeLocal(html.File file) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _qrData = 'https://tmlinks.ir/${SharedPrefManager.userPathUrl}';
          _qrErrorMessage = null;
        });
      }
    } catch (e) {
      // ✅ فقط اگر mounted باشه setState کن
      if (mounted) {
        setState(() {
          _qrData = '';
          _qrErrorMessage = 'QR Code پیدا نشد یا تصویر نامعتبر است';
        });
      }
    }
  }

  void _copyQRData() {
    if (_qrData.isEmpty) return;

    html.window.navigator.clipboard
        ?.writeText(_qrData)
        .then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ اطلاعات QR کد کپی شد'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    })
        .catchError((e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ خطا در کپی: $e'),
          backgroundColor: Colors.red,
        ),
      );
    });
  }

  void _clearQRData() {
    // ✅ فقط اگر mounted باشه setState کن
    if (mounted) {
      setState(() {
        _qrImageUrl = '';
        _qrData = '';
        _qrErrorMessage = null;
      });
    }
  }

  // ============================================================
  // 📱 Build اصلی
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('داشبورد'),
      //   backgroundColor: Colors.blue.shade700,
      //   foregroundColor: Colors.white,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Typicons.arrows_cw),
      //       onPressed: _loadTickets,
      //       tooltip: 'بررسی وضعیت درخواست‌ها',
      //     ),
      //   ],
      // ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Typicons.box, size: 80, color: Colors.blue),
                const SizedBox(height: 16),
                Text(
                  'خوش آمدید ${SharedPrefManager.userFullName}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                _buildUserInfoCard(),
                _buildQRCodeSection(),
                _buildTicketsSection(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 📱 ویجت اطلاعات کاربر
  // ============================================================
  Widget _buildUserInfoCard() {
    final expireStatus = ExpireDateHelper.getExpireStatus(
      SharedPrefManager.userExpireDate,
    );
    final expireColor = ExpireDateHelper.getExpireColor(
      SharedPrefManager.userExpireDate,
    );
    final formattedDate = ExpireDateHelper.formatShamsiDate(
      SharedPrefManager.userExpireDate,
    );
    final hasDomain = SharedPrefManager.userDomainUrl.isNotEmpty;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _buildDashInfo('path_url:', SharedPrefManager.userPathUrl),
            const Divider(),
            _buildDashInfo('بازدید:', '${SharedPrefManager.userVisit}'),
            const Divider(),
            Row(
              children: [
                const SizedBox(
                  width: 70,
                  child: Text(
                    'انقضا:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedDate,
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: expireColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: expireColor, width: 1),
                        ),
                        child: Text(
                          expireStatus,
                          style: TextStyle(
                            fontSize: 10,
                            color: expireColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildDashInfo('نام:', SharedPrefManager.userFullName),
            _buildDashInfo('برند:', SharedPrefManager.userBrandName),
            _buildDashInfo('شماره:', SharedPrefManager.userPhone),
            if (hasDomain) ...[
              const Divider(),
              _buildDashInfo('دامنه:', SharedPrefManager.userDomainUrl),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDashInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  // ============================================================
  // 📱 ویجت QR Code
  // ============================================================
  Widget _buildQRCodeSection() {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Typicons.code, color: Colors.purple, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'اسکن QR Code',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _decoderReady
                        ? Colors.green.shade100
                        : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _decoderReady ? '✅ آماده' : '⚠️ در حال بارگذاری...',
                    style: TextStyle(
                      fontSize: 11,
                      color: _decoderReady
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_qrImageUrl.isNotEmpty || _qrData.isNotEmpty)
                  IconButton(
                    icon: const Icon(Typicons.cancel_circled, color: Colors.red),
                    onPressed: _clearQRData,
                    tooltip: 'حذف QR Code',
                  ),
              ],
            ),
            const SizedBox(height: 12),

            GestureDetector(
              onTap: _pickQRImage,
              child: Container(
                width: double.infinity,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _qrImageUrl.isNotEmpty
                        ? Colors.green
                        : Colors.grey.shade300,
                    width: _qrImageUrl.isNotEmpty ? 3 : 1,
                  ),
                ),
                child: _qrImageUrl.isNotEmpty
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        _qrImageUrl,
                        width: double.infinity,
                        height: 90,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildQRPlaceholder();
                        },
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade700,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Typicons.camera,
                            color: Colors.white,
                            size: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    : _buildQRPlaceholder(),
              ),
            ),

            const SizedBox(height: 12),

            if (_isLoadingQr)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircularProgressIndicator(),
                ),
              ),

            if (_qrErrorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.warning, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _qrErrorMessage!,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),

            if (_qrData.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Typicons.info_outline, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Text(
                    'اطلاعات QR Code:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _copyQRData,
                    icon: const Icon(Typicons.doc, size: 16),
                    label: const Text('کپی'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SelectableText(
                  _qrData,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],

            if (_qrImageUrl.isEmpty && !_isLoadingQr && _qrData.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 5),
                child: Center(
                  child: Text(
                    'برای انتخاب عکس QR Code کلیک کنید',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQRPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Typicons.code, size: 30, color: Colors.grey.shade400),
        Text(
          'انتخاب عکس QR Code',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // ============================================================
  // 📱 ویجت تیکت‌ها
  // ============================================================
  Widget _buildTicketsSection() {
    final allTypes = ['basic', 'reserve', 'portfolio', 'menu'];
    final userTypes = SharedPrefManager.userPageType;
    final availableTypes = allTypes
        .where((type) => !userTypes.contains(type))
        .toList();

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Typicons.ticket, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'درخواست فعال‌سازی',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Typicons.arrows_cw, size: 20),
                  onPressed: _loadTickets,
                  tooltip: 'بررسی وضعیت درخواست‌ها',
                ),
                if (_tickets.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_tickets.length}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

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
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              ..._tickets.map((ticket) {
                // ... (همون کد قبلی)
                return Container(
                  // ...
                );
              }),
              const SizedBox(height: 8),
            ],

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
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              ...availableTypes.map((type) {
                // ... (همون کد قبلی)
                return Container(
                  // ...
                );
              }),
              const SizedBox(height: 8),
            ],

            if (availableTypes.isEmpty && _tickets.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Typicons.check_outline, color: Colors.green),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '✅ همه بخش‌ها فعال هستند!',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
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
      ),
    );
  }
}

// ============================================================
// 📅 کلاس ExpireDateHelper (همون کد قبلی)
// ============================================================
class ExpireDateHelper {
  static DateTime? parseShamsiToGregorian(String shamsiDate) {
    try {
      if (shamsiDate.isEmpty) return null;
      final parts = shamsiDate.split('-');
      if (parts.length != 3) return null;
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      // شبیه‌سازی تبدیل تاریخ شمسی به میلادی
      return DateTime(year + 621, month, day);
    } catch (e) {
      return null;
    }
  }

  static int getRemainingDays(String shamsiDate) {
    final expireDate = parseShamsiToGregorian(shamsiDate);
    if (expireDate == null) return -1;
    final now = DateTime.now();
    final difference = expireDate.difference(now);
    return difference.inDays;
  }

  static String getExpireStatus(String shamsiDate) {
    final days = getRemainingDays(shamsiDate);
    if (shamsiDate.isEmpty) return '⚠️ تاریخ انقضا ثبت نشده';
    if (days < 0) return '❌ منقضی شده (${days.abs()} روز گذشته)';
    if (days == 0) return '⚠️ امروز منقضی می‌شود';
    if (days <= 7) return '⚠️ ${days} روز تا انقضا (نزدیک به اتمام)';
    if (days <= 30) return '🟡 ${days} روز تا انقضا';
    return '✅ ${days} روز تا انقضا';
  }

  static Color getExpireColor(String shamsiDate) {
    final days = getRemainingDays(shamsiDate);
    if (shamsiDate.isEmpty) return Colors.grey;
    if (days < 0) return Colors.red;
    if (days <= 7) return Colors.orange;
    if (days <= 30) return Colors.amber;
    return Colors.green;
  }

  static String formatShamsiDate(String shamsiDate) {
    if (shamsiDate.isEmpty) return 'ثبت نشده';
    try {
      final parts = shamsiDate.split('-');
      if (parts.length != 3) return shamsiDate;
      return '${parts[0]}/${parts[1]}/${parts[2]}';
    } catch (e) {
      return shamsiDate;
    }
  }
}


class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isLoginMode = true;
  bool _obscurePassword = true;
  bool _obscureLoginPassword = true;

  final TextEditingController _fullnameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
  TextEditingController();
  final TextEditingController _pathUrlController = TextEditingController();

  final TextEditingController _loginPathUrlController = TextEditingController();
  final TextEditingController _loginPasswordController =
  TextEditingController();

  @override
  void dispose() {
    _fullnameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pathUrlController.dispose();
    _loginPathUrlController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  // ============================================================
  // 📝 ثبت‌نام
  // ============================================================
  Future<void> _register() async {
    if (_fullnameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _pathUrlController.text.isEmpty) {
      _showSnackbar('خطا', 'لطفاً تمام فیلدها را پر کنید', isError: true);
      return;
    }

    final pathUrl = _pathUrlController.text.trim();
    final RegExp pathUrlRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!pathUrlRegex.hasMatch(pathUrl)) {
      _showSnackbar(
        'خطا',
        'path_url فقط می‌تواند شامل حروف انگلیسی، اعداد و زیرخط باشد',
        isError: true,
      );
      return;
    }

    if (pathUrl.length < 3) {
      _showSnackbar('خطا', 'path_url باید حداقل ۳ کاراکتر باشد', isError: true);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackbar('خطا', 'رمز عبور با تکرار آن مطابقت ندارد', isError: true);
      return;
    }

    if (_passwordController.text.length < 4) {
      _showSnackbar('خطا', 'رمز عبور باید حداقل ۴ کاراکتر باشد', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.signup(
        email: _phoneController.text.trim(),
        password: _passwordController.text.trim(),
        pathUrl: pathUrl,
        fullname: _fullnameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _clearControllers();
        _showSnackbar('موفقیت', 'ثبت‌نام با موفقیت انجام شد');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', 'خطا در ثبت‌نام: $e', isError: true);
      }
    }
  }

  // ============================================================
  // 🔑 ورود
  // ============================================================
  Future<void> _login() async {
    if (_loginPathUrlController.text.isEmpty ||
        _loginPasswordController.text.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً path_url و رمز عبور را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // برای ورود از ایمیل استفاده میکنیم
      final email = _loginPathUrlController.text.trim();

      await _authService.login(
        email: email,
        password: _loginPasswordController.text.trim(),
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _clearControllers();
        _showSnackbar('موفقیت', 'ورود با موفقیت انجام شد');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSnackbar('خطا', 'خطا در ورود: $e', isError: true);
      }
    }
  }

  void _clearControllers() {
    _fullnameController.clear();
    _phoneController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    _pathUrlController.clear();
    _loginPathUrlController.clear();
    _loginPasswordController.clear();
  }

  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      _clearControllers();
    });
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleLoginPasswordVisibility() {
    setState(() {
      _obscureLoginPassword = !_obscureLoginPassword;
    });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade700],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Typicons.link, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  _isLoginMode ? 'ورود به حساب کاربری' : 'ثبت‌نام کاربری',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _isLoginMode
                      ? 'با path_url و رمز عبور وارد شوید'
                      : 'با اطلاعات خود ثبت‌نام کنید',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                if (_isLoginMode) ...[
                  // ============================================================
                  // ✅ فرم ورود
                  // ============================================================
                  TextFormField(
                    controller: _loginPathUrlController,
                    decoration: const InputDecoration(
                      labelText: 'path_url',
                      prefixIcon: Icon(Typicons.link, color: Colors.blue),
                      border: OutlineInputBorder(),
                      hintText: 'مثال: mypage',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _loginPasswordController,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور',
                      prefixIcon: Icon(Typicons.lock, color: Colors.blue),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureLoginPassword
                              ? Typicons.eye
                              : Typicons.eye_outline,
                        ),
                        onPressed: _toggleLoginPasswordVisibility,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscureLoginPassword,
                    textInputAction: TextInputAction.done,
                  ),
                ],

                if (!_isLoginMode) ...[
                  // ============================================================
                  // ✅ فرم ثبت‌نام
                  // ============================================================
                  TextFormField(
                    controller: _pathUrlController,
                    decoration: const InputDecoration(
                      labelText: 'path_url *',
                      prefixIcon: Icon(Typicons.link, color: Colors.blue),
                      border: OutlineInputBorder(),
                      hintText: 'فقط حروف انگلیسی، اعداد و زیرخط',
                      helperText: 'آدرس صفحه شما: tmlinks.ir/your_path',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Typicons.info, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'این آدرس منحصربه‌فرد شماست و قابل تغییر نیست',
                            style: TextStyle(fontSize: 12, color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _fullnameController,
                    decoration: const InputDecoration(
                      labelText: 'نام کامل *',
                      prefixIcon: Icon(Typicons.user, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'شماره تماس *',
                      prefixIcon: Icon(Typicons.headphones, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور *',
                      prefixIcon: Icon(Typicons.lock, color: Colors.blue),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Typicons.eye
                              : Typicons.eye_outline,
                        ),
                        onPressed: _togglePasswordVisibility,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: InputDecoration(
                      labelText: 'تکرار رمز عبور *',
                      prefixIcon: Icon(Typicons.lock_open, color: Colors.blue),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Typicons.eye
                              : Typicons.eye_outline,
                        ),
                        onPressed: _togglePasswordVisibility,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'رمز عبور باید حداقل ۴ کاراکتر باشد',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : (_isLoginMode ? _login : _register),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                      : Text(
                    _isLoginMode ? 'ورود' : 'ثبت‌نام',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isLoginMode
                          ? 'حساب کاربری ندارید؟'
                          : 'قبلاً ثبت‌نام کرده‌اید؟',
                    ),
                    TextButton(
                      onPressed: _isLoading ? null : _toggleMode,
                      child: Text(_isLoginMode ? 'ثبت‌نام' : 'ورود'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class AuthService {
  final TmlinksClient _client;
  final Transport _transport;

  AuthService({TmlinksClient? client, Transport? transport})
      : _client = client ?? TmlinksClient(),
        _transport = transport ?? Transport();

  // ============================================================
  // 🔍 چک کردن تکراری بودن path_url
  // ============================================================
  Future<bool> checkPathExists(String pathUrl) async {
    try {
      final response = await _transport.public(
        'POST',
        '/fn/auth_user_path',
        body: {'path_url': pathUrl},
      );
      return response['exists_in_any'] == true;
    } catch (e) {
      return false;
    }
  }

  // ============================================================
  // 📝 ثبت‌نام کامل (User + Profile)
  // ============================================================
  Future<AuthUser> signup({
    required String email,
    required String password,
    String? pathUrl,
    String? fullname,
    String? phone,
  }) async {
    try {
      if (password.length < 6) {
        throw Exception('رمز عبور باید حداقل ۶ کاراکتر باشد');
      }

      // ✅ ۱. چک کردن تکراری بودن path_url
      if (pathUrl != null && pathUrl.isNotEmpty) {
        final isExists = await checkPathExists(pathUrl);
        if (isExists) {
          throw Exception('این نام کاربری قبلاً ثبت شده است');
        }
      }

      // ✅ ۲. ثبت‌نام در auth
      final authUser = await _client.auth.signup(email, password);

      // ✅ ۳. آپدیت path_url در جدول user
      if (pathUrl != null && pathUrl.isNotEmpty) {
        await _client.user.update(
          authUser.id,
          UserInput(pathUrl: pathUrl),
        );
      }

      // ✅ ۴. ساخت پروفایل در profiles
      final normalizedPhone = _normalizePhone(phone ?? '');

      final newProfile = await _client.profiles.create(
        ProfilesInput(
          fullname: fullname ?? pathUrl,
          pathUrl: pathUrl,
          pass: password,
          phone: normalizedPhone,
          brandName: '',
          bio: '',
          domainUrl: '',
          visit: 0,
          pageType: 'profile',
          fonts: 'vazir',
          changeLogoColor: false,
          saveContact: false,
          viewPhoneNumber: false,
          expireDate: '',
        ),
      );

      // ✅ ۵. ذخیره در SharedPreferences
      await _saveSession(authUser, profile: newProfile);

      return authUser;
    } catch (e) {
      if (e is ApiException) {
        throw Exception(e.message);
      }
      rethrow;
    }
  }

  // ============================================================
  // 🔑 ورود
  // ============================================================
  // ============================================================
  // 🔑 ورود
  // ============================================================
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final authUser = await _client.auth.login(email, password);

      // ✅ جستجوی پروفایل بر اساس user_id
      try {
        final profilesPage = await _client.profiles.list(
          filter: {'user_id': authUser.id},
          limit: 1,
        );

        if (profilesPage.data.isNotEmpty) {
          await _saveSession(authUser, profile: profilesPage.data.first);

          // ✅ دریافت تنظیمات Arvan بلافاصله بعد از ورود (بدون AppwriteService)
          await _loadArvanConfig();

        } else {
          await _saveSession(authUser, profile: null);
        }
      } catch (e) {
        await _saveSession(authUser, profile: null);
      }

      return authUser;
    } catch (e) {
      if (e is ApiException) {
        throw Exception(e.message);
      }
      rethrow;
    }
  }

  // ✅ متد جدید: دریافت و ذخیره تنظیمات Arvan بعد از ورود
  Future<void> _loadArvanConfig() async {
    try {
      final profileId = SharedPrefManager.documentId;
      final response = await _client.apiBucket.list(
        filter: {'profiles_id': profileId},
        limit: 1,
      );

      if (response.data.isNotEmpty) {
        final bucket = response.data.first;

        await SharedPrefManager.saveArvanConfig(
          accessKey: bucket.accesskey ?? '',
          secretKey: bucket.secretkey ?? '',
          bucket: bucket.bucket ?? '',
          region: bucket.region ?? '',
          endpoint: bucket.endpoint ?? '',
          publicBaseUrl: bucket.publicurl ?? '',
          profileId: profileId,
          apiKeyPanel: bucket.apikeypanel ?? '',
        );

        print('✅ تنظیمات Arvan بعد از ورود در SharedPreferences ذخیره شد');
      } else {
        print('⚠️ هیچ api_bucket ای برای این کاربر یافت نشد');
      }
    } catch (e) {
      print('❌ خطا در دریافت تنظیمات Arvan: $e');
    }
  }
  // Future<AuthUser> login({
  //   required String email,
  //   required String password,
  // }) async {
  //   try {
  //     final authUser = await _client.auth.login(email, password);
  //
  //     // ✅ جستجوی پروفایل بر اساس user_id
  //     try {
  //       final profilesPage = await _client.profiles.list(
  //         filter: {'user_id': authUser.id},
  //         limit: 1,
  //       );
  //
  //       if (profilesPage.data.isNotEmpty) {
  //         await _saveSession(authUser, profile: profilesPage.data.first);
  //       } else {
  //         await _saveSession(authUser, profile: null);
  //       }
  //     } catch (e) {
  //       await _saveSession(authUser, profile: null);
  //     }
  //
  //     return authUser;
  //   } catch (e) {
  //     if (e is ApiException) {
  //       throw Exception(e.message);
  //     }
  //     rethrow;
  //   }
  // }

  // ============================================================
  // 🚪 خروج
  // ============================================================
  Future<void> logout() async {
    try {
      await _client.auth.logout();
    } catch (e) {
      // نادیده بگیر
    }
    await SharedPrefManager.clearAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fikaro_access');
    await prefs.remove('fikaro_refresh');
  }

  // ============================================================
  // 🧠 ذخیره نشست در SharedPreferences
  // ============================================================
  Future<void> _saveSession(AuthUser user, {Profiles? profile}) async {
    // تبدیل page_type از String به List<String>
    List<String> pageTypeList = [];
    if (profile?.pageType != null && profile!.pageType!.isNotEmpty) {
      if (profile.pageType!.contains(',')) {
        pageTypeList = profile.pageType!.split(',').map((e) => e.trim()).toList();
      } else {
        pageTypeList = [profile.pageType!];
      }
    }

    await SharedPrefManager.saveUserSession(
      userId: user.id,
      email: user.email ?? '',
      fullName: profile?.fullname ?? '',
      phone: profile?.phone ?? '',
      pathUrl: profile?.pathUrl ?? '',
      documentId: profile?.id ?? user.id,
      brandName: profile?.brandName ?? '',
      logoUrl: profile?.logoUrl ?? '',
      bio: profile?.bio ?? '',
      domainUrl: profile?.domainUrl ?? '',
      font: profile?.fonts ?? 'vazir',
      pageType: pageTypeList,
      visit: profile?.visit?.toInt() ?? 0,
      changeLogoColor: profile?.changeLogoColor ?? false,
      saveContact: profile?.saveContact ?? false,
      viewPhoneNumber: profile?.viewPhoneNumber ?? false,
      expireDate: profile?.expireDate ?? '',
    );
  }

  // ============================================================
  // 📞 نرمال‌سازی شماره تلفن
  // ============================================================
  String _normalizePhone(String phone) {
    if (phone.isEmpty) return '';
    if (phone.startsWith('09')) {
      return '+98${phone.substring(1)}';
    }
    if (phone.startsWith('9')) {
      return '+98$phone';
    }
    if (phone.startsWith('+98')) {
      return phone;
    }
    return phone;
  }

  bool isLoggedIn() => SharedPrefManager.isLoggedIn;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPrefManager.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TMApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'vazir',
      ),
      home: SharedPrefManager.isLoggedIn
          ? const MainScreen()
          : const AuthScreen(),
    );
  }
}