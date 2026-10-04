part of 'user_management_bloc.dart';

/// رویدادهای بلاک مدیریت کاربران.
sealed class UserManagementEvent extends Equatable {
  const UserManagementEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری لیست کاربران.
final class UsersLoadRequested extends UserManagementEvent {
  const UsersLoadRequested();
}
