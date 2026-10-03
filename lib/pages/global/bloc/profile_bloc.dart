import 'package:bloc/bloc.dart';

import 'profile_event.dart';
import 'profile_state.dart';

/// 🔄 بلاک گلوبال پروفایل.
///
/// جایگزین دو ValueNotifier سراسری قدیمی در drawer_menu.dart شده است:
/// - `profileRefreshNotifier` (ValueNotifier<int>)
/// - `profileSyncingNotifier` (ValueNotifier<bool>)
///
/// این بلاک باید در بالاترین سطح (MainScreen) با BlocProvider ارائه شود
/// تا داشبورد، پروفایل و MainScreen همگی به یک منبع حقیقت دسترسی داشته باشند.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(const ProfileState()) {
    on<ProfileRefreshed>(_onProfileRefreshed);
    on<ProfileSyncingChanged>(_onProfileSyncingChanged);
  }

  void _onProfileRefreshed(ProfileRefreshed event, Emitter<ProfileState> emit) {
    emit(state.copyWith(refreshTick: state.refreshTick + 1));
  }

  void _onProfileSyncingChanged(
    ProfileSyncingChanged event,
    Emitter<ProfileState> emit,
  ) {
    emit(state.copyWith(isSyncing: event.isSyncing));
  }
}
