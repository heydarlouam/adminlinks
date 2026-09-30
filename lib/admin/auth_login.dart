import 'dart:async';

import 'package:adminlinks/admin/drawer_menu.dart';
import 'package:adminlinks/admin/register_screen.dart';
import 'package:adminlinks/admin/service/offline.dart';
import 'package:adminlinks/admin/service/online.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.initialEmail,
    this.initialPassword,
    this.autoLogin = false,
  });

  /// ایمیل پر شدهٔ اولیه (مثلاً بعد از ثبت‌نام)
  final String? initialEmail;

  /// رمز عبور پر شدهٔ اولیه (مثلاً بعد از ثبت‌نام)
  final String? initialPassword;

  /// اگر `true` باشد، بلافاصله بعد از باز شدن صفحه لاگین می‌شود
  final bool autoLogin;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 🎬 انیمیشن‌ها
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _logoController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _logoScaleAnimation;

  // 🎨 رنگ‌های گرادیانت
  static const Color _primaryDark = Color(0xFF1A237E);
  static const Color _primaryMid = Color(0xFF283593);
  static const Color _primaryLight = Color(0xFF3949AB);
  static const Color _accent = Color(0xFF00E5FF);

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    // شروع انیمیشن‌ها
    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _fadeController.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _slideController.forward();
    });

    // بارگذاری remember me
    _loadRememberMe();

    // 📝 مقادیر اولیه (مثلاً بعد از ثبت‌نام)
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
    if (widget.initialPassword != null) {
      _passwordController.text = widget.initialPassword!;
    }

    // 🚀 لاگین خودکار بعد از ثبت‌نام
    if (widget.autoLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _login();
      });
    }
  }

  Future<void> _loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email') ?? '';
    final remember = prefs.getBool('remember_me') ?? false;

    if (mounted) {
      setState(() {
        _rememberMe = remember;
        if (remember && savedEmail.isNotEmpty) {
          _emailController.text = savedEmail;
        }
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _logoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // 🔐 لاگین (همون منطق قبلی + remember me)
  // ============================================================
  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackbar(
        'خطا',
        'لطفاً ایمیل و رمز عبور را وارد کنید',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AppwriteService.signInWithEmail(email: email, password: password);
      final profile = await AppwriteService.getMyProfile();

      if (profile == null) {
        await AppwriteService.signOut();
        throw Exception('پروفایلی برای این کاربر یافت نشد');
      }

      // ✅ ذخیره remember me
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString('saved_email', email);
        await prefs.setBool('remember_me', true);
      } else {
        await prefs.remove('saved_email');
        await prefs.setBool('remember_me', false);
      }

      // ... بقیه‌ی منطق ذخیره‌ی session (همون کد قبلی)
      final pageTypeStr = profile['page_type']?.toString() ?? '';
      final pageTypeList = pageTypeStr
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      String fontValue = 'vazir';
      final fontsRaw = profile['fonts'];
      if (fontsRaw is String && fontsRaw.isNotEmpty) {
        fontValue = fontsRaw.split(',').first.trim();
      } else if (fontsRaw is List && fontsRaw.isNotEmpty) {
        fontValue = fontsRaw.first.toString();
      }

      await SharedPrefManager.saveUserSession(
        userId: profile['id']?.toString() ?? '',
        email: email,
        fullName: profile['fullname']?.toString() ?? '',
        phone: profile['phone']?.toString() ?? '',
        pathUrl: profile['path_url']?.toString() ?? '',
        documentId: profile['id']?.toString() ?? '',
        brandName: profile['brand_name']?.toString() ?? '',
        logoUrl: profile['logo_url']?.toString() ?? '',
        bio: profile['bio']?.toString() ?? '',
        domainUrl: profile['domain_url']?.toString() ?? '',
        font: fontValue,
        pageType: pageTypeList,
        visit: profile['visit'] is int
            ? profile['visit']
            : int.tryParse(profile['visit']?.toString() ?? '0') ?? 0,
        changeLogoColor: profile['change_logo_color'] == true,
        saveContact: profile['save_contact'] == true,
        viewPhoneNumber: profile['view_phone_number'] == true,
        expireDate: profile['expire_date']?.toString() ?? '',
        createdAt: profile['created_at']?.toString() ?? '',
      );

      // 🧑‍💼 ذخیره نقش کاربر (admin / user) از app_metadata
      final role =
          Supabase.instance.client.auth.currentUser?.appMetadata['role']
              ?.toString() ??
          'user';
      await SharedPrefManager.setUserRole(role);
      print('🧑‍💼 LOGIN: role saved = $role');

      // 📦 تنظیمات فضای ابری (Arvan) در داشبورد و از طریق
      // `refreshProfileFromPanel` در SharedPrefManager ذخیره می‌شوند.
      TextInput.finishAutofillContext();
      setState(() => _isLoading = false);
      _showSnackbar('موفقیت', 'ورود با موفقیت انجام شد');

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } on AuthException catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('خطا', 'ایمیل یا رمز عبور اشتباه است', isError: true);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('خطا', 'خطا در ورود: $e', isError: true);
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text('$title: $message')),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ============================================================
  // 🎨 Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width > 600;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_primaryDark, _primaryMid, _primaryLight],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // 🎨 دایره‌های تزئینی پس‌زمینه
              _buildDecorativeCircle(
                top: -80,
                right: -80,
                size: 250,
                opacity: 0.08,
              ),
              _buildDecorativeCircle(
                bottom: -100,
                left: -60,
                size: 300,
                opacity: 0.06,
              ),
              _buildDecorativeCircle(
                top: size.height * 0.3,
                right: -40,
                size: 120,
                opacity: 0.05,
              ),

              // 📱 محتوای اصلی
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? size.width * 0.25 : 24,
                    vertical: 24,
                  ),
                  child: AutofillGroup(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 🎬 لوگو با انیمیشن
                        ScaleTransition(
                          scale: _logoScaleAnimation,
                          child: _buildLogo(),
                        ),
                        const SizedBox(height: 24),

                        // 🎬 کارت لاگین
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: _buildLoginCard(),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 🎬 فوتر
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: _buildFooter(),
                        ),
                      ],
                    ),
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
  // 🎨 ویجت‌های کمکی
  // ============================================================

  Widget _buildDecorativeCircle({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required double size,
    required double opacity,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(opacity),
        ),
      ),
    );
  }

  // 🎯 لوگو
  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFE3F2FD)],
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.4),
                blurRadius: 30,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Typicons.link, size: 55, color: _primaryDark),
        ),
        const SizedBox(height: 16),
        const Text(
          'TM Links',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'همه لینک‌هات توی یک صفحه',
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // 🎯 کارت لاگین
  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // عنوان
          const Text(
            '👋 خوش آمدی!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _primaryDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'برای ادامه وارد حساب کاربری شو',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          // 📧 فیلد ایمیل
          _buildTextField(
            controller: _emailController,
            label: 'ایمیل',
            hint: 'example@gmail.com',
            icon: Typicons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
          ),
          const SizedBox(height: 16),

          // 🔐 فیلد رمز عبور
          _buildTextField(
            controller: _passwordController,
            label: 'رمز عبور',
            hint: '••••••••',
            icon: Typicons.lock,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => _login(),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Typicons.eye_outline : Typicons.eye,
                color: Colors.grey.shade500,
                size: 20,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          const SizedBox(height: 12),

          // 🔘 Remember me + فراموشی رمز
          Row(
            children: [
              // Remember me
              InkWell(
                onTap: () {
                  setState(() => _rememberMe = !_rememberMe);
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _rememberMe ? _primaryMid : Colors.transparent,
                          border: Border.all(
                            color: _rememberMe
                                ? _primaryMid
                                : Colors.grey.shade400,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: _rememberMe
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 14,
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'مرا به خاطر بسپار',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  _showSnackbar(
                    'به زودی',
                    'بازیابی رمز عبور به زودی اضافه می‌شود',
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'فراموشی رمز؟',
                  style: TextStyle(
                    fontSize: 13,
                    color: _primaryMid,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 🚀 دکمه ورود
          _buildLoginButton(),
          const SizedBox(height: 16),

          // 📝 لینک رفتن به صفحه ثبت‌نام
          TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterScreen(),
                      ),
                    );
                  },
            child: Text(
              'حساب کاربری ندارید؟ ثبت‌نام کنید',
              style: TextStyle(
                fontSize: 13,
                color: _primaryMid,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🎯 فیلد متنی با استایل مدرن
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    List<String>? autofillHints,
    Widget? suffixIcon,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ),
        TextFormField(
          enabled: !_isLoading, // ✅ این خط رو اضافه کن
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          autofillHints: autofillHints,
          onFieldSubmitted: onFieldSubmitted,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primaryMid.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: _primaryMid, size: 18),
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _primaryMid, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  // 🎯 دکمه لاگین با گرادیانت
  Widget _buildLoginButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _isLoading
              ? [_primaryMid.withOpacity(0.5), _primaryLight.withOpacity(0.5)]
              : [_primaryMid, _primaryLight],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: _isLoading
            ? [] // وقتی لودینگه، سایه حذف میشه
            : [
                BoxShadow(
                  color: _primaryMid.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _login, // ✅ غیرفعال کردن کلیک
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ورود به حساب',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Typicons.right_open, color: Colors.white, size: 18),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // 🎯 فوتر
  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.lock, size: 14, color: Colors.white.withOpacity(0.6)),
            const SizedBox(width: 6),
            Text(
              'ارتباط شما امن است',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '© 2025 TM Links',
          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
        ),
      ],
    );
  }
}
