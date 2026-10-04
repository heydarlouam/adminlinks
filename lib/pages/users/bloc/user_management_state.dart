part of 'user_management_bloc.dart';

/// وضعیت بلاک مدیریت کاربران.
final class UserManagementState extends Equatable {
  const UserManagementState({
    this.status = UserManagementStatus.initial,
    this.users = const [],
    this.message,
  });

  final UserManagementStatus status;
  final List<Map<String, dynamic>> users;
  final String? message;

  UserManagementState copyWith({
    UserManagementStatus? status,
    List<Map<String, dynamic>>? users,
    String? message,
  }) {
    return UserManagementState(
      status: status ?? this.status,
      users: users ?? this.users,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, users, message];
}

enum UserManagementStatus { initial, loading, success, failure }
