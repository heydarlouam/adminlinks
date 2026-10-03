import 'package:json_annotation/json_annotation.dart';

part 'working_hour_model.g.dart';

/// Working hours model (table `working_hours`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class WorkingHourModel {
  const WorkingHourModel({
    this.id = '',
    this.profilesId = '',
    this.dayOfWeek = 1,
    this.startTime = '',
    this.endTime = '',
    this.isActive = 1,
    this.lunchBreak = '',
    this.breakDuration = 0,
    this.slotDuration = 0,
    this.slotGap = 0,
    this.breakAfterSlots = 0,
  });

  final String id;
  final String profilesId;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final int isActive;
  final String lunchBreak;
  final int breakDuration;
  final int slotDuration;
  final int slotGap;
  final int breakAfterSlots;

  bool get isActiveBool => isActive == 1;

  WorkingHourModel copyWith({
    String? id,
    String? profilesId,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    int? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  }) {
    return WorkingHourModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isActive: isActive ?? this.isActive,
      lunchBreak: lunchBreak ?? this.lunchBreak,
      breakDuration: breakDuration ?? this.breakDuration,
      slotDuration: slotDuration ?? this.slotDuration,
      slotGap: slotGap ?? this.slotGap,
      breakAfterSlots: breakAfterSlots ?? this.breakAfterSlots,
    );
  }

  factory WorkingHourModel.fromMap(Map<String, dynamic> map) {
    return WorkingHourModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      dayOfWeek: map['day_of_week'] is int
          ? map['day_of_week']
          : int.tryParse(map['day_of_week']?.toString() ?? '1') ?? 1,
      startTime: map['start_time']?.toString() ?? '',
      endTime: map['end_time']?.toString() ?? '',
      isActive: map['is_active'] is int
          ? map['is_active']
          : int.tryParse(map['is_active']?.toString() ?? '1') ?? 1,
      lunchBreak: map['lunch_break']?.toString() ?? '',
      breakDuration: map['break_duration'] is int
          ? map['break_duration']
          : int.tryParse(map['break_duration']?.toString() ?? '0') ?? 0,
      slotDuration: map['slot_duration'] is int
          ? map['slot_duration']
          : int.tryParse(map['slot_duration']?.toString() ?? '0') ?? 0,
      slotGap: map['slot_gap'] is int
          ? map['slot_gap']
          : int.tryParse(map['slot_gap']?.toString() ?? '0') ?? 0,
      breakAfterSlots: map['break_after_slots'] is int
          ? map['break_after_slots']
          : int.tryParse(map['break_after_slots']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => _$WorkingHourModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory WorkingHourModel.fromJson(Map<String, dynamic> json) =>
      _$WorkingHourModelFromJson(json);

  @override
  String toString() =>
      'WorkingHourModel(id: $id, dayOfWeek: $dayOfWeek, $startTime-$endTime)';
}
