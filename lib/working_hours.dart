// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// working_hours
class WorkingHours {
  WorkingHours({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.dayOfWeek,
    this.startTime,
    this.endTime,
    this.isActive,
    this.lunchBreak,
    this.breakDuration,
    this.slotDuration,
    this.slotGap,
    this.breakAfterSlots,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// day_of_week
  final String? dayOfWeek;
  /// start_time
  final String? startTime;
  /// end_time
  final String? endTime;
  /// is_active
  final double? isActive;
  /// lunch_break
  final String? lunchBreak;
  /// break_duration
  final double? breakDuration;
  /// slot_duration slot_duration
  final double? slotDuration;
  /// slot_gap
  final double? slotGap;
  /// break_after_slots
  final double? breakAfterSlots;
  /// شناسهٔ profiles
  final String? profilesId;

  factory WorkingHours.fromJson(Map<String, dynamic> j) => WorkingHours(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        dayOfWeek: j['day_of_week'] as String?,
        startTime: j['start_time'] as String?,
        endTime: j['end_time'] as String?,
        isActive: (j['is_active'] as num?)?.toDouble(),
        lunchBreak: j['lunch_break'] as String?,
        breakDuration: (j['break_duration'] as num?)?.toDouble(),
        slotDuration: (j['slot_duration'] as num?)?.toDouble(),
        slotGap: (j['slot_gap'] as num?)?.toDouble(),
        breakAfterSlots: (j['break_after_slots'] as num?)?.toDouble(),
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'is_active': isActive,
        'lunch_break': lunchBreak,
        'break_duration': breakDuration,
        'slot_duration': slotDuration,
        'slot_gap': slotGap,
        'break_after_slots': breakAfterSlots,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `working_hours`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class WorkingHoursInput {
  WorkingHoursInput({
    this.dayOfWeek,
    this.startTime,
    this.endTime,
    this.isActive,
    this.lunchBreak,
    this.breakDuration,
    this.slotDuration,
    this.slotGap,
    this.breakAfterSlots,
    this.profilesId,
  });

  /// day_of_week
  final String? dayOfWeek;
  /// start_time
  final String? startTime;
  /// end_time
  final String? endTime;
  /// is_active
  final double? isActive;
  /// lunch_break
  final String? lunchBreak;
  /// break_duration
  final double? breakDuration;
  /// slot_duration slot_duration
  final double? slotDuration;
  /// slot_gap
  final double? slotGap;
  /// break_after_slots
  final double? breakAfterSlots;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (dayOfWeek != null) 'day_of_week': dayOfWeek,
        if (startTime != null) 'start_time': startTime,
        if (endTime != null) 'end_time': endTime,
        if (isActive != null) 'is_active': isActive,
        if (lunchBreak != null) 'lunch_break': lunchBreak,
        if (breakDuration != null) 'break_duration': breakDuration,
        if (slotDuration != null) 'slot_duration': slotDuration,
        if (slotGap != null) 'slot_gap': slotGap,
        if (breakAfterSlots != null) 'break_after_slots': breakAfterSlots,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
