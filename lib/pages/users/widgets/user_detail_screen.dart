import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:adminlinks/utils/user_avatar.dart';
import 'package:adminlinks/utils/user_expiry.dart';
import 'package:flutter/material.dart';

import 'package:fluttericon/typicons_icons.dart';

class UserDetailScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final List<String> pageTypes;

  const UserDetailScreen({
    super.key,
    required this.user,
    required this.pageTypes,
  });

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Set<String> _selected;
  late final Set<String> _initial;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.pageTypes.toSet();
    _initial = widget.pageTypes.toSet();
  }

  bool get _hasChanges => !_areEqual(_selected, _initial);

  bool _areEqual(Set<String> a, Set<String> b) {
    if (a.length != b.length) return false;
    return a.containsAll(b);
  }

  Future<void> _save() async {
    if (!_hasChanges) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تغییری برای ذخیره وجود ندارد'),
          backgroundColor: Colors.grey,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final ok = (await getIt<UserRepository>().updateUserPageTypes(
      documentId: widget.user['id'].toString(),
      pageTypes: _selected.toList(),
    )).isRight();
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('دسترسی‌های کاربر با موفقیت به‌روزرسانی شد'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطا در به‌روزرسانی دسترسی‌ها'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminTypes = getIt<UserLocalStorage>().userPageType;
    final fullname = (widget.user['fullname']?.toString() ?? '').trim();
    final pathUrl = (widget.user['path_url']?.toString() ?? '').trim();
    final displayName = fullname.isNotEmpty
        ? fullname
        : (pathUrl.isNotEmpty ? pathUrl : 'کاربر');
    final logoUrl = widget.user['logo_url']?.toString() ?? '';
    final expired = isUserExpired(widget.user);
    final daysLeft = userExpiryDays(widget.user);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        title: Text(
          displayName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3949AB), Color(0xFF1A237E)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 👤 کارت اطلاعات کاربر
            _buildUserHeader(
              displayName: displayName,
              logoUrl: logoUrl,
              expired: expired,
              daysLeft: daysLeft,
            ),
            const SizedBox(height: 16),

            // 🔐 بخش دسترسی‌ها
            _buildAccessSection(adminTypes),
            const SizedBox(height: 96),
          ],
        ),
      ),
      bottomNavigationBar: _buildSaveButton(),
    );
  }

  Widget _buildUserHeader({
    required String displayName,
    required String logoUrl,
    required bool expired,
    required int? daysLeft,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3949AB).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          UserAvatar(
            imageUrl: logoUrl,
            name: displayName,
            radius: 44,
            isMe: false,
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if ((widget.user['brand_name']?.toString() ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.user['brand_name'].toString(),
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withOpacity(0.85),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),

          // وضعیت اعتبار
          if (expired || daysLeft != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: expired
                    ? Colors.red.shade400.withOpacity(0.9)
                    : (daysLeft! <= 7
                          ? Colors.orange.shade400.withOpacity(0.9)
                          : Colors.green.shade400.withOpacity(0.9)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    expired
                        ? Typicons.cancel
                        : (daysLeft! <= 7 ? Typicons.warning : Typicons.ok),
                    size: 13,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    expired
                        ? 'حساب منقضی شده (${daysLeft!.abs()} روز گذشته)'
                        : (daysLeft == 0
                              ? 'امروز منقضی می‌شود'
                              : '$daysLeft روز تا انقضا'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),

          // اطلاعات تماس
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _infoRow(
                  Typicons.link,
                  'آدرس پیج',
                  widget.user['path_url']?.toString(),
                ),
                _divider(),
                _infoRow(
                  Typicons.phone_outline,
                  'شماره تماس',
                  widget.user['phone']?.toString(),
                ),
                _divider(),
                _infoRow(
                  Typicons.calendar,
                  'تاریخ انقضا',
                  userExpiryText(widget.user),
                ),
                _divider(),
                _infoRow(
                  Typicons.clock,
                  'تاریخ ساخت',
                  userCreatedText(widget.user),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(height: 1, color: Colors.white.withOpacity(0.15)),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    final text = (value ?? '').trim();
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white.withOpacity(0.8)),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.75)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text.isNotEmpty ? text : '—',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 12.5,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildAccessSection(List<String> adminTypes) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // هدر بخش
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3949AB).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Typicons.lock,
                  size: 18,
                  color: Color(0xFF3949AB),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'مدیریت دسترسی‌ها',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A237E),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3949AB).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_selected.length} از ${adminTypes.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3949AB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'فقط از بین دسترسی‌های خود شما قابل انتخاب هستند',
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),

          // لیست دسترسی‌ها
          if (adminTypes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'شما هیچ دسترسی فعالی ندارید',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...adminTypes.map(_buildAccessTile),
        ],
      ),
    );
  }

  Widget _buildAccessTile(String type) {
    final selected = _selected.contains(type);
    final info = accessInfo(type);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: selected ? info.color.withOpacity(0.05) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? info.color.withOpacity(0.4) : Colors.grey.shade200,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            setState(() {
              if (selected) {
                _selected.remove(type);
              } else {
                _selected.add(type);
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                // آیکون
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: selected ? info.color : info.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    info.icon,
                    size: 18,
                    color: selected ? Colors.white : info.color,
                  ),
                ),
                const SizedBox(width: 10),

                // متن
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: selected
                              ? info.color
                              : const Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        type,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),

                // چک باکس
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: selected ? info.color : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: selected ? info.color : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? const Icon(Typicons.ok, size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: (_saving || !_hasChanges) ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3949AB),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              disabledForegroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'تأیید و ذخیره دسترسی‌ها',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }
}

/// اطلاعات نمایشی هر نوع دسترسی (آیکون + رنگ + برچسب).
class AccessInfo {
  const AccessInfo({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

/// برچسب فارسی برای هر نوع صفحه
String pageTypeLabel(String key) {
  const labels = {
    'profile': 'پروفایل',
    'menu': 'منو',
    'portfolio': 'نمونه‌کار',
    'reserve': 'ساعات کاری و نوبت‌دهی',
    'banner': 'بنرها',
    'license': 'مجوزها',
    'dedicatedlink': 'لینک اختصاصی',
    'link': 'لینک‌ها',
    'address': 'آدرس‌ها',
    'cardnumber': 'کارت‌های بانکی',
    'basic': 'پایه',
  };
  return labels[key] ?? key;
}

/// آیکون و رنگِ هر نوع دسترسی (هماهنگ با منوی کناری).
AccessInfo accessInfo(String key) {
  const all = <String, AccessInfo>{
    'profile': AccessInfo(
      label: 'پروفایل',
      icon: Typicons.user,
      color: Color(0xFF00796B),
    ),
    'menu': AccessInfo(
      label: 'منو',
      icon: Typicons.menu,
      color: Color(0xFF0288D1),
    ),
    'portfolio': AccessInfo(
      label: 'نمونه‌کار',
      icon: Typicons.briefcase,
      color: Color(0xFF7B1FA2),
    ),
    'reserve': AccessInfo(
      label: 'ساعات کاری و نوبت‌دهی',
      icon: Typicons.clock,
      color: Color(0xFFF57C00),
    ),
    'banner': AccessInfo(
      label: 'بنرها',
      icon: Typicons.picture,
      color: Color(0xFFD81B60),
    ),
    'license': AccessInfo(
      label: 'مجوزها',
      icon: Typicons.certificate,
      color: Color(0xFF00897B),
    ),
    'dedicatedlink': AccessInfo(
      label: 'لینک اختصاصی',
      icon: Typicons.star,
      color: Color(0xFF5E35B1),
    ),
    'link': AccessInfo(
      label: 'لینک‌ها',
      icon: Typicons.link,
      color: Color(0xFF3949AB),
    ),
    'address': AccessInfo(
      label: 'آدرس‌ها',
      icon: Typicons.location,
      color: Color(0xFF00838F),
    ),
    'cardnumber': AccessInfo(
      label: 'کارت‌های بانکی',
      icon: Typicons.credit_card,
      color: Color(0xFFFFA000),
    ),
    'basic': AccessInfo(
      label: 'پایه',
      icon: Typicons.box,
      color: Color(0xFF616161),
    ),
  };
  return all[key] ??
      AccessInfo(
        label: pageTypeLabel(key),
        icon: Typicons.cog,
        color: const Color(0xFF616161),
      );
}
