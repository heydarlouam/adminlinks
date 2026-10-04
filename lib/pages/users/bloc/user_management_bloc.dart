import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'user_management_event.dart';
part 'user_management_state.dart';

/// بلاک مدیریت کاربران (فقط ادمین).
class UserManagementBloc
    extends Bloc<UserManagementEvent, UserManagementState> {
  UserManagementBloc() : super(const UserManagementState()) {
    on<UsersLoadRequested>(_onLoadRequested);
  }

  final _repository = getIt<UserRepository>();

  Future<void> _onLoadRequested(
    UsersLoadRequested event,
    Emitter<UserManagementState> emit,
  ) async {
    emit(state.copyWith(status: UserManagementStatus.loading, message: null));
    final result = await _repository.listUsers();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: UserManagementStatus.failure,
          message: failure.message,
        ),
      ),
      (users) => emit(
        state.copyWith(
          status: UserManagementStatus.success,
          users: users.map((u) => u.toMap()).toList(),
          message: null,
        ),
      ),
    );
  }
}
