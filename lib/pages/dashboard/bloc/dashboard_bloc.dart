import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

/// بلاک داشبورد.
///
/// همگام‌سازی پروفایل از پنل (با قفل منو) و اسکن QR Code را مدیریت می‌کند.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardState()) {
    on<DashboardSyncRequested>(_onSyncRequested);
    on<DashboardQrScanStarted>(_onQrScanStarted);
    on<DashboardQrScanCompleted>(_onQrScanCompleted);
    on<DashboardQrScanFailed>(_onQrScanFailed);
    on<DashboardQrCleared>(_onQrCleared);
  }

  final _userRepository = getIt<UserRepository>();

  /// آیا همگام‌سازی اولیه در حال اجراست؟
  bool get isSyncing => state.isSyncing;

  Future<void> _onSyncRequested(
    DashboardSyncRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(isSyncing: true));
    final result = await _userRepository.refreshProfileFromPanel();
    result.fold(
      (failure) => emit(
        state.copyWith(isSyncing: false, message: failure.message),
      ),
      (_) => emit(state.copyWith(isSyncing: false, message: null)),
    );
  }

  void _onQrScanStarted(
    DashboardQrScanStarted event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        qrStatus: QrScanStatus.scanning,
        qrData: '',
        qrErrorMessage: null,
        message: null,
      ),
    );
  }

  void _onQrScanCompleted(
    DashboardQrScanCompleted event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        qrStatus: QrScanStatus.success,
        qrData: event.qrData,
        qrErrorMessage: null,
        message: null,
      ),
    );
  }

  void _onQrScanFailed(
    DashboardQrScanFailed event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        qrStatus: QrScanStatus.failure,
        qrData: '',
        qrErrorMessage: event.errorMessage,
        message: event.errorMessage,
      ),
    );
  }

  void _onQrCleared(
    DashboardQrCleared event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        qrStatus: QrScanStatus.initial,
        qrData: '',
        qrErrorMessage: null,
        message: null,
      ),
    );
  }
}
