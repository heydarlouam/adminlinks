part of 'working_hours_bloc.dart';

/// رویدادهای بلاک ساعات کاری.
sealed class WorkingHoursEvent extends Equatable {
  const WorkingHoursEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری ساعات کاری.
final class WorkingHoursLoadRequested extends WorkingHoursEvent {
  const WorkingHoursLoadRequested();
}

/// فعال‌سازی ساعات کاری با تنظیمات پیش‌فرض برای ۷ روز هفته.
final class WorkingHoursInitialized extends WorkingHoursEvent {
  const WorkingHoursInitialized();
}

/// ویرایش یک ساعت کاری.
final class WorkingHourUpdated extends WorkingHoursEvent {
  const WorkingHourUpdated({
    required this.documentId,
    required this.startTime,
    required this.endTime,
    required this.isActive,
    required this.lunchBreak,
    required this.breakDuration,
    required this.slotDuration,
    required this.slotGap,
    required this.breakAfterSlots,
  });

  final String documentId;
  final String startTime;
  final String endTime;
  final bool isActive;
  final String lunchBreak;
  final int breakDuration;
  final int slotDuration;
  final int slotGap;
  final int breakAfterSlots;

  @override
  List<Object?> get props => [
    documentId,
    startTime,
    endTime,
    isActive,
    lunchBreak,
    breakDuration,
    slotDuration,
    slotGap,
    breakAfterSlots,
  ];
}

/// حذف روزهای تکراری.
final class DuplicateDaysDeleted extends WorkingHoursEvent {
  const DuplicateDaysDeleted();
}
