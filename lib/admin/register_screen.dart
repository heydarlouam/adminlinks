import 'package:adminlinks/admin/auth_login.dart';
import 'package:adminlinks/admin/service/online.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttericon/typicons_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  bool _obscurePassword = true;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _apikeyPanelController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // 🎬 انیمیشن‌ها
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _logoController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _logoScaleAnimation;

  // 🎨 رنگ‌های گرادیانت (هماهنگ با صفحه لاگین)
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

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _fadeController.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _slideController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _logoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _apikeyPanelController.dispose();
    super.dispose();
  }

  // ============================================================
  // 📝 ثبت‌نام
  // ============================================================
  Future<void> _register() async {
    // ۱. اعتبارسنجی فرم
    if (!_formKey.currentState!.validate()) return;

    // ۲. غیرفعال کردن دکمه و نمایش لودینگ
    setState(() => _isLoading = true);

    // ۳. ارسال درخواست
    final result = await AppwriteService.registerUser(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      apikeyPanel: _apikeyPanelController.text.trim(),
      pathUrl: _usernameController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    // ۴. نمایش نتیجه
    if (result['success'] == true) {
      // ✅ ثبت‌نام موفق بود
      // ۱) ذخیرهٔ ایمیل/رمز در سیستم Autofill مرورگر (برای دفعات بعد)
      TextInput.finishAutofillContext();

      // ۲) ذخیرهٔ ایمیل در SharedPreferences (مرا به خاطر بسپار)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_email', _emailController.text.trim());
      await prefs.setBool('remember_me', true);

      // ۳) رفتن به صفحهٔ لاگین با ایمیل و رمز پر شده + لاگین خودکار
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AuthScreen(
            initialEmail: _emailController.text.trim(),
            initialPassword: _passwordController.text.trim(),
            autoLogin: true,
          ),
        ),
      );
    } else {
      // ❌ خطا
      _showSnackbar(
        'خطا در ثبت‌نام',
        result['error']?.toString() ?? 'خطای ناشناخته',
        isError: true,
      );
    }
  }

  // ============================================================
  // 🚨 نمایش اسنک‌بار
  // ============================================================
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
        duration: const Duration(seconds: 4),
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

              // 📱 محتوای اصلی
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? size.width * 0.25 : 24,
                    vertical: 24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 🎬 لوگو با انیمیشن
                        ScaleTransition(
                          scale: _logoScaleAnimation,
                          child: _buildLogo(),
                        ),
                        const SizedBox(height: 24),

                        // 🎬 کارت ثبت‌نام
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: _buildRegisterCard(),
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
          'ساخت حساب کاربری جدید',
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // 🎯 کارت ثبت‌نام
  Widget _buildRegisterCard() {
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
            '🚀 ثبت‌نام کنید',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _primaryDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'برای ساخت حساب کاربری، تمام فیلدها را پر کنید',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          // 👤 فیلد نام کاربری (path_url)
          _buildTextField(
            controller: _usernameController,
            label: 'نام کاربری',
            hint: 'username',
            icon: Typicons.user,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            prefixText: 'tmlinks.ir/',
            validator: _validateUsername,
          ),
          const SizedBox(height: 16),

          // 📧 فیلد ایمیل
          _buildTextField(
            controller: _emailController,
            label: 'ایمیل',
            hint: 'example@gmail.com',
            icon: Typicons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            validator: _validateEmail,
          ),
          const SizedBox(height: 16),

          // 🔐 فیلد رمز عبور
          _buildTextField(
            controller: _passwordController,
            label: 'رمز عبور',
            hint: 'حداقل ۶ کاراکتر',
            icon: Typicons.lock,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            validator: _validatePassword,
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
          const SizedBox(height: 16),

          // 🔑 فیلد کلید ثبت‌نام (apikey_panel)
          _buildTextField(
            controller: _apikeyPanelController,
            label: 'کلید ثبت‌نام',
            hint: 'کلید را از ادمین دریافت کنید',
            icon: Typicons.key_outline,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            validator: _validateApiKeyPanel,
            onFieldSubmitted: (_) => _register(),
          ),
          const SizedBox(height: 24),

          // 🚀 دکمه ثبت‌نام
          _buildRegisterButton(),
          const SizedBox(height: 16),

          // 🔙 لینک بازگشت به لاگین
          TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AuthScreen(),
                      ),
                    );
                  },
            child: Text(
              'حساب کاربری دارید؟ وارد شوید',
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
    String? prefixText,
    Widget? suffixIcon,
    ValueChanged<String>? onFieldSubmitted,
    String? Function(String?)? validator,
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
          enabled: !_isLoading,
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          onFieldSubmitted: onFieldSubmitted,
          validator: validator,
          autofillHints: autofillHints,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixText: prefixText,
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
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  // 🎯 دکمه ثبت‌نام با گرادیانت
  Widget _buildRegisterButton() {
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
            ? []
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
          onTap: _isLoading ? null : _register,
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
                        'ثبت‌نام',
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

  // ============================================================
  // ✅ اعتبارسنجی فیلدها
  // ============================================================

  /// نام کاربری: بین ۳ تا ۵۰ کاراکتر، حروف انگلیسی، اعداد، خط تیره یا زیرخط
  String? _validateUsername(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'نام کاربری الزامی است';
    }

    if (!RegExp(r'^[a-zA-Z0-9_-]{3,50}$').hasMatch(text)) {
      return 'نام کاربری باید بین ۳ تا ۵۰ کاراکتر و شامل حروف انگلیسی، '
          'اعداد، خط تیره یا زیرخط باشد';
    }

    return null;
  }

  /// ایمیل: فرمت استاندارد
  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'ایمیل الزامی است';
    }

    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
      return 'فرمت ایمیل نامعتبر است';
    }

    return null;
  }

  /// رمز عبور: حداقل ۶ کاراکتر
  String? _validatePassword(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'رمز عبور الزامی است';
    }

    if (text.length < 6) {
      return 'رمز عبور باید حداقل ۶ کاراکتر باشد';
    }

    return null;
  }

  /// کلید ثبت‌نام: الزامی
  String? _validateApiKeyPanel(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'کلید ثبت‌نام الزامی است';
    }

    return null;
  }
}
