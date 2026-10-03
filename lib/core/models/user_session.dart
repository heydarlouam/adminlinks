import 'package:json_annotation/json_annotation.dart';

import 'user_model.dart';

part 'user_session.g.dart';

/// User session stored in SharedPreferences (offline layer).
///
/// این مدل نمایانگر اطلاعاتی است که پس از ورود در حافظهٔ محلی ذخیره
/// می‌شود تا برنامه بتواند بدون درخواست مجدد از سرور کار کند.
@JsonSerializable(explicitToJson: true)
class UserSession {
  const UserSession({
    this.userId = '',
    this.email = '',
    this.role = 'user',
    this.documentId = '',
    this.isLoggedIn = false,
    this.user,
  });

  /// شناسهٔ پروفایل (ردیف جدول profiles).
  final String userId;

  final String email;

  /// نقش کاربر (admin / user).
  final String role;

  final String documentId;

  final bool isLoggedIn;

  /// اطلاعات کامل پروفایل کاربر.
  final UserModel? user;

  bool get isAdmin => role == 'admin';

  UserSession copyWith({
    String? userId,
    String? email,
    String? role,
    String? documentId,
    bool? isLoggedIn,
    UserModel? user,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      role: role ?? this.role,
      documentId: documentId ?? this.documentId,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      user: user ?? this.user,
    );
  }

  factory UserSession.fromMap(Map<String, dynamic> map) {
    return UserSession(
      userId: map['user_id']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      role: map['role']?.toString() ?? 'user',
      documentId: map['document_id']?.toString() ?? '',
      isLoggedIn: map['is_logged_in'] == true,
      user: map['user'] is Map
          ? UserModel.fromMap(Map<String, dynamic>.from(map['user']))
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'email': email,
    'role': role,
    'document_id': documentId,
    'is_logged_in': isLoggedIn,
    if (user != null) 'user': user!.toMap(),
  };

  factory UserSession.fromJson(Map<String, dynamic> json) =>
      _$UserSessionFromJson(json);

  @override
  String toString() =>
      'UserSession(userId: $userId, email: $email, role: $role, isLoggedIn: $isLoggedIn)';
}
