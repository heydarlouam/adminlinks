import 'package:adminlinks/core/models/working_hour_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 🕐 دیتاسورسِ آنلاینِ ساعات کاری (جدول `working_hours`).
abstract class WorkingHourRemoteDataSource {
  Future<List<WorkingHourModel>> getWorkingHours(String profileId);

  Future<WorkingHourModel> createWorkingHour({
    required String profileId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    int isActive = 1,
    String lunchBreak = '',
    int breakDuration = 0,
    int slotDuration = 0,
    int slotGap = 0,
    int breakAfterSlots = 0,
  });

  Future<void> updateWorkingHour({
    required String documentId,
    String? startTime,
    String? endTime,
    int? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  });

  Future<void> deleteWorkingHour(String documentId);
}

/// 🕐 پیاده‌سازیِ دیتاسورسِ آنلاینِ ساعات کاری.
@LazySingleton(as: WorkingHourRemoteDataSource)
class WorkingHourRemoteDataSourceImpl implements WorkingHourRemoteDataSource {
  WorkingHourRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<WorkingHourModel>> getWorkingHours(String profileId) async {
    final rows = await _client.query(
      table: 'working_hours',
      filter: {'profiles_id': profileId},
      orderColumn: 'day_of_week',
      ascending: true,
    );
    return rows.map(WorkingHourModel.fromMap).toList();
  }

  @override
  Future<WorkingHourModel> createWorkingHour({
    required String profileId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    int isActive = 1,
    String lunchBreak = '',
    int breakDuration = 0,
    int slotDuration = 0,
    int slotGap = 0,
    int breakAfterSlots = 0,
  }) async {
    final row = await _client.insert(
      table: 'working_hours',
      values: {
        'profiles_id': profileId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'is_active': isActive,
        'lunch_break': lunchBreak,
        'break_duration': breakDuration,
        'slot_duration': slotDuration,
        'slot_gap': slotGap,
        'break_after_slots': breakAfterSlots,
      },
    );
    return WorkingHourModel.fromMap(row);
  }

  @override
  Future<void> updateWorkingHour({
    required String documentId,
    String? startTime,
    String? endTime,
    int? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  }) async {
    final data = <String, dynamic>{};

    if (startTime != null) data['start_time'] = startTime;
    if (endTime != null) data['end_time'] = endTime;
    if (isActive != null) data['is_active'] = isActive;
    if (lunchBreak != null) data['lunch_break'] = lunchBreak;
    if (breakDuration != null) data['break_duration'] = breakDuration;
    if (slotDuration != null) data['slot_duration'] = slotDuration;
    if (slotGap != null) data['slot_gap'] = slotGap;
    if (breakAfterSlots != null) data['break_after_slots'] = breakAfterSlots;

    if (data.isEmpty) return;

    await _client.update(
      table: 'working_hours',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteWorkingHour(String documentId) {
    return _client.delete(table: 'working_hours', filter: {'id': documentId});
  }
}
