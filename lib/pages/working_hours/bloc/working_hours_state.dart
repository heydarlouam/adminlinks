part of 'working_hours_bloc.dart';

/// وضعیت بلاک ساعات کاری.
final class WorkingHoursState extends Equatable {
  const WorkingHoursState({
    this.status = WorkingHoursStatus.initial,
    this.workingHours = const [],
    this.message,
  });

  final WorkingHoursStatus status;
  final List<Map<String, dynamic>> workingHours;
  final String? message;

  WorkingHoursState copyWith({
    WorkingHoursStatus? status,
    List<Map<String, dynamic>>? workingHours,
    String? message,
  }) {
    return WorkingHoursState(
      status: status ?? this.status,
      workingHours: workingHours ?? this.workingHours,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, workingHours, message];
}

enum WorkingHoursStatus { initial, loading, success, failure }
