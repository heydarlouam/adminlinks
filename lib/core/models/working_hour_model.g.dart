// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'working_hour_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkingHourModel _$WorkingHourModelFromJson(Map<String, dynamic> json) =>
    WorkingHourModel(
      id: json['id'] as String? ?? '',
      profilesId: json['profiles_id'] as String? ?? '',
      dayOfWeek: (json['day_of_week'] as num?)?.toInt() ?? 1,
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      isActive: (json['is_active'] as num?)?.toInt() ?? 1,
      lunchBreak: json['lunch_break'] as String? ?? '',
      breakDuration: (json['break_duration'] as num?)?.toInt() ?? 0,
      slotDuration: (json['slot_duration'] as num?)?.toInt() ?? 0,
      slotGap: (json['slot_gap'] as num?)?.toInt() ?? 0,
      breakAfterSlots: (json['break_after_slots'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$WorkingHourModelToJson(WorkingHourModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profilesId,
      'day_of_week': instance.dayOfWeek,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'is_active': instance.isActive,
      'lunch_break': instance.lunchBreak,
      'break_duration': instance.breakDuration,
      'slot_duration': instance.slotDuration,
      'slot_gap': instance.slotGap,
      'break_after_slots': instance.breakAfterSlots,
    };
