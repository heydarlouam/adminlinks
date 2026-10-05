import 'package:adminlinks/pages/auth/page/auth_login.dart';
import 'package:adminlinks/pages/auth/bloc/auth_bloc.dart';

import 'package:adminlinks/pages/global/expired_account_guard.dart';
import 'package:adminlinks/data/datasources/local/expiry_local_storage.dart';
import 'package:adminlinks/injection.dart';
import 'package:adminlinks/pages/profile/bloc/profile_section_bloc.dart';

import 'package:adminlinks/pages/global/uplouad_appwrite.dart';
import 'package:adminlinks/pages/profile/widgets/edit_field_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;

  const ProfileScreen({super.key, this.onMenuPressed});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileSectionBloc _bloc;

  String get _userFullName => _bloc.state.userFullName;
  String get _userBrandName => _bloc.state.userBrandName;
  String get _userPhone => _bloc.state.userPhone;
  String get _userPathUrl => _bloc.state.userPathUrl;
  String get _userLogoUrl => _bloc.state.userLogoUrl;
  String get _userBio => _bloc.state.userBio;
  String get _userDomainUrl => _bloc.state.userDomainUrl;
  String get _userFont => _bloc.state.userFont;
  bool get _userChangeLogoColor => _bloc.state.userChangeLogoColor;
  bool get _userSaveContact => _bloc.state.userSaveContact;
  bool get _userViewPhoneNumber => _bloc.state.userViewPhoneNumber;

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
    _bloc = context.read<ProfileSectionBloc>();
    _bloc.add(const ProfileSectionLoadRequested());
    _bloc.add(const ProfileSectionRefreshRequested());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _refreshUserData() async {
    _bloc.add(const ProfileSectionRefreshRequested());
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

    _bloc.add(const ProfileSectionLogoutRequested());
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
    _bloc.add(
      ProfileSectionFieldUpdated(fieldKey: fieldKey, newValue: newValue),
    );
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
    final isExpired = ExpiredAccountGuard.isExpired;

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
                      _bloc.add(ProfileSectionLogoUpdated(url));
                    },
                    onImageDeleted: () async {
                      _bloc.add(const ProfileSectionLogoUpdated(''));
                    },
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    placeHolderIcon: Typicons.camera,
                    uploadFolder: 'profile_images',
                    // 🚫 اگر حساب منقضی شده باشد، آپلود/حذف لوگو مسدود می‌شود
                    isExpired: ExpiredAccountGuard.isExpired,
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

          // 🚫 بنرِ «اعتبار حساب به پایان رسیده»
          if (isExpired) _buildExpiredBanner(),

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
  // 🚫 بنرِ اعتبارِ تمام‌شده (داخل هدر)
  // ============================================================
  Widget _buildExpiredBanner() {
    final daysOverdue = ExpiredAccountGuard.daysOverdue;
    final expiryStorage = getIt<ExpiryLocalStorage>();

    String overdueText;
    if (daysOverdue <= 0) {
      overdueText = 'امروز اعتبار حساب شما به پایان می‌رسد.';
    } else if (daysOverdue == 1) {
      overdueText = '۱ روز از پایان اعتبار حساب شما می‌گذرد.';
    } else if (daysOverdue < 30) {
      overdueText = '$daysOverdue روز از پایان اعتبار حساب شما می‌گذرد.';
    } else {
      final months = (daysOverdue / 30).floor();
      overdueText = '$months ماه از پایان اعتبار حساب شما می‌گذرد.';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.red.shade300, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Typicons.lock, color: Colors.red.shade700, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'اعتبار حساب به پایان رسیده است',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            overdueText,
            style: TextStyle(color: Colors.red.shade800, fontSize: 11),
          ),
          if (expiryStorage.expireDate.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'تاریخ پایان اعتبار: ${expiryStorage.expireDateFormatted}',
              style: TextStyle(color: Colors.red.shade600, fontSize: 10),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  ExpiredAccountGuard.showExpiredAccountDialog(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Typicons.info, size: 14),
              label: const Text(
                'مشاهده جزئیات و فعال‌سازی',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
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
    final types = _bloc.state.userPageType;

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
    return BlocConsumer<ProfileSectionBloc, ProfileSectionState>(
      listener: (context, state) {
        if (state.message != null) {
          if (state.status == ProfileSectionStatus.failure) {
            _showErrorSnackbar(state.message!);
          } else {
            _showSuccessSnackbar(state.message!);
          }
        }

        // خروج از حساب: پس از signOut موفق، به صفحه ورود می‌رویم
        if (!state.isLoggedIn && state.status == ProfileSectionStatus.success) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BlocProvider<AuthBloc>(
                create: (_) => AuthBloc(),
                child: const AuthScreen(),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FB),
          appBar: _buildAppBar(),
          body: state.isLoggedIn
              ? _buildProfileContent()
              : const Center(child: CircularProgressIndicator()),
        );
      },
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
    final isLoading = _bloc.state.status == ProfileSectionStatus.loading;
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
          onTap: isLoading ? null : _logout,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: isLoading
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
