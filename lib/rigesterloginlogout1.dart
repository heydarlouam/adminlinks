import 'package:adminlinks/api_bucket.dart';
import 'package:adminlinks/auth.dart';
import 'package:adminlinks/client.dart';
import 'package:adminlinks/http.dart';
import 'package:adminlinks/profiles.dart';
import 'package:adminlinks/seo_profiles.dart';
import 'package:adminlinks/tickets.dart';
import 'package:adminlinks/user.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// ✅ MainScreen (نمایش اطلاعات بعد از ورود/ثبت‌نام)
// ============================================================
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AuthService _authService = AuthService();

  Future<void> _logout() async {
    await _authService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ دریافت اطلاعات از SharedPrefManager (بدون درخواست مجدد)
    final String userFullName = SharedPrefManager.userFullName;
    final String userEmail = SharedPrefManager.userEmail;
    final String userPathUrl = SharedPrefManager.userPathUrl;
    final String userPhone = SharedPrefManager.userPhone;
    final String userBrandName = SharedPrefManager.userBrandName;
    final String userDomainUrl = SharedPrefManager.userDomainUrl;
    final int userVisit = SharedPrefManager.userVisit;
    final String userExpireDate = SharedPrefManager.userExpireDate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('خانه'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'خروج',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'خوش آمدید ${userFullName.isNotEmpty ? userFullName : 'کاربر'}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // ✅ همان دیزاین کد قبلی: کارت اطلاعات
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow('ایمیل', userEmail),
                      const Divider(),
                      _buildInfoRow('نام کامل', userFullName),
                      const Divider(),
                      _buildInfoRow('شماره تماس', userPhone),
                      const Divider(),
                      _buildInfoRow('path_url', userPathUrl),
                      const Divider(),
                      _buildInfoRow('نام برند', userBrandName),
                      const Divider(),
                      _buildInfoRow('دامنه', userDomainUrl),
                      const Divider(),
                      _buildInfoRow('بازدید', '$userVisit'),
                      const Divider(),
                      _buildInfoRow('تاریخ انقضا', userExpireDate),
                    ],
                  ),
                ),
              ),

              // ✅ دکمه‌های دسترسی سریع به بخش‌های دیگر
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DashboardScreen()),
                      );
                    },
                    icon: const Icon(Icons.dashboard),
                    label: const Text('داشبورد'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ApiBucketScreen()),
                      );
                    },
                    icon: const Icon(Icons.cloud),
                    label: const Text('Arvan'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SeoProfileScreen()),
                      );
                    },
                    icon: const Icon(Icons.fax_rounded),
                    label: const Text('سئو'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '—',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ✅ DashboardScreen (بخش تیکت‌ها + اطلاعات)
// ============================================================
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TmlinksClient _client = TmlinksClient();

  List<Map<String, dynamic>> _tickets = [];
  bool _isLoadingTickets = false;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() {
      _isLoadingTickets = true;
    });

    try {
      // ✅ استفاده از SharedPrefManager
      final profileId = SharedPrefManager.documentId;

      final tickets = await _client.tickets.list(
        filter: {'profiles_id': profileId},
        limit: 100,
      );

      setState(() {
        _tickets = tickets.data.map((e) => e.toJson()).toList();
        _isLoadingTickets = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingTickets = false;
      });
      print('❌ Error loading tickets: $e');
    }
  }

  Future<void> _createTicket(String requestedType) async {
    try {
      final profileId = SharedPrefManager.documentId;

      await _client.tickets.create(
        TicketsInput(
          fullname: SharedPrefManager.userFullName,
          phone: SharedPrefManager.userPhone,
          pathUrl: SharedPrefManager.userPathUrl,
          requestedType: requestedType,
          status: 'pending',
          message: 'درخواست فعال‌سازی $requestedType',
          profilesId: profileId,
        ),
      );

      _loadTickets();
    } catch (e) {
      print('❌ Error creating ticket: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('داشبورد'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTickets,
            tooltip: 'به‌روزرسانی',
          ),
        ],
      ),
      body: _isLoadingTickets
          ? const Center(child: CircularProgressIndicator())
          : _tickets.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'هیچ تیکتی وجود ندارد',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tickets.length,
        itemBuilder: (context, index) {
          final ticket = _tickets[index];
          final status = ticket['status'] ?? 'pending';
          final type = ticket['requested_type'] ?? '';

          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: status == 'pending'
                    ? Colors.orange
                    : Colors.green,
                width: 2,
              ),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: status == 'pending'
                    ? Colors.orange.shade100
                    : Colors.green.shade100,
                child: Icon(
                  status == 'pending'
                      ? Icons.hourglass_empty
                      : Icons.check_circle,
                  color: status == 'pending'
                      ? Colors.orange
                      : Colors.green,
                ),
              ),
              title: Text(type),
              subtitle: Text(status),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// ✅ ApiBucketScreen (تنظیمات Arvan Cloud)
// ============================================================
class ApiBucketScreen extends StatefulWidget {
  const ApiBucketScreen({super.key});

  @override
  State<ApiBucketScreen> createState() => _ApiBucketScreenState();
}

class _ApiBucketScreenState extends State<ApiBucketScreen> {
  final TmlinksClient _client = TmlinksClient();

  String _documentId = '';
  String _accessKey = '';
  String _secretKey = '';
  String _bucket = '';
  String _region = '';
  String _endpoint = '';
  String _publicUrl = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final profileId = SharedPrefManager.documentId;

      final buckets = await _client.apiBucket.list(
        filter: {'profiles_id': profileId},
        limit: 1,
      );

      if (buckets.data.isNotEmpty) {
        final bucket = buckets.data.first;
        _documentId = bucket.id;
        _accessKey = bucket.accesskey ?? '';
        _secretKey = bucket.secretkey ?? '';
        _bucket = bucket.bucket ?? '';
        _region = bucket.region ?? '';
        _endpoint = bucket.endpoint ?? '';
        _publicUrl = bucket.publicurl ?? '';
      }
    } catch (e) {
      print('❌ Error loading api_bucket: $e');
    }
  }

  Future<void> _saveData() async {
    try {
      final profileId = SharedPrefManager.documentId;

      await _client.apiBucket.create(
        ApiBucketInput(
          accesskey: _accessKey,
          secretkey: _secretKey,
          bucket: _bucket,
          region: _region,
          endpoint: _endpoint,
          publicurl: _publicUrl,
          profilesId: profileId,
        ),
      );
    } catch (e) {
      print('❌ Error saving api_bucket: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تنظیمات Arvan Cloud'),
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: TextEditingController(text: _accessKey),
              decoration: const InputDecoration(labelText: 'Access Key'),
            ),
            TextField(
              controller: TextEditingController(text: _secretKey),
              decoration: const InputDecoration(labelText: 'Secret Key'),
            ),
            TextField(
              controller: TextEditingController(text: _bucket),
              decoration: const InputDecoration(labelText: 'Bucket'),
            ),
            TextField(
              controller: TextEditingController(text: _region),
              decoration: const InputDecoration(labelText: 'Region'),
            ),
            TextField(
              controller: TextEditingController(text: _endpoint),
              decoration: const InputDecoration(labelText: 'Endpoint'),
            ),
            TextField(
              controller: TextEditingController(text: _publicUrl),
              decoration: const InputDecoration(labelText: 'Public URL'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveData,
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ✅ SeoProfileScreen (مدیریت سئو پروفایل)
// ============================================================
class SeoProfileScreen extends StatefulWidget {
  const SeoProfileScreen({super.key});

  @override
  State<SeoProfileScreen> createState() => _SeoProfileScreenState();
}

class _SeoProfileScreenState extends State<SeoProfileScreen> {
  final TmlinksClient _client = TmlinksClient();

  String _displayName = '';
  String _brandName = '';
  String _seoTitle = '';
  String _seoDescription = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final profileId = SharedPrefManager.documentId;

      final seoProfiles = await _client.seoProfiles.list(
        filter: {'profiles_id': profileId},
        limit: 1,
      );

      if (seoProfiles.data.isNotEmpty) {
        final seo = seoProfiles.data.first;
        _displayName = seo.displayname ?? '';
        _brandName = seo.brandname ?? '';
        _seoTitle = seo.seotitle ?? '';
        _seoDescription = seo.seodescription ?? '';
      }
    } catch (e) {
      print('❌ Error loading seo_profiles: $e');
    }
  }

  Future<void> _saveData() async {
    try {
      final profileId = SharedPrefManager.documentId;

      await _client.seoProfiles.create(
        SeoProfilesInput(
          displayname: _displayName,
          brandname: _brandName,
          seotitle: _seoTitle,
          seodescription: _seoDescription,
          profilesId: profileId,
        ),
      );
    } catch (e) {
      print('❌ Error saving seo_profiles: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت سئو پروفایل'),
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: TextEditingController(text: _displayName),
                decoration: const InputDecoration(labelText: 'نام نمایشی'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: _brandName),
                decoration: const InputDecoration(labelText: 'نام برند'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: _seoTitle),
                decoration: const InputDecoration(labelText: 'عنوان سئو'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: _seoDescription),
                decoration: const InputDecoration(labelText: 'توضیحات سئو'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveData,
                child: const Text('ذخیره'),
              ),
            ],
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
  // ✅ چک کردن تکراری بودن path_url (با فانکشن auth_user_path)
  // ============================================================
  Future<bool> checkPathExists(String pathUrl) async {
    try {
      // فراخوانی فانکشن
      final response = await _transport.public(
        'POST',
        '/fn/auth_user_path',
        body: {
          'path_url': pathUrl,
        },
      );

      // اگر exists_in_any برابر true بود، یعنی تکراری است
      return response['exists_in_any'] == true;
    } catch (e) {
      // اگر خطا بود، فرض می‌کنیم تکراری نیست (برای ادامه روند)
      return false;
    }
  }

  // ============================================================
  // 📝 ثبت‌نام (User + Profile)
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

      // ✅ ۱. چک کردن تکراری بودن path_url (قبل از ساخت اکانت)
      if (pathUrl != null && pathUrl.isNotEmpty) {
        final isExists = await checkPathExists(pathUrl);
        if (isExists) {
          throw Exception('این نام کاربری قبلاً ثبت شده است. لطفاً یک نام کاربری دیگر انتخاب کنید.');
        }
      }

      // ✅ ۲. ساخت اکانت در user (فقط ایمیل و رمز)
      final authUser = await _client.auth.signup(email, password);

      // ✅ ۳. آپدیت path_url در جدول user (با توکن دریافتی)
      if (pathUrl != null && pathUrl.isNotEmpty) {
        await _client.user.update(
          authUser.id,
          UserInput(pathUrl: pathUrl),
        );
      }

      // ✅ ۴. ساخت پروفایل در profiles
      if (pathUrl != null && pathUrl.isNotEmpty) {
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

        // ✅ ۵. ذخیره اطلاعات در SharedPrefManager
        await _saveSession(authUser, pathUrl: pathUrl, profile: newProfile);
      } else {
        await _saveSession(authUser, pathUrl: pathUrl);
      }

      return authUser;
    } catch (e) {
      if (e is ApiException) {
        if (e.code == 'unique_violation') {
          throw Exception('این path_url قبلاً ثبت شده است. لطفاً یک آدرس دیگر انتخاب کنید.');
        }
        print('API Error: ${e.code} - ${e.message}');
        throw Exception(e.message);
      }
      rethrow;
    }
  }

  // ============================================================
  // 🔑 ورود (Login + دریافت Profile)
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
          print('✅ پروفایل پیدا شد: ${profilesPage.data.first.pathUrl}');
          await _saveSession(authUser, pathUrl: profilesPage.data.first.pathUrl, profile: profilesPage.data.first);
        } else {
          print('⚠️ پروفایل پیدا نشد!');
          await _saveSession(authUser, pathUrl: null);
        }
      } catch (e) {
        print('❌ خطا در جستجوی پروفایل: $e');
        await _saveSession(authUser, pathUrl: null);
      }

      return authUser;
    } catch (e) {
      if (e is ApiException) {
        print('API Error: ${e.code} - ${e.message}');
        throw Exception(e.message);
      }
      rethrow;
    }
  }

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
  // 🧠 ذخیره نشست کامل (User + Profile) در SharedPreferences
  // ============================================================
  Future<void> _saveSession(AuthUser user, {String? pathUrl, Profiles? profile}) async {
    await SharedPrefManager.saveUserSession(
      userId: user.id,
      email: user.email ?? '',
      fullName: profile?.fullname ?? pathUrl ?? '',
      phone: profile?.phone ?? user.mobile ?? '',
      pathUrl: profile?.pathUrl ?? pathUrl ?? '',
      documentId: profile?.id ?? user.id,
      pageType: profile?.pageType is String
          ? (profile!.pageType as String).split(',').map((e) => e.trim()).toList()
          : (profile?.pageType as List? ?? []).map((e) => e.toString()).toList(),
      brandName: profile?.brandName ?? '',
      logoUrl: profile?.logoUrl ?? '',
      bio: profile?.bio ?? '',
      domainUrl: profile?.domainUrl ?? '',
      font: profile?.fonts ?? 'vazir',
      visit: profile?.visit?.toInt() ?? 0,
      changeLogoColor: profile?.changeLogoColor ?? false,
      saveContact: profile?.saveContact ?? false,
      viewPhoneNumber: profile?.viewPhoneNumber ?? false,
      expireDate: profile?.expireDate ?? '',
    );
  }

  // ============================================================
  // 📞 تبدیل شماره به فرمت E.164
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

  bool isLoggedIn() {
    return SharedPrefManager.isLoggedIn;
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

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _pathUrlController = TextEditingController();
  final TextEditingController _fullnameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pathUrlController.dispose();
    _fullnameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();
    final pathUrl = _pathUrlController.text.trim();
    final fullname = _fullnameController.text.trim();
    final phone = _phoneController.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty || pathUrl.isEmpty || fullname.isEmpty || phone.isEmpty) {
      _showSnackbar('خطا', 'لطفاً تمام فیلدها را پر کنید', isError: true);
      return;
    }

    if (password != confirm) {
      _showSnackbar('خطا', 'رمز عبور با تکرار آن مطابقت ندارد', isError: true);
      return;
    }

    if (password.length < 6) {
      _showSnackbar('خطا', 'رمز عبور باید حداقل ۶ کاراکتر باشد', isError: true);
      return;
    }

    // ✅ چک کردن الگوی path_url
    final RegExp pathUrlRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!pathUrlRegex.hasMatch(pathUrl)) {
      _showSnackbar('خطا', 'path_url فقط می‌تواند شامل حروف انگلیسی، اعداد و زیرخط باشد', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.signup(
        email: email,
        password: password,
        pathUrl: pathUrl,
        fullname: fullname,
        phone: phone,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackbar('موفقیت', '✅ ثبت‌نام با موفقیت انجام شد');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        if (e is ApiException) {
          _showSnackbar('خطا', e.message, isError: true);
        } else {
          _showSnackbar('خطا', 'خطا در ثبت‌نام: $e', isError: true);
        }
      }
    }
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackbar('خطا', 'لطفاً ایمیل و رمز عبور را وارد کنید', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.login(email: email, password: password);

      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackbar('موفقیت', '✅ ورود با موفقیت انجام شد');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        if (e is ApiException) {
          _showSnackbar('خطا', e.message, isError: true);
        } else {
          _showSnackbar('خطا', 'خطا در ورود: $e', isError: true);
        }
      }
    }
  }

  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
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
                  child: const Icon(Icons.link, size: 50, color: Colors.white),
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
                      ? 'با ایمیل و رمز عبور وارد شوید'
                      : 'با ایمیل، رمز عبور و path_url ثبت‌نام کنید',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'ایمیل',
                    prefixIcon: Icon(Icons.email, color: Colors.blue),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                if (!_isLoginMode) ...[
                  TextFormField(
                    controller: _pathUrlController,
                    decoration: const InputDecoration(
                      labelText: 'path_url',
                      prefixIcon: Icon(Icons.link, color: Colors.blue),
                      border: OutlineInputBorder(),
                      hintText: 'مثال: mypage',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fullnameController,
                    decoration: const InputDecoration(
                      labelText: 'نام کامل',
                      prefixIcon: Icon(Icons.person, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'شماره تماس',
                      prefixIcon: Icon(Icons.phone, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 16),
                ],

                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'رمز عبور',
                    prefixIcon: Icon(Icons.lock, color: Colors.blue),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.visibility, color: Colors.grey),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                ),

                if (!_isLoginMode) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: const InputDecoration(
                      labelText: 'تکرار رمز عبور',
                      prefixIcon: Icon(Icons.lock_outline, color: Colors.blue),
                      border: OutlineInputBorder(),
                    ),
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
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

  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserFullName = 'user_full_name';
  static const String keyUserBrandName = 'user_brand_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserPathUrl = 'user_path_url';
  static const String keyUserBio = 'user_bio';
  static const String keyUserDomainUrl = 'user_domain_url';
  static const String keyUserLogoUrl = 'user_logo_url';
  static const String keyUserFont = 'user_font';
  static const String keyUserPageType = 'user_page_type';
  static const String keyUserVisit = 'user_visit';
  static const String keyUserChangeLogoColor = 'user_change_logo_color';
  static const String keyUserSaveContact = 'user_save_contact';
  static const String keyUserViewPhoneNumber = 'user_view_phone_number';
  static const String keyUserExpireDate = 'user_expire_date';
  static const String keyDocumentId = 'document_id';
  static const String keyIsLoggedIn = 'is_logged_in';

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
  static List<String> get userPageType => instance.getStringList(keyUserPageType) ?? [];
  static int get userVisit => instance.getInt(keyUserVisit) ?? 0;
  static bool get userChangeLogoColor => instance.getBool(keyUserChangeLogoColor) ?? false;
  static bool get userSaveContact => instance.getBool(keyUserSaveContact) ?? false;
  static bool get userViewPhoneNumber => instance.getBool(keyUserViewPhoneNumber) ?? false;
  static String get userExpireDate => instance.getString(keyUserExpireDate) ?? '';
  static String get documentId => instance.getString(keyDocumentId) ?? '';
  static bool get isLoggedIn => instance.getBool(keyIsLoggedIn) ?? false;

  static Future<void> saveUserSession({
    required String userId,
    required String email,
    required String fullName,
    required String phone,
    required String pathUrl,
    required String documentId,
    List<String> pageType = const [],
    String brandName = '',
    String logoUrl = '',
    String bio = '',
    String domainUrl = '',
    String font = 'vazir',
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
  }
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
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: SharedPrefManager.isLoggedIn ? const MainScreen() : const AuthScreen(),
    );
  }
}


// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});
//
//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }
//
// class _MainScreenState extends State<MainScreen> {
//   final AuthService _authService = AuthService();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }
//
//   Future<void> _loadUserData() async {
//     // ✅ این فقط برای تست است تا ببینیم اطلاعات ذخیره شده است یا خیر
//     print('👤 User ID: ${SharedPrefManager.userId}');
//     print('📧 Email: ${SharedPrefManager.userEmail}');
//     print('📱 Phone: ${SharedPrefManager.userPhone}');
//     print('🔗 Path URL: ${SharedPrefManager.userPathUrl}');
//     print('📛 Full Name: ${SharedPrefManager.userFullName}');
//   }
//
//   Future<void> _logout() async {
//     await _authService.logout();
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => const AuthScreen()),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // ✅ دریافت اطلاعات کاربر از SharedPreferences
//     final String userFullName = SharedPrefManager.userFullName;
//     final String userEmail = SharedPrefManager.userEmail;
//     final String userPathUrl = SharedPrefManager.userPathUrl;
//     final String userPhone = SharedPrefManager.userPhone;
//     final String userBrandName = SharedPrefManager.userBrandName;
//     final String userDomainUrl = SharedPrefManager.userDomainUrl;
//     final int userVisit = SharedPrefManager.userVisit;
//     final String userExpireDate = SharedPrefManager.userExpireDate;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('خانه'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: _logout,
//             tooltip: 'خروج',
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // ✅ نمایش نام کاربر
//               Text(
//                 'خوش آمدید ${userFullName.isNotEmpty ? userFullName : 'کاربر'}',
//                 style: const TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 16),
//
//               // ✅ نمایش اطلاعات کاربر
//               Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildInfoRow('ایمیل', userEmail),
//                       const Divider(),
//                       _buildInfoRow('نام کامل', userFullName),
//                       const Divider(),
//                       _buildInfoRow('شماره تماس', userPhone),
//                       const Divider(),
//                       _buildInfoRow('path_url', userPathUrl),
//                       const Divider(),
//                       _buildInfoRow('نام برند', userBrandName),
//                       const Divider(),
//                       _buildInfoRow('دامنه', userDomainUrl),
//                       const Divider(),
//                       _buildInfoRow('بازدید', '$userVisit'),
//                       const Divider(),
//                       _buildInfoRow('تاریخ انقضا', userExpireDate),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ✅ متد کمکی برای نمایش هر ردیف اطلاعات
//   Widget _buildInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               color: Colors.grey,
//               fontSize: 14,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               value.isNotEmpty ? value : '—',
//               style: const TextStyle(fontSize: 14),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
