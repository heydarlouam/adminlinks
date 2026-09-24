import 'dart:async';

import 'package:adminlinks/admin/CertificatesScreen.dart';
import 'package:adminlinks/admin/api_bucket.dart';
import 'package:adminlinks/admin/auth_login.dart';
import 'package:adminlinks/admin/banner.dart';
import 'package:adminlinks/admin/card_bank.dart';
import 'package:adminlinks/admin/dashboard.dart';
import 'package:adminlinks/admin/link/links_screen.dart';
import 'package:adminlinks/admin/menu_portfolio/Portfolio.dart';
import 'package:adminlinks/admin/menu_portfolio/menu.dart';
import 'package:adminlinks/admin/profile.dart';
import 'package:adminlinks/admin/seo_profile.dart';
import 'package:adminlinks/admin/service/offline.dart';
import 'package:adminlinks/admin/service/online.dart';
import 'package:adminlinks/admin/workinghours_appointments/appointments.dart';
import 'package:adminlinks/admin/workinghours_appointments/working_hours.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _checkAndLoadApiBucket();
  }

  Future<void> _checkAndLoadApiBucket() async {
    try {
      final userPageTypes = SharedPrefManager.userPageType;
      if (userPageTypes.contains('menu') ||
          userPageTypes.contains('portfolio')) {
        final apiBucket = await AppwriteService.getApiBucket(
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
        }
      }
    } catch (e) {
      print('❌ MainScreen: Error loading api_bucket: $e');
    }
  }

  List<Map<String, dynamic>> get _menuItems {
    final userPageTypes = SharedPrefManager.userPageType;
    final hasDomain = SharedPrefManager.userDomainUrl.isNotEmpty;

    final items = <Map<String, dynamic>>[
      {
        'key': 'dashboard',
        'icon': Typicons.box,
        'label': 'داشبورد',
        'subtitle': 'نمای کلی حساب',
        'color': const Color(0xFF3949AB),
      },
      {
        'key': 'profile',
        'icon': Typicons.user,
        'label': 'پروفایل',
        'subtitle': 'اطلاعات شخصی',
        'color': const Color(0xFF00796B),
      },
      {
        'key': 'links',
        'icon': Typicons.link,
        'label': 'لینک‌ها',
        'subtitle': 'مدیریت لینک‌ها',
        'color': const Color(0xFF3949AB),
      },
      {
        'key': 'cards',
        'icon': Typicons.credit_card,
        'label': 'کارت‌ها',
        'subtitle': 'کارت‌های بانکی',
        'color': const Color(0xFFFFA000),
      },
      {
        'key': 'banners',
        'icon': Typicons.picture,
        'label': 'بنرها',
        'subtitle': 'مدیریت بنرها',
        'color': const Color(0xFFD81B60),
      },
      {
        'key': 'certificates',
        'icon': Typicons.certificate,
        'label': 'مجوزها',
        'subtitle': 'مجوزهای کسب‌وکار',
        'color': const Color(0xFF00897B),
      },
    ];

    if (userPageTypes.contains('menu')) {
      items.add({
        'key': 'menu',
        'icon': Typicons.menu,
        'label': 'منوها',
        'subtitle': 'منوی محصولات',
        'color': const Color(0xFF0288D1),
      });
    }

    if (userPageTypes.contains('portfolio')) {
      items.add({
        'key': 'portfolio',
        'icon': Typicons.briefcase,
        'label': 'نمونه کارها',
        'subtitle': 'گالری نمونه کار',
        'color': const Color(0xFF7B1FA2),
      });
    }

    if (userPageTypes.contains('reserve')) {
      items.add({
        'key': 'working_hours',
        'icon': Typicons.clock,
        'label': 'ساعات کاری',
        'subtitle': 'تنظیم ساعات',
        'color': const Color(0xFFF57C00),
      });
      items.add({
        'key': 'appointments',
        'icon': Typicons.calendar,
        'label': 'نوبت‌ها',
        'subtitle': 'مدیریت نوبت‌ها',
        'color': const Color(0xFFE64A19),
      });
    }

    items.add({
      'key': 'seo',
      'icon': Typicons.flow_parallel,
      'label': 'سئو پروفایل',
      'subtitle': 'بهینه‌سازی جستجو',
      'color': const Color(0xFF3F51B5),
    });

    if (hasDomain) {
      items.add({
        'key': 'arvan',
        'icon': Typicons.cloud,
        'label': 'Arvan',
        'subtitle': 'تنظیمات فضای ابری',
        'color': const Color(0xFFEF6C00),
      });
    }

    return items;
  }

  Widget _buildPage(String key) {
    final openDrawer = () => _scaffoldKey.currentState?.openDrawer();

    switch (key) {
      case 'dashboard':
        return DashboardScreen(onMenuPressed: openDrawer);
      case 'profile':
        return ProfileScreen(onMenuPressed: openDrawer);
      case 'links':
        return LinksScreen(onMenuPressed: openDrawer);
      case 'cards':
        return CardsScreen(onMenuPressed: openDrawer);
      case 'menu':
        return MenuScreen(onMenuPressed: openDrawer);
      case 'portfolio':
        return PortfolioScreen(onMenuPressed: openDrawer);
      case 'working_hours':
        return WorkingHoursScreen(onMenuPressed: openDrawer);
      case 'appointments':
        return AppointmentsScreen(onMenuPressed: openDrawer);
      case 'banners':
        return BannersScreen(onMenuPressed: openDrawer);
      case 'certificates':
        return CertificatesScreen(onMenuPressed: openDrawer);
      case 'seo':
        return SeoProfileScreen(onMenuPressed: openDrawer);
      case 'arvan':
        return ApiBucketScreen(onMenuPressed: openDrawer);
      default:
        return DashboardScreen(onMenuPressed: openDrawer);
    }
  }

  void _onSelectItem(int index) {
    setState(() => _selectedIndex = index);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final items = _menuItems;

    if (_selectedIndex >= items.length) _selectedIndex = 0;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(items),
      body: _buildPage(items[_selectedIndex]['key'] as String),
    );
  }

  // ============================================================
  // 🎨 Drawer جدید
  // ============================================================
  Widget _buildDrawer(List<Map<String, dynamic>> items) {
    return Drawer(
      backgroundColor: Colors.transparent,
      width: MediaQuery.sizeOf(context).width * 0.82,
      child: Container(
        decoration: const BoxDecoration(color: Color(0xFFF5F7FB)),
        child: Column(
          children: [
            // 🎨 هدر
            _buildDrawerHeader(),

            // 📋 لیست آیتم‌ها
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                itemCount: items.length + 1, // +1 برای بخش‌بندی
                itemBuilder: (context, index) {
                  // جداکننده بین بخش‌ها
                  if (index == 1) {
                    return _buildSectionDivider('مدیریت محتوا');
                  }

                  final itemIndex = index == 0 ? 0 : index - 1;
                  // index 0 = داشبورد
                  // index 1 = divider
                  // index 2 = پروفایل
                  // index 3+ = بقیه
                  final actualIndex = index == 0 ? 0 : index - 1;

                  if (actualIndex >= items.length) {
                    return const SizedBox.shrink();
                  }

                  final item = items[actualIndex];
                  final isSelected = _selectedIndex == actualIndex;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _buildDrawerItem(item, isSelected, actualIndex),
                  );
                },
              ),
            ),

            // 🚪 فوتر
            _buildDrawerFooter(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // 🎨 هدر Drawer
  // ============================================================
  Widget _buildDrawerHeader() {
    final fullName = SharedPrefManager.userFullName;
    final brandName = SharedPrefManager.userBrandName;
    final logoUrl = SharedPrefManager.userLogoUrl;
    final pathUrl = SharedPrefManager.userPathUrl;
    final phone = SharedPrefManager.userPhone;

    final initials = fullName.isNotEmpty
        ? fullName.trim().split(' ').take(2).map((e) => e[0]).join()
        : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3949AB), Color(0xFF1A237E)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A237E).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // آواتار
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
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
                            fontSize: 24,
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
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3949AB),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 14),

          // نام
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

          // برند
          if (brandName.isNotEmpty) ...[
            const SizedBox(height: 4),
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

          const SizedBox(height: 12),

          // اطلاعات تماس (path + phone)
          if (pathUrl.isNotEmpty || phone.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Column(
                children: [
                  if (pathUrl.isNotEmpty)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Typicons.link,
                            color: Colors.white,
                            size: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'tmlinks.ir/$pathUrl',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  if (pathUrl.isNotEmpty && phone.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                  if (phone.isNotEmpty)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Typicons.phone_outline,
                            color: Colors.white,
                            size: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            phone,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 آیتم منو
  // ============================================================
  Widget _buildDrawerItem(
    Map<String, dynamic> item,
    bool isSelected,
    int index,
  ) {
    final color = item['color'] as Color;
    final icon = item['icon'] as IconData;
    final label = item['label'] as String;
    final subtitle = item['subtitle'] as String? ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onSelectItem(index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(colors: [color, color.withOpacity(0.75)])
                : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? null
                : Border.all(color: Colors.grey.shade200, width: 1),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              // آیکون
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // متن
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF1A237E),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white.withOpacity(0.85)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // فلش
              Icon(
                Typicons.left_open,
                color: isSelected ? Colors.white : Colors.grey.shade400,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 🎨 جداکننده بخش
  // ============================================================
  Widget _buildSectionDivider(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              color: const Color(0xFF3949AB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: Colors.grey.shade200)),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 فوتر Drawer
  // ============================================================
  Widget _buildDrawerFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: Column(
        children: [
          // دکمه خروج
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 8),
                        Text('خروج از حساب'),
                      ],
                    ),
                    content: const Text('آیا مطمئن هستید؟'),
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
                        child: const Text('خروج'),
                      ),
                    ],
                  ),
                );

                if (confirm != true) return;

                await AppwriteService.clearSession();
                if (!mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const AuthScreen()),
                );
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red.shade200, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Typicons.power_outline,
                        color: Colors.red.shade700,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'خروج از حساب',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                    Icon(
                      Typicons.left_open,
                      color: Colors.red.shade400,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // نسخه
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'نسخه ۱.۰.۰',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
