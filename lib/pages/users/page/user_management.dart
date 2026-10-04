import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/injection.dart';

import 'package:adminlinks/pages/users/bloc/user_management_bloc.dart';
import 'package:adminlinks/pages/users/widgets/user_detail_screen.dart';

import 'package:adminlinks/utils/user_avatar.dart';
import 'package:adminlinks/utils/user_expiry.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:fluttericon/typicons_icons.dart';

/// 📋 لیست تمام کاربران (فقط ادمین)
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late final UserManagementBloc _bloc;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _bloc = context.read<UserManagementBloc>();
    _bloc.add(const UsersLoadRequested());
  }

  @override
  void dispose() {
    _bloc.close();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<String> _parsePageTypes(dynamic value) {
    if (value == null) return [];
    return value
        .toString()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  List<Map<String, dynamic>> get _filteredUsers {
    final users = _bloc.state.users;
    if (_searchQuery.trim().isEmpty) return users;
    final query = _searchQuery.trim().toLowerCase();
    return users.where((user) {
      final name = (user['fullname']?.toString() ?? '').toLowerCase();
      final path = (user['path_url']?.toString() ?? '').toLowerCase();
      final phone = (user['phone']?.toString() ?? '').toLowerCase();
      final brand = (user['brand_name']?.toString() ?? '').toLowerCase();
      return name.contains(query) ||
          path.contains(query) ||
          phone.contains(query) ||
          brand.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'مدیریت کاربران',
          style: TextStyle(fontWeight: FontWeight.bold),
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
        actions: [
          IconButton(
            icon: const Icon(Typicons.arrows_cw),
            onPressed: () => _bloc.add(const UsersLoadRequested()),
            tooltip: 'بارگذاری مجدد',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // 🔍 جستجو + آمار
          _buildSearchAndStats(),
          const SizedBox(height: 8),

          // 📋 لیست
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildSearchAndStats() {
    final total = _bloc.state.users.length;
    final expired = _bloc.state.users.where((u) => isUserExpired(u)).length;
    final active = total - expired;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // 🔍 فیلد جستجو
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'جستجو بر اساس نام، آدرس، برند یا شماره...',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: Colors.grey.shade500,
                ),
                prefixIcon: const Icon(Typicons.search, size: 18),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Typicons.cancel_circled, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFF3949AB),
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(height: 12),

          // 📊 آمار
          Row(
            children: [
              Expanded(
                child: _buildStatChip(
                  label: 'کل کاربران',
                  value: '$total',
                  icon: Typicons.users,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatChip(
                  label: 'فعال',
                  value: '$active',
                  icon: Typicons.check_outline,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatChip(
                  label: 'منقضی',
                  value: '$expired',
                  icon: Typicons.cancel,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required String label,
    required String value,
    required IconData icon,
    Color color = Colors.white,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return BlocConsumer<UserManagementBloc, UserManagementState>(
      listener: (context, state) {
        final message = state.message;
        if (message == null) return;
        if (state.status == UserManagementStatus.failure) {
          _showErrorSnackbar(message);
        }
      },
      builder: (context, state) {
        if (state.status == UserManagementStatus.loading) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF3949AB)),
          );
        }

        if (state.status == UserManagementStatus.failure) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Typicons.warning, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    state.message ?? 'خطا در بارگذاری کاربران',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _bloc.add(const UsersLoadRequested()),
                    icon: const Icon(Typicons.arrows_cw, size: 18),
                    label: const Text('تلاش مجدد'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3949AB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final users = _filteredUsers;

        if (state.users.isEmpty) {
          return _buildEmptyState(
            'کاربری یافت نشد',
            'هنوز هیچ کاربری ثبت نشده است',
          );
        }

        if (users.isEmpty) {
          return _buildEmptyState(
            'نتیجه‌ای یافت نشد',
            'برای «$_searchQuery» کاربری پیدا نشد',
          );
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return _buildUserCard(user);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Typicons.info_outline, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final pageTypes = _parsePageTypes(user['page_type']);
    final isMe = user['user_id'] == getIt<UserLocalStorage>().userId;
    final expired = isUserExpired(user);
    final daysLeft = userExpiryDays(user);
    final logoUrl = user['logo_url']?.toString() ?? '';
    final fullname = (user['fullname']?.toString() ?? '').trim();
    final pathUrl = (user['path_url']?.toString() ?? '').trim();
    final brandName = (user['brand_name']?.toString() ?? '').trim();
    final phone = (user['phone']?.toString() ?? '').trim();
    final displayName = fullname.isNotEmpty
        ? fullname
        : (pathUrl.isNotEmpty ? pathUrl : 'بدون نام');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMe
              ? const Color(0xFF3949AB).withOpacity(0.4)
              : Colors.grey.shade200,
          width: isMe ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isMe
                ? const Color(0xFF3949AB).withOpacity(0.12)
                : Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: isMe
              ? null
              : () async {
                  final changed = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          UserDetailScreen(user: user, pageTypes: pageTypes),
                    ),
                  );
                  if (changed == true) {
                    _bloc.add(const UsersLoadRequested());
                  }
                },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // آواتار
                UserAvatar(
                  imageUrl: logoUrl,
                  name: displayName,
                  radius: 28,
                  isMe: isMe,
                ),
                const SizedBox(width: 12),

                // اطلاعات
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // نام + نشان ادمین
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A237E),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isMe) ...[
                            const SizedBox(width: 8),
                            _buildAdminBadge(),
                          ],
                          if (expired && !isMe) ...[
                            const SizedBox(width: 8),
                            _buildExpiredBadge(daysLeft),
                          ],
                        ],
                      ),
                      if (brandName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          brandName,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 6),

                      // آدرس + شماره
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          if (pathUrl.isNotEmpty)
                            _buildMetaItem(
                              Typicons.link,
                              'tmlinks.ir/$pathUrl',
                            ),
                          if (phone.isNotEmpty)
                            _buildMetaItem(Typicons.phone_outline, phone),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // دسترسی‌ها
                      _buildAccessChips(pageTypes),
                    ],
                  ),
                ),
                if (!isMe)
                  const Icon(Typicons.left_open, color: Colors.grey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'ادمین',
        style: TextStyle(color: Colors.white, fontSize: 10),
      ),
    );
  }

  Widget _buildExpiredBadge(int? daysLeft) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200, width: 1),
      ),
      child: Text(
        daysLeft != null && daysLeft < 0
            ? 'منقضی (${daysLeft.abs()} روز)'
            : 'منقضی',
        style: TextStyle(
          color: Colors.red.shade700,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMetaItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildAccessChips(List<String> pageTypes) {
    if (pageTypes.isEmpty) {
      return Text(
        'بدون دسترسی',
        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
      );
    }

    final labels = pageTypes.map(pageTypeLabel).toList();
    final visible = labels.take(3).toList();
    final extra = labels.length - visible.length;

    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: [
        ...visible.map(
          (label) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF3949AB).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF3949AB).withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF3949AB),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        if (extra > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '+$extra',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}
