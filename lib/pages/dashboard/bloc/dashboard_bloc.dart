import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:adminlinks/utils/image_compressor_bridge.dart';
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
    on<DashboardCompressStarted>(_onCompressStarted);
    on<DashboardCompressProgressed>(_onCompressProgressed);
    on<DashboardCompressCompleted>(_onCompressCompleted);
    on<DashboardCompressFailed>(_onCompressFailed);
    on<DashboardCompressCleared>(_onCompressCleared);
    on<DashboardCompressBatchStarted>(_onCompressBatchStarted);
    on<DashboardCompressBatchProgressed>(_onCompressBatchProgressed);
    on<DashboardCompressBatchFileProgressed>(_onCompressBatchFileProgressed);
    on<DashboardCompressBatchCompleted>(_onCompressBatchCompleted);
    on<DashboardCompressBatchFailed>(_onCompressBatchFailed);
    on<DashboardCompressBatchCleared>(_onCompressBatchCleared);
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
      (failure) =>
          emit(state.copyWith(isSyncing: false, message: failure.message)),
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

  void _onQrCleared(DashboardQrCleared event, Emitter<DashboardState> emit) {
    emit(
      state.copyWith(
        qrStatus: QrScanStatus.initial,
        qrData: '',
        qrErrorMessage: null,
        message: null,
      ),
    );
  }

  // ============================================================
  // 🗜️ Image Compressor
  // ============================================================

  void _onCompressStarted(
    DashboardCompressStarted event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        compressStatus: CompressStatus.processing,
        compressPercent: 0,
        compressStage: 'در حال آماده‌سازی...',
        compressErrorMessage: null,
        message: null,
      ),
    );
  }

  void _onCompressProgressed(
    DashboardCompressProgressed event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        compressPercent: event.percent,
        compressStage: event.stage,
      ),
    );
  }

  void _onCompressCompleted(
    DashboardCompressCompleted event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        compressStatus: CompressStatus.success,
        compressPercent: 100,
        compressStage: 'تکمیل شد',
        compressErrorMessage: null,
        message: null,
      ),
    );
  }

  void _onCompressFailed(
    DashboardCompressFailed event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        compressStatus: CompressStatus.failure,
        compressStage: '',
        compressErrorMessage: event.errorMessage,
        message: event.errorMessage,
      ),
    );
  }

  void _onCompressCleared(
    DashboardCompressCleared event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        compressStatus: CompressStatus.initial,
        compressPercent: 0,
        compressStage: '',
        compressErrorMessage: null,
        message: null,
      ),
    );
  }

  // ============================================================
  // 📦 حالت دسته‌ای (Batch) — خروجی ZIP
  // ============================================================

  void _onCompressBatchStarted(
    DashboardCompressBatchStarted event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        batchStatus: CompressStatus.processing,
        batchPercent: 0,
        batchStage: 'در حال آماده‌سازی...',
        batchCurrentIndex: 0,
        batchTotal: 0,
        batchCurrentFileName: '',
        batchFilePercent: 0,
        batchErrorMessage: null,
        batchResult: null,
        message: null,
      ),
    );
  }

  void _onCompressBatchProgressed(
    DashboardCompressBatchProgressed event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(batchPercent: event.percent, batchStage: event.stage));
  }

  void _onCompressBatchFileProgressed(
    DashboardCompressBatchFileProgressed event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        batchCurrentIndex: event.index,
        batchTotal: event.total,
        batchCurrentFileName: event.fileName,
        batchFilePercent: event.percent,
      ),
    );
  }

  void _onCompressBatchCompleted(
    DashboardCompressBatchCompleted event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        batchStatus: CompressStatus.success,
        batchPercent: 100,
        batchStage: 'تکمیل شد',
        batchFilePercent: 100,
        batchErrorMessage: null,
        batchResult: event.result,
        message: null,
      ),
    );
  }

  void _onCompressBatchFailed(
    DashboardCompressBatchFailed event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        batchStatus: CompressStatus.failure,
        batchStage: '',
        batchErrorMessage: event.errorMessage,
        message: event.errorMessage,
      ),
    );
  }

  void _onCompressBatchCleared(
    DashboardCompressBatchCleared event,
    Emitter<DashboardState> emit,
  ) {
    emit(
      state.copyWith(
        batchStatus: CompressStatus.initial,
        batchPercent: 0,
        batchStage: '',
        batchCurrentIndex: 0,
        batchTotal: 0,
        batchCurrentFileName: '',
        batchFilePercent: 0,
        batchErrorMessage: null,
        batchResult: null,
        message: null,
      ),
    );
  }
}
