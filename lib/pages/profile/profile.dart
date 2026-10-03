import 'dart:async';

import 'package:adminlinks/pages/auth/auth_login.dart';

import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';

import 'package:adminlinks/core/models/user_model.dart';
import 'package:adminlinks/data/datasources/local/local_storage_data_source.dart';
import 'package:adminlinks/data/repositories/auth_repository.dart';
import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/pages/global/uplouad_appwrite.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:adminlinks/pages/global/bloc/profile_bloc.dart';
import 'package:adminlinks/pages/global/bloc/profile_event.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const ProfileScreen({super.key, this.onMenuPressed});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = false;
  bool _isLoggedIn = false;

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
  String _userCreatedAt = '';
  String _documentId = '';

  static const String _fieldFullname = 'fullname';
  static const String _fieldBrandName = 'brand_name';
  static const String _fieldPhone = 'phone';
  static const String _fieldBio = 'bio';
  static const String _fieldDomainUrl = 'domain_url';
  static const String _fieldFont = 'font';
  static const String _fieldChangeLogoColor = 'change_logo_color';
  static const String _fieldSaveContact = 'save_contact';
  static const String _fieldViewPhoneNumber = 'view_phone_number';

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    _refreshUserData();
  }

  void _checkLoginStatus() {
    setState(() {
      _isLoggedIn = getIt<UserLocalStorage>().isLoggedIn;
      if (_isLoggedIn) {
        _loadUserData();
      }
    });
  }

  void _loadUserData() {
    final user = getIt<UserLocalStorage>();
    setState(() {
      _userFullName = user.userFullName;
      _userBrandName = user.userBrandName;
      _userPhone = user.userPhone;
      _userPathUrl = user.userPathUrl;
      _userLogoUrl = user.userLogoUrl;
      _userBio = user.userBio;
      _userDomainUrl = user.userDomainUrl;
      _userFont = user.userFont;
      _userPageType = user.userPageType;
      _userVisit = user.userVisit;
      _userChangeLogoColor = user.userChangeLogoColor;
      _userSaveContact = user.userSaveContact;
      _userViewPhoneNumber = user.userViewPhoneNumber;
      _userExpireDate = user.userExpireDate;
      _userCreatedAt = user.userCreatedAt;
      _documentId = user.documentId;
    });
  }

  Future<void> _refreshUserData() async {
    try {
      print('🔍 _refreshUserData: START');

      final current = getIt<UserLocalStorage>();
      final user = await getIt<UserRepository>()
          .findUserByPathUrl(current.userPathUrl)
          .then((r) => r.fold((_) => null, (u) => u));

      print('🔍 _refreshUserData: user = $user');

      if (user != null) {
        await getIt<LocalDataSource>().saveUserSession(user);

        print('🔍 _refreshUserData: session saved');

        // 🔄 به MainScreen اطلاع بده تا منو بر اساس page_type جدید بازسازی شود
        context.read<ProfileBloc>().add(const ProfileRefreshed());

        if (!mounted) return;
        _loadUserData();

        if (!mounted) return;
        _showSuccessSnackbar('اطلاعات با موفقیت به‌روزرسانی شد');
      }
    } catch (e, stackTrace) {
      print('❌ _refreshUserData ERROR: $e');
      print('❌ STACK TRACE: $stackTrace');

      if (!mounted) return;
      _showErrorSnackbar('خطا در به‌روزرسانی: $e');
    }
  }

  Future<void> _logout() async {
    // دیالوگ تأیید خروج
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8),
            Text('خروج از حساب'),
          ],
        ),
        content: const Text(
          'آیا مطمئن هستید که می‌خواهید از حساب خود خارج شوید؟',
        ),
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

    setState(() => _isLoading = true);
    await getIt<AuthRepository>().signOut();

    if (!mounted) return;
    setState(() {
      _isLoggedIn = false;
      _isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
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
    // 🚫 اگر حساب منقضی شده است، دیالوگ عمومی را نشان بده
    if (ExpiredAccountGuard.blockIfExpired(context)) return;

    EditFieldBottomSheet.show(
      context: context,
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
      chipOptions: chipOptions,
      selectedChips: selectedChips,
      isMultiSelectChip: isMultiSelectChip,
      chipDisplayName: _getFontDisplayName,
      onSave: _updateSingleField,
    );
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

  Future<void> _updateSingleField(String fieldKey, dynamic newValue) async {
    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> updates = {
        'documentId': _documentId,
        'fullname': _userFullName,
        'brandName': _userBrandName,
        'phone': _userPhone,
        'pathUrl': _userPathUrl,
        'bio': _userBio,
        'logoUrl': _userLogoUrl,
        'domainUrl': _userDomainUrl,
        'font': _userFont,
        'pageType': _userPageType,
        'changeLogoColor': _userChangeLogoColor,
        'saveContact': _userSaveContact,
        'viewPhoneNumber': _userViewPhoneNumber,
        'expireDate': _userExpireDate,
      };

      switch (fieldKey) {
        case _fieldFullname:
          updates['fullname'] = newValue.toString();
          break;
        case _fieldBrandName:
          updates['brandName'] = newValue.toString();
          break;
        case _fieldPhone:
          updates['phone'] = newValue.toString();
          break;
        case _fieldBio:
          updates['bio'] = newValue.toString();
          break;
        case _fieldDomainUrl:
          updates['domainUrl'] = newValue.toString();
          break;
        case _fieldFont:
          updates['font'] = newValue.toString();
          break;
        case _fieldChangeLogoColor:
          updates['changeLogoColor'] = newValue == 'true';
          break;
        case _fieldSaveContact:
          updates['saveContact'] = newValue == 'true';
          break;
        case _fieldViewPhoneNumber:
          updates['viewPhoneNumber'] = newValue == 'true';
          break;
      }

      final result = await getIt<UserRepository>().updateUser(
        documentId: updates['documentId'] as String,
        fullname: updates['fullname'] as String,
        brandName: updates['brandName'] as String,
        phone: updates['phone'] as String,
        pathUrl: updates['pathUrl'] as String,
        bio: updates['bio'] as String,
        logoUrl: updates['logoUrl'] as String,
        domainUrl: updates['domainUrl'] as String,
        font: updates['font'] as String,
        pageType: (updates['pageType'] as List).cast<String>(),
        changeLogoColor: updates['changeLogoColor'] as bool,
        saveContact: updates['saveContact'] as bool,
        viewPhoneNumber: updates['viewPhoneNumber'] as bool,
        expireDate: updates['expireDate'] as String,
      );

      final success = result.isRight();

      if (success) {
        final current = getIt<UserLocalStorage>();
        await getIt<LocalDataSource>().saveUserSession(
          UserModel(
            id: current.documentId,
            userId: current.userEmail,
            fullname: updates['fullname'] as String,
            brandName: updates['brandName'] as String,
            phone: updates['phone'] as String,
            pathUrl: updates['pathUrl'] as String,
            logoUrl: updates['logoUrl'] as String,
            bio: updates['bio'] as String,
            domainUrl: updates['domainUrl'] as String,
            fonts: updates['font'] as String,
            pageType: (updates['pageType'] as List).cast<String>(),
            visit: _userVisit,
            changeLogoColor: updates['changeLogoColor'] as bool,
            saveContact: updates['saveContact'] as bool,
            viewPhoneNumber: updates['viewPhoneNumber'] as bool,
            expireDate: updates['expireDate'] as String,
            createdAt: _userCreatedAt,
          ),
        );
        _loadUserData();
        _showSuccessSnackbar('اطلاعات با موفقیت به‌روزرسانی شد');
      } else {
        _showErrorSnackbar('به‌روزرسانی ناموفق بود');
      }
    } catch (e) {
      _showErrorSnackbar('خطا در به‌روزرسانی: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
        'پروفایل',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
      ),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00796B), Color(0xFF004D40)],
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
            onPressed: _refreshUserData,
            tooltip: 'به‌روزرسانی',
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ============================================================
  // 🎨 لوگو + اطلاعات کاربر
  // ============================================================
  Widget _buildHeaderSection() {
    final initials = _userFullName.isNotEmpty
        ? _userFullName.trim().split(' ').take(2).map((e) => e[0]).join()
        : '?';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00796B), Color(0xFF26A69A)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00796B).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // آواتار با badge
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: ImagePickerWithUploadAppwrite(
                    initialImageUrl: _userLogoUrl.isNotEmpty
                        ? _userLogoUrl
                        : null,
                    onImageUploaded: (url) async {
                      setState(() => _isLoading = true);
                      final success =
                          (await getIt<UserRepository>().updateUserLogo(
                            documentId: _documentId,
                            logoUrl: url,
                          )).isRight();
                      if (success) {
                        _userLogoUrl = url;
                        _showSuccessSnackbar(
                          'عکس پروفایل با موفقیت به‌روزرسانی شد',
                        );
                        await _refreshUserData();
                      } else {
                        _showErrorSnackbar('خطا در ذخیره عکس');
                      }
                      if (mounted) setState(() => _isLoading = false);
                    },
                    onImageDeleted: () async {
                      setState(() => _isLoading = true);
                      final success =
                          (await getIt<UserRepository>().updateUserLogo(
                            documentId: _documentId,
                            logoUrl: '',
                          )).isRight();
                      if (success) {
                        _userLogoUrl = '';
                        _showSuccessSnackbar('عکس پروفایل حذف شد');
                        await _refreshUserData();
                      } else {
                        _showErrorSnackbar('خطا در حذف عکس');
                      }
                      if (mounted) setState(() => _isLoading = false);
                    },
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    placeHolderIcon: Typicons.camera,
                    uploadFolder: 'profile_images',
                  ),
                ),
              ),
              // badge آپلود
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF00796B),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(
                  Typicons.camera,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // نام کامل
          Text(
            _userFullName.isNotEmpty ? _userFullName : 'کاربر',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          // برند
          if (_userBrandName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              _userBrandName,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 12),

          // لینک پروفایل
          if (_userPathUrl.isNotEmpty)
            InkWell(
              onTap: () {
                final url = 'https://tmlinks.ir/$_userPathUrl';
                _launchUrl(url);
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Typicons.link, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      'tmlinks.ir/$_userPathUrl',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Typicons.export_icon,
                      size: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 Page Type Badge
  // ============================================================
  Widget _buildPageTypeInfo() {
    final types = getIt<UserLocalStorage>().userPageType;

    // 🛡 لیست کامل دسترسی‌های ممکن بر اساس page_type
    const allAccess = <Map<String, dynamic>>[
      {'key': 'profile', 'label': 'پروفایل'},
      {'key': 'menu', 'label': 'منوها'},
      {'key': 'portfolio', 'label': 'نمونه کارها'},
      {'key': 'reserve', 'label': 'نوبت‌دهی'},
      {'key': 'banner', 'label': 'بنرها'},
      {'key': 'license', 'label': 'مجوزها'},
      {'key': 'dedicatedlink', 'label': 'لینک اختصاصی'},
      {'key': 'link', 'label': 'لینک‌ها'},
      {'key': 'address', 'label': 'آدرس‌ها'},
      {'key': 'cardnumber', 'label': 'کارت‌های بانکی'},
    ];

    final color = const Color(0xFF7B1FA2);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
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
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Typicons.lock, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سطح دسترسی (page_type)',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      types.isEmpty
                          ? 'بدون دسترسی'
                          : '${types.length} دسترسی فعال',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allAccess.map((item) {
              final granted = types.contains(item['key']);
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: granted ? Colors.green.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: granted
                        ? Colors.green.shade300
                        : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      granted ? Typicons.check_outline : Typicons.cancel,
                      size: 12,
                      color: granted
                          ? Colors.green.shade700
                          : Colors.grey.shade500,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: granted
                            ? Colors.green.shade800
                            : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 🎨 گروه‌بندی فیلدها
  // ============================================================
  Widget _buildFieldsSection(List<EditFieldConfig> fields) {
    // گروه‌بندی
    final personalFields = fields
        .where(
          (f) =>
              f.key == _fieldFullname ||
              f.key == _fieldBrandName ||
              f.key == _fieldPhone ||
              f.key == _fieldBio,
        )
        .toList();

    final settingsFields = fields
        .where((f) => f.key == _fieldDomainUrl || f.key == _fieldFont)
        .toList();

    final preferencesFields = fields
        .where(
          (f) =>
              f.key == _fieldChangeLogoColor ||
              f.key == _fieldSaveContact ||
              f.key == _fieldViewPhoneNumber,
        )
        .toList();

    return Column(
      children: [
        // 👤 اطلاعات شخصی
        _buildFieldGroup(
          title: 'اطلاعات شخصی',
          icon: Typicons.user,
          color: const Color(0xFF3949AB),
          fields: personalFields,
        ),
        const SizedBox(height: 12),

        // ⚙️ تنظیمات صفحه
        _buildFieldGroup(
          title: 'تنظیمات صفحه',
          icon: Typicons.cog,
          color: const Color(0xFFF57C00),
          fields: settingsFields,
        ),
        const SizedBox(height: 12),

        // 🎛️ تنظیمات نمایش
        _buildFieldGroup(
          title: 'تنظیمات نمایش',
          icon: Typicons.video,
          color: const Color(0xFF7B1FA2),
          fields: preferencesFields,
        ),
      ],
    );
  }

  Widget _buildFieldGroup({
    required String title,
    required IconData icon,
    required Color color,
    required List<EditFieldConfig> fields,
  }) {
    if (fields.isEmpty) return const SizedBox.shrink();

    return Container(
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
          // هدر گروه
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ],
            ),
          ),
          // آیتم‌ها
          ...fields.asMap().entries.map((entry) {
            final index = entry.key;
            final field = entry.value;
            final isLast = index == fields.length - 1;
            return _buildFieldTile(field, color, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildFieldTile(EditFieldConfig field, Color groupColor, bool isLast) {
    return Column(
      children: [
        InkWell(
          onTap: () => _handleFieldTap(field),
          borderRadius: isLast
              ? const BorderRadius.vertical(bottom: Radius.circular(20))
              : BorderRadius.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: groupColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(field.icon, color: groupColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        field.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        field.displayValue,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: groupColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Typicons.pencil, color: groupColor, size: 14),
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 70,
            endIndent: 16,
            color: Colors.grey.shade100,
          ),
      ],
    );
  }

  void _handleFieldTap(EditFieldConfig field) {
    switch (field.type) {
      case EditFieldType.switchField:
        _showEditModal(
          fieldKey: field.key,
          label: field.label,
          currentValue: '',
          icon: field.icon,
          isSwitch: true,
          switchValue: field.switchValue ?? false,
        );
        break;

      case EditFieldType.chipSingle:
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

      case EditFieldType.chipMulti:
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

      case EditFieldType.multiline:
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

      case EditFieldType.phone:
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
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showErrorSnackbar('باز کردن لینک ناموفق بود');
    }
  }

  // ============================================================
  // 🎯 Build
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: _buildAppBar(),
      body: _isLoggedIn
          ? _buildProfileContent()
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildProfileContent() {
    final editableFields = [
      EditFieldConfig(
        key: _fieldFullname,
        label: 'نام کامل',
        value: _userFullName,
        icon: Typicons.user,
        type: EditFieldType.text,
      ),
      EditFieldConfig(
        key: _fieldBrandName,
        label: 'نام برند',
        value: _userBrandName,
        icon: Typicons.briefcase,
        type: EditFieldType.text,
      ),
      EditFieldConfig(
        key: _fieldPhone,
        label: 'شماره تماس',
        value: _userPhone,
        icon: Typicons.headphones,
        type: EditFieldType.phone,
      ),
      EditFieldConfig(
        key: _fieldBio,
        label: 'بیوگرافی',
        value: _userBio,
        icon: Typicons.pencil,
        type: EditFieldType.multiline,
        maxLength: 800,
      ),
      EditFieldConfig(
        key: _fieldDomainUrl,
        label: 'آدرس دامنه',
        value: _userDomainUrl,
        icon: Typicons.globe,
        type: EditFieldType.text,
        hint: 'مثال: mysite.com',
      ),
      EditFieldConfig(
        key: _fieldFont,
        label: 'فونت',
        value: _userFont,
        icon: Typicons.comment,
        type: EditFieldType.chipSingle,
        options: ['vazir', 'dm', 'mh', 'vb'],
      ),
      EditFieldConfig(
        key: _fieldChangeLogoColor,
        label: 'تغییر تم روی لوگو',
        value: _userChangeLogoColor ? 'فعال' : 'غیرفعال',
        icon: Typicons.bookmark,
        type: EditFieldType.switchField,
        switchValue: _userChangeLogoColor,
      ),
      EditFieldConfig(
        key: _fieldSaveContact,
        label: 'ذخیره در مخاطبین',
        value: _userSaveContact ? 'فعال' : 'غیرفعال',
        icon: Typicons.contacts,
        type: EditFieldType.switchField,
        switchValue: _userSaveContact,
      ),
      EditFieldConfig(
        key: _fieldViewPhoneNumber,
        label: 'نمایش شماره تماس',
        value: _userViewPhoneNumber ? 'فعال' : 'غیرفعال',
        icon: Typicons.eye,
        type: EditFieldType.switchField,
        switchValue: _userViewPhoneNumber,
      ),
    ];

    return RefreshIndicator(
      onRefresh: _refreshUserData,
      color: const Color(0xFF00796B),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🎨 هدر با آواتار
            _buildHeaderSection(),
            const SizedBox(height: 16),

            // 📌 نوع حساب
            _buildPageTypeInfo(),
            const SizedBox(height: 8),

            // 📋 فیلدها (گروه‌بندی‌شده)
            _buildFieldsSection(editableFields),
            const SizedBox(height: 20),

            // 🚪 دکمه خروج
            _buildLogoutButton(),
            const SizedBox(height: 12),

            // نسخه
            Center(
              child: Text(
                'نسخه ۱.۰.۰',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), Color(0xFFC62828)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53935).withOpacity(0.35),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _logout,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: _isLoading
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
                      Icon(
                        Typicons.power_outline,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'خروج از حساب',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class EditFieldBottomSheet extends StatefulWidget {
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
  final List<String>? chipOptions;
  final List<String>? selectedChips;
  final bool isMultiSelectChip;

  /// برای نمایش نام فارسی گزینه‌های chipSingle (مثل فونت‌ها).
  /// اگه لازم نداری، ندش - پیش‌فرض همون مقدار خام رو نشون می‌ده.
  final String Function(String value)? chipDisplayName;

  /// همون امضای _updateSingleField فعلی‌ات - بدون هیچ تغییری
  final Future<void> Function(String fieldKey, dynamic newValue) onSave;

  const EditFieldBottomSheet({
    super.key,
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
    this.chipOptions,
    this.selectedChips,
    this.isMultiSelectChip = false,
    this.chipDisplayName,
    required this.onSave,
  });

  /// باز کردن باتم‌شیت ویرایش فیلد با WoltModalSheet.
  ///
  /// از WoltModalSheet استفاده می‌کند (مانند کارت بانکی) تا هنگام باز شدن
  /// کیبورد، باتم‌شیت بالای کیبورد قرار بگیرد و فیلدها قابل مشاهده بمانند.
  static void show({
    required BuildContext context,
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
    String Function(String value)? chipDisplayName,
    required Future<void> Function(String fieldKey, dynamic newValue) onSave,
  }) {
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
                gradient: LinearGradient(
                  colors: [Color(0xFF00796B), Color(0xFF004D40)],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Center(child: Icon(icon, size: 44, color: Colors.white)),
            ),
            pageTitle: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'ویرایش $label',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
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
                    child: EditFieldBottomSheet(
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
                      chipOptions: chipOptions,
                      selectedChips: selectedChips,
                      isMultiSelectChip: isMultiSelectChip,
                      chipDisplayName: chipDisplayName,
                      onSave: onSave,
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

  @override
  State<EditFieldBottomSheet> createState() => _EditFieldBottomSheetState();
}

class _EditFieldBottomSheetState extends State<EditFieldBottomSheet> {
  // ✅ ساخته می‌شن فقط یک بار، در initState
  late final TextEditingController textController;
  late final FocusNode focusNode;

  late bool _switchValue;
  late String _singleChipValue;
  late List<String> _multiChipValues;

  bool _isSaving = false;

  bool get _isSingleChip =>
      widget.chipOptions != null &&
      widget.chipOptions!.isNotEmpty &&
      !widget.isMultiSelectChip;

  bool get _isMultiChip =>
      widget.chipOptions != null &&
      widget.chipOptions!.isNotEmpty &&
      widget.isMultiSelectChip;

  bool get _isPlainTextField =>
      !widget.isSwitch && !_isSingleChip && !_isMultiChip;

  @override
  void initState() {
    super.initState();

    textController = TextEditingController(text: widget.currentValue);
    focusNode = FocusNode();

    _switchValue = widget.switchValue;

    _singleChipValue = widget.selectedChips?.isNotEmpty == true
        ? widget.selectedChips!.first
        : (widget.chipOptions?.isNotEmpty == true
              ? widget.chipOptions!.first
              : '');

    _multiChipValues = List.from(widget.selectedChips ?? []);

    if (_isPlainTextField) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) focusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    // ✅ dispose واقعی - در نسخه‌ی قبلی FocusNode اصلاً dispose نمی‌شد
    textController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    dynamic valueToSave;

    if (widget.isSwitch) {
      valueToSave = _switchValue.toString();
    } else if (_isSingleChip) {
      valueToSave = _singleChipValue;
    } else if (_isMultiChip) {
      valueToSave = _multiChipValues;
    } else {
      final newValue = textController.text.trim();
      if (newValue.isEmpty && widget.fieldKey != 'bio') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('خطا: لطفاً مقدار را وارد کنید'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      valueToSave = newValue;
    }

    setState(() => _isSaving = true);

    Navigator.pop(context); // بستن بات‌شیت قبل از کار async روی صفحه‌ی اصلی
    await widget.onSave(widget.fieldKey, valueToSave);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isSwitch)
            _buildSwitchField()
          else if (_isSingleChip)
            _buildSingleChipField()
          else if (_isMultiChip)
            _buildMultiChipField()
          else
            _buildTextField(),

          const SizedBox(height: 16),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildSwitchField() {
    return Column(
      children: [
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
                activeColor: Colors.blue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSingleChipField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'گزینه مورد نظر را انتخاب کنید:',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.chipOptions!.map((chip) {
            final isSelected = _singleChipValue == chip;
            return FilterChip(
              label: Text(widget.chipDisplayName?.call(chip) ?? chip),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _singleChipValue = chip);
              },
              selectedColor: Colors.blue.shade100,
              backgroundColor: Colors.grey.shade50,
              side: BorderSide(
                color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                width: 1.5,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildMultiChipField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'گزینه‌های مورد نظر را انتخاب کنید:',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: widget.chipOptions!.map((chip) {
            final isSelected = _multiChipValues.contains(chip);
            return FilterChip(
              label: Text(chip),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    if (!_multiChipValues.contains(chip))
                      _multiChipValues.add(chip);
                  } else {
                    _multiChipValues.remove(chip);
                  }
                });
              },
              selectedColor: Colors.blue.shade100,
              backgroundColor: Colors.grey.shade50,
              side: BorderSide(
                color: isSelected ? Colors.blue.shade400 : Colors.grey.shade300,
                width: 1.5,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: textController,
      focusNode: focusNode,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon, color: Colors.blue),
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
      textDirection: TextDirection.rtl,
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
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
}

enum EditFieldType {
  text,
  phone,
  multiline,
  switchField,
  chipSingle,
  chipMulti,
}

class EditFieldConfig {
  final String key;
  final String label;
  final String value;
  final IconData icon;
  final EditFieldType type;
  final int? maxLength;
  final String? hint;
  final List<String>? options;
  final bool? switchValue;

  EditFieldConfig({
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
    if (type == EditFieldType.switchField) {
      return switchValue == true ? 'فعال ✅' : 'غیرفعال ❌';
    }
    if (type == EditFieldType.chipSingle || type == EditFieldType.chipMulti) {
      return value.isNotEmpty ? value : 'انتخاب نشده';
    }
    return value.isNotEmpty ? value : 'خالی';
  }
}
