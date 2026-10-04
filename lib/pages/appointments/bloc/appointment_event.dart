part of 'appointment_bloc.dart';

/// رویدادهای بلاک نوبت‌ها.
sealed class AppointmentEvent extends Equatable {
  const AppointmentEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری مجدد نوبت‌ها (صفحهٔ اول).
final class AppointmentsLoadRequested extends AppointmentEvent {
  const AppointmentsLoadRequested();
}

/// درخواست بارگذاری صفحهٔ بعدی (pagination).
final class AppointmentsMoreLoaded extends AppointmentEvent {
  const AppointmentsMoreLoaded();
}

/// به‌روزرسانی زمان یک نوبت.
final class AppointmentTimeUpdated extends AppointmentEvent {
  const AppointmentTimeUpdated({
    required this.documentId,
    required this.startTime,
    required this.endTime,
  });

  final String documentId;
  final String startTime;
  final String endTime;

  @override
  List<Object?> get props => [documentId, startTime, endTime];
}

/// حذف یک نوبت.
final class AppointmentDeleted extends AppointmentEvent {
  const AppointmentDeleted(this.documentId);

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
