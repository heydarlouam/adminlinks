import 'package:adminlinks/pages/certificates/bloc/certificate_bloc.dart';
import 'package:adminlinks/pages/certificates/CertificatesScreen.dart';
import 'package:adminlinks/pages/auth/auth_login.dart';
import 'package:adminlinks/pages/auth/bloc/auth_bloc.dart';
import 'package:adminlinks/pages/banners/banner.dart';
import 'package:adminlinks/pages/banners/bloc/banners_bloc.dart';
import 'package:adminlinks/pages/global/bloc/profile_bloc.dart';
import 'package:adminlinks/pages/global/bloc/profile_state.dart';
import 'package:adminlinks/pages/cards/bloc/card_bloc.dart';
import 'package:adminlinks/pages/cards/card_bank.dart';
import 'package:adminlinks/pages/dashboard/bloc/dashboard_bloc.dart';
import 'package:adminlinks/pages/dashboard/dashboard.dart';
import 'package:adminlinks/pages/links/links_screen.dart';
import 'package:adminlinks/pages/links/bloc/links_bloc.dart';
import 'package:adminlinks/pages/portfolio/Portfolio.dart';
import 'package:adminlinks/pages/portfolio/bloc/portfolio_bloc.dart';
import 'package:adminlinks/pages/menu/menu.dart';
import 'package:adminlinks/pages/menu/bloc/menu_bloc.dart';
import 'package:adminlinks/pages/profile/profile.dart';
import 'package:adminlinks/pages/profile/bloc/profile_section_bloc.dart';
import 'package:adminlinks/data/datasources/local/access_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/data/repositories/auth_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/pages/appointments/bloc/appointment_bloc.dart';
import 'package:adminlinks/pages/appointments/appointments.dart';
import 'package:adminlinks/pages/working_hours/bloc/working_hours_bloc.dart';
import 'package:adminlinks/pages/working_hours/working_hours.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:fluttericon/typicons_icons.dart';

// 🔄 دو ValueNotifier سراسری قدیمی (profileRefreshNotifier و
// profileSyncingNotifier) با ProfileBloc جایگزین شدند:
// lib/pages/global/bloc/profile_bloc.dart

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  String? _currentKey;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileBloc>(
      create: (_) => ProfileBloc(),
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          return _buildScaffold(context, state);
        },
      ),
    );
  }

  /// 🚫 باز کردن منو در حالت همگام‌سازی مجاز نیست
  List<Map<String, dynamic>> get _menuItems {
    final access = getIt<AccessLocalStorage>();
    final items = <Map<String, dynamic>>[
      {
        'key': 'dashboard',
        'icon': Typicons.box,
        'label': 'داشبورد',
        'subtitle': 'نمای کلی حساب',
        'color': const Color(0xFF3949AB),
      },
    ];

    // 🛡 پروفایل
    if (access.canAccessProfile) {
      items.add({
        'key': 'profile',
        'icon': Typicons.user,
        'label': 'پروفایل',
        'subtitle': 'اطلاعات شخصی',
        'color': const Color(0xFF00796B),
      });
    }

    // 🛡 لینک‌ها
    if (access.canAccessLink) {
      items.add({
        'key': 'links',
        'icon': Typicons.link,
        'label': 'لینک‌ها',
        'subtitle': 'مدیریت لینک‌ها',
        'color': const Color(0xFF3949AB),
      });
    }

    // 🛡 کارت‌های بانکی
    if (access.canAccessCardNumber) {
      items.add({
        'key': 'cards',
        'icon': Typicons.credit_card,
        'label': 'کارت‌ها',
        'subtitle': 'کارت‌های بانکی',
        'color': const Color(0xFFFFA000),
      });
    }

    // 🛡 بنرها
    if (access.canAccessBanner) {
      items.add({
        'key': 'banners',
        'icon': Typicons.picture,
        'label': 'بنرها',
        'subtitle': 'مدیریت بنرها',
        'color': const Color(0xFFD81B60),
      });
    }

    // 🛡 مجوزها
    if (access.canAccessLicense) {
      items.add({
        'key': 'certificates',
        'icon': Typicons.certificate,
        'label': 'مجوزها',
        'subtitle': 'مجوزهای کسب‌وکار',
        'color': const Color(0xFF00897B),
      });
    }

    // 🛡 منوها
    if (access.canAccessMenu) {
      items.add({
        'key': 'menu',
        'icon': Typicons.menu,
        'label': 'منوها',
        'subtitle': 'منوی محصولات',
        'color': const Color(0xFF0288D1),
      });
    }

    // 🛡 نمونه کارها
    if (access.canAccessPortfolio) {
      items.add({
        'key': 'portfolio',
        'icon': Typicons.briefcase,
        'label': 'نمونه کارها',
        'subtitle': 'گالری نمونه کار',
        'color': const Color(0xFF7B1FA2),
      });
    }

    // 🛡 ساعات کاری و نوبت‌دهی
    if (access.canAccessReserve) {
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

    return items;
  }

  /// 🛡 بررسی اینکه آیا کلید صفحه در لیست منو (بر اساس دسترسی) وجود دارد
  bool _hasAccessTo(String key) {
    return _menuItems.any((item) => item['key'] == key);
  }

  Widget _buildPage(String key) {
    final openDrawer = () => _scaffoldKey.currentState?.openDrawer();

    // 🛡 اگر به این صفحه دسترسی نیست، داشبورد را نشان بده
    if (!_hasAccessTo(key)) {
      return DashboardScreen(onMenuPressed: openDrawer);
    }

    switch (key) {
      case 'dashboard':
        return BlocProvider<DashboardBloc>(
          create: (_) => DashboardBloc(),
          child: DashboardScreen(onMenuPressed: openDrawer),
        );
      case 'profile':
        return BlocProvider<ProfileSectionBloc>(
          create: (_) => ProfileSectionBloc(),
          child: ProfileScreen(onMenuPressed: openDrawer),
        );
      case 'links':
        return BlocProvider<LinksBloc>(
          create: (_) => LinksBloc(),
          child: LinksScreen(onMenuPressed: openDrawer),
        );
      case 'cards':
        return BlocProvider<CardBloc>(
          create: (_) => CardBloc(),
          child: CardsScreen(onMenuPressed: openDrawer),
        );
      case 'menu':
        return BlocProvider<MenuBloc>(
          create: (_) => MenuBloc(),
          child: MenuScreen(onMenuPressed: openDrawer),
        );
      case 'portfolio':
        return BlocProvider<PortfolioBloc>(
          create: (_) => PortfolioBloc(),
          child: PortfolioScreen(onMenuPressed: openDrawer),
        );
      case 'working_hours':
        return BlocProvider<WorkingHoursBloc>(
          create: (_) => WorkingHoursBloc(),
          child: WorkingHoursScreen(onMenuPressed: openDrawer),
        );
      case 'appointments':
        return BlocProvider<AppointmentBloc>(
          create: (_) => AppointmentBloc(),
          child: AppointmentsScreen(onMenuPressed: openDrawer),
        );
      case 'banners':
        return BlocProvider<BannersBloc>(
          create: (_) => BannersBloc(),
          child: BannersScreen(onMenuPressed: openDrawer),
        );
      case 'certificates':
        return BlocProvider<CertificateBloc>(
          create: (_) => CertificateBloc(),
          child: CertificatesScreen(onMenuPressed: openDrawer),
        );
      default:
        return DashboardScreen(onMenuPressed: openDrawer);
    }
  }

  void _onSelectItem(BuildContext context, int index) {
    // 🔒 در حالت همگام‌سازی اجازه‌ی جابجایی صفحه را نده
    if (context.read<ProfileBloc>().state.isSyncing) return;
    setState(() => _selectedIndex = index);
    Navigator.of(context).pop();
  }

  Widget _buildScaffold(BuildContext context, ProfileState profileState) {
    final items = _menuItems;

    // 🛡 اگر صفحه فعلی دیگر در لیست منو نیست (دسترسیش برداشته شده)
    // به داشبورد برگردان
    if (_selectedIndex >= items.length ||
        !items.any((item) => item['key'] == _currentKey)) {
      _selectedIndex = 0;
    }

    final currentKey = items[_selectedIndex]['key'] as String;
    _currentKey = currentKey;

    // 🔒 در حالت همگام‌سازی drawer بسته می‌ماند
    final isLocked = profileState.isSyncing;
    if (isLocked && _scaffoldKey.currentState?.isDrawerOpen == true) {
      _scaffoldKey.currentState?.closeDrawer();
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: isLocked ? null : _buildDrawer(context, items),
      body: _buildPage(currentKey),
    );
  }

  // ============================================================
  // 🎨 Drawer جدید
  // ============================================================
  Widget _buildDrawer(BuildContext context, List<Map<String, dynamic>> items) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Drawer(
      backgroundColor: Colors.transparent,
      // 🎯 عرض دراور: روی مانیتورهای بزرگ کپ می‌شود تا کل صفحه را نگیرد
      width: screenWidth < 600 ? screenWidth * 0.78 : 360,
      child: Container(
        decoration: const BoxDecoration(color: Color(0xFFF5F7FB)),
        child: Column(
          children: [
            // 🎨 هدر
            _buildDrawerHeader(),

            // 📋 لیست آیتم‌ها
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                itemExtent: null,
                shrinkWrap: true,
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
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _buildDrawerItem(
                      context,
                      item,
                      isSelected,
                      actualIndex,
                    ),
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
    final user = getIt<UserLocalStorage>();
    final fullName = user.userFullName;
    final brandName = user.userBrandName;
    final logoUrl = user.userLogoUrl;
    final pathUrl = user.userPathUrl;
    final phone = user.userPhone;

    final initials = fullName.isNotEmpty
        ? fullName.trim().split(' ').take(2).map((e) => e[0]).join()
        : '?';

    return Container(
      width: double.infinity,
      // 🎯 فاصله بالا: فقط به اندازه ناحیه امن (Status Bar) + حاشیه کوچک
      padding: EdgeInsets.fromLTRB(
        20,
        14 + MediaQuery.of(context).padding.top,
        20,
        18,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3949AB), Color(0xFF1A237E)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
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
          // 🎯 آواتار + نام و برند در یک ردیف (RTL: آواتار راست، متن چپ)
          // تا ارتفاع هدر کمتر شود
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // آواتار
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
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
                                fontSize: 19,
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
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3949AB),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),

              // نام + برند
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // نام
                    Text(
                      fullName.isNotEmpty ? fullName : 'کاربر',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // برند
                    if (brandName.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        brandName,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12,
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

          const SizedBox(height: 10),

          // اطلاعات تماس (path + phone)
          if (pathUrl.isNotEmpty || phone.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
    BuildContext context,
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
        onTap: () => _onSelectItem(context, index),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(colors: [color, color.withOpacity(0.75)])
                : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(12),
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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.white : color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),

              // متن
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF1A237E),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10.5,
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
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 5),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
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
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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

                await getIt<AuthRepository>().signOut();
                if (!mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BlocProvider<AuthBloc>(
                      create: (_) => AuthBloc(),
                      child: const AuthScreen(),
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Typicons.power_outline,
                        color: Colors.red.shade700,
                        size: 8,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'خروج از حساب',
                        style: TextStyle(
                          fontSize: 12,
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
          //  const SizedBox(height: 8),

          // نسخه

          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: [
          //     Container(
          //       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          //       decoration: BoxDecoration(
          //         color: Colors.grey.shade100,
          //         borderRadius: BorderRadius.circular(8),
          //       ),
          //       child: Text(
          //         'نسخه ۱.۰.۰',
          //         style: TextStyle(
          //           fontSize: 10,
          //           color: Colors.grey.shade500,
          //           fontWeight: FontWeight.w500,
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }
}
