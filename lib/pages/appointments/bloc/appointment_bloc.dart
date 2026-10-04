import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/appointment_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'appointment_event.dart';
part 'appointment_state.dart';

/// بلاک مدیریت نوبت‌ها.
class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  AppointmentBloc() : super(const AppointmentState()) {
    on<AppointmentsLoadRequested>(_onLoadRequested);
    on<AppointmentsMoreLoaded>(_onMoreLoaded);
    on<AppointmentTimeUpdated>(_onTimeUpdated);
    on<AppointmentDeleted>(_onDeleted);
  }

  final _repository = getIt<AppointmentRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();

  static const int _limit = 20;

  Future<void> _onLoadRequested(
    AppointmentsLoadRequested event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AppointmentStatus.loading,
        appointments: const [],
        currentPage: 0,
        hasMoreData: true,
        isLoadingMore: false,
      ),
    );
    await _fetchPage(emit, reset: true);
  }

  Future<void> _onMoreLoaded(
    AppointmentsMoreLoaded event,
    Emitter<AppointmentState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMoreData) return;
    emit(state.copyWith(isLoadingMore: true));
    await _fetchPage(emit, reset: false);
  }

  Future<void> _fetchPage(
    Emitter<AppointmentState> emit, {
    required bool reset,
  }) async {
    try {
      final page = reset ? 0 : state.currentPage;
      final result = await _repository.getAppointments(
        profileId: _userLocalStorage.userId,
        offset: page * _limit,
        limit: _limit,
      );
      final countResult = await _repository.getAppointmentsCount(
        _userLocalStorage.userId,
      );

      final total = countResult.fold((_) => 0, (t) => t);
      final hasMore = (page * _limit + _limit) < total;

      result.fold(
        (failure) => emit(
          state.copyWith(
            status: AppointmentStatus.failure,
            message: failure.message,
            isLoadingMore: false,
          ),
        ),
        (items) {
          final mapped = items.map((a) => a.toMap()).toList();
          emit(
            state.copyWith(
              status: AppointmentStatus.success,
              appointments:
                  reset ? mapped : [...state.appointments, ...mapped],
              currentPage: page + 1,
              totalDocuments: total,
              hasMoreData: hasMore,
              isLoadingMore: false,
              message: null,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AppointmentStatus.failure,
          message: 'خطا در بارگذاری: $e',
          isLoadingMore: false,
        ),
      );
    }
  }

  Future<void> _onTimeUpdated(
    AppointmentTimeUpdated event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(state.copyWith(status: AppointmentStatus.loading));
    final result = await _repository.updateAppointmentTime(
      documentId: event.documentId,
      startTime: event.startTime,
      endTime: event.endTime,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AppointmentStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final items = List<Map<String, dynamic>>.from(state.appointments);
        final index = items.indexWhere((i) => i['id'] == event.documentId);
        if (index != -1) {
          items[index]['appointment_time_start'] = event.startTime;
          items[index]['appointment_time_end'] = event.endTime;
        }
        emit(
          state.copyWith(
            status: AppointmentStatus.success,
            appointments: items,
            message: 'زمان نوبت با موفقیت ویرایش شد',
          ),
        );
      },
    );
  }

  Future<void> _onDeleted(
    AppointmentDeleted event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(state.copyWith(status: AppointmentStatus.loading));
    final result = await _repository.deleteAppointment(event.documentId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AppointmentStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final items = List<Map<String, dynamic>>.from(state.appointments);
        items.removeWhere((i) => i['id'] == event.documentId);
        emit(
          state.copyWith(
            status: AppointmentStatus.success,
            appointments: items,
            totalDocuments: state.totalDocuments > 0
                ? state.totalDocuments - 1
                : 0,
            message: 'نوبت با موفقیت حذف شد',
          ),
        );
      },
    );
  }
}
