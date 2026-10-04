import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/working_hours_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'working_hours_event.dart';
part 'working_hours_state.dart';

/// بلاک مدیریت ساعات کاری.
class WorkingHoursBloc extends Bloc<WorkingHoursEvent, WorkingHoursState> {
  WorkingHoursBloc() : super(const WorkingHoursState()) {
    on<WorkingHoursLoadRequested>(_onLoadRequested);
    on<WorkingHoursInitialized>(_onInitialized);
    on<WorkingHourUpdated>(_onUpdated);
    on<DuplicateDaysDeleted>(_onDuplicateDaysDeleted);
  }

  final _repository = getIt<WorkingHourRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();

  Future<void> _onLoadRequested(
    WorkingHoursLoadRequested event,
    Emitter<WorkingHoursState> emit,
  ) async {
    emit(state.copyWith(status: WorkingHoursStatus.loading));
    try {
      final result = await _repository.getWorkingHours(
        _userLocalStorage.userId,
      );
      result.fold(
        (failure) => emit(
          state.copyWith(
            status: WorkingHoursStatus.failure,
            message: failure.message,
          ),
        ),
        (hours) {
          final mapped = hours.map((h) => h.toMap()).toList();
          mapped.sort(
            (a, b) => (a['day_of_week'] ?? '0').compareTo(
              b['day_of_week'] ?? '0',
            ),
          );
          emit(
            state.copyWith(
              status: WorkingHoursStatus.success,
              workingHours: mapped,
              message: null,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WorkingHoursStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  Future<void> _onInitialized(
    WorkingHoursInitialized event,
    Emitter<WorkingHoursState> emit,
  ) async {
    emit(state.copyWith(status: WorkingHoursStatus.loading));
    try {
      for (int i = 1; i <= 7; i++) {
        await _repository.createWorkingHour(
          profileId: _userLocalStorage.userId,
          dayOfWeek: i,
          startTime: '09:00',
          endTime: '17:00',
          isActive: 1,
          lunchBreak: '13:00-14:00',
          breakDuration: 30,
          slotDuration: 30,
          slotGap: 10,
          breakAfterSlots: 4,
        );
      }
      emit(
        state.copyWith(
          status: WorkingHoursStatus.success,
          message: 'ساعات کاری با موفقیت فعال شد',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WorkingHoursStatus.failure,
          message: 'خطا در فعال‌سازی: $e',
        ),
      );
    }
  }

  Future<void> _onUpdated(
    WorkingHourUpdated event,
    Emitter<WorkingHoursState> emit,
  ) async {
    emit(state.copyWith(status: WorkingHoursStatus.loading));
    final result = await _repository.updateWorkingHour(
      documentId: event.documentId,
      startTime: event.startTime,
      endTime: event.endTime,
      isActive: event.isActive ? 1 : 0,
      lunchBreak: event.lunchBreak,
      breakDuration: event.breakDuration,
      slotDuration: event.slotDuration,
      slotGap: event.slotGap,
      breakAfterSlots: event.breakAfterSlots,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: WorkingHoursStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final hours = List<Map<String, dynamic>>.from(state.workingHours);
        final index = hours.indexWhere((h) => h['id'] == event.documentId);
        if (index != -1) {
          hours[index]['start_time'] = event.startTime;
          hours[index]['end_time'] = event.endTime;
          hours[index]['is_active'] = event.isActive ? 1 : 0;
          hours[index]['lunch_break'] = event.lunchBreak;
          hours[index]['break_duration'] = event.breakDuration;
          hours[index]['slot_duration'] = event.slotDuration;
          hours[index]['slot_gap'] = event.slotGap;
          hours[index]['break_after_slots'] = event.breakAfterSlots;
        }
        emit(
          state.copyWith(
            status: WorkingHoursStatus.success,
            workingHours: hours,
            message: 'ساعات کاری با موفقیت به‌روزرسانی شد',
          ),
        );
      },
    );
  }

  Future<void> _onDuplicateDaysDeleted(
    DuplicateDaysDeleted event,
    Emitter<WorkingHoursState> emit,
  ) async {
    emit(state.copyWith(status: WorkingHoursStatus.loading));
    try {
      final keptDays = <String>{};
      final idsToDelete = <String>[];
      final sortedHours = List<Map<String, dynamic>>.from(state.workingHours)
        ..sort(
          (a, b) =>
              (a['day_of_week'] ?? '0').compareTo(b['day_of_week'] ?? '0'),
        );
      for (final hour in sortedHours) {
        final dayKey = hour['day_of_week']?.toString() ?? '';
        if (keptDays.contains(dayKey)) {
          idsToDelete.add(hour['id']);
        } else {
          keptDays.add(dayKey);
        }
      }

      int deletedCount = 0;
      for (final id in idsToDelete) {
        final success = (await _repository.deleteWorkingHour(id)).isRight();
        if (success) deletedCount++;
      }

      final keptDaySet = <String>{};
      final newHours = <Map<String, dynamic>>[];
      for (final hour in state.workingHours) {
        final dayKey = hour['day_of_week']?.toString() ?? '';
        if (!keptDaySet.contains(dayKey)) {
          keptDaySet.add(dayKey);
          newHours.add(hour);
        }
      }

      emit(
        state.copyWith(
          status: WorkingHoursStatus.success,
          workingHours: newHours,
          message: '$deletedCount روز تکراری حذف شد',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WorkingHoursStatus.failure,
          message: 'خطا در حذف: $e',
        ),
      );
    }
  }
}
