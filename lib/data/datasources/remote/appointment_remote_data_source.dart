import 'package:adminlinks/core/models/appointment_model.dart';

import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 📅 دیتاسورسِ آنلاینِ نوبت‌ها (جدول `appointments`).
abstract class AppointmentRemoteDataSource {
  Future<List<AppointmentModel>> getAppointments({
    required String profileId,
    int offset = 0,
    int limit = 20,
  });

  Future<int> getAppointmentsCount(String profileId);

  Future<void> deleteAppointment(String documentId);

  Future<void> updateAppointmentTime({
    required String documentId,
    required String startTime,
    required String endTime,
  });

  Future<void> updateAppointment({
    required String documentId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
  });
}

/// 📅 پیاده‌سازیِ دیتاسورسِ آنلاینِ نوبت‌ها.
@LazySingleton(as: AppointmentRemoteDataSource)
class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  AppointmentRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<AppointmentModel>> getAppointments({
    required String profileId,
    int offset = 0,
    int limit = 20,
  }) async {
    final rows = await _client.query(
      table: 'appointments',
      filter: {'profiles_id': profileId},
      orderColumn: 'created_at',
      ascending: false,
      range: (offset, offset + limit - 1),
    );
    return rows.map(AppointmentModel.fromMap).toList();
  }

  @override
  Future<int> getAppointmentsCount(String profileId) {
    return _client.count(
      table: 'appointments',
      columns: 'id',
      filter: {'profiles_id': profileId},
    );
  }

  @override
  Future<void> deleteAppointment(String documentId) {
    return _client.delete(table: 'appointments', filter: {'id': documentId});
  }

  @override
  Future<void> updateAppointmentTime({
    required String documentId,
    required String startTime,
    required String endTime,
  }) {
    return _client.update(
      table: 'appointments',
      values: {
        'appointment_time_start': startTime,
        'appointment_time_end': endTime,
      },
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> updateAppointment({
    required String documentId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
  }) async {
    final data = <String, dynamic>{};

    if (userFullname != null) data['user_fullname'] = userFullname;
    if (userPhone != null) data['user_phone'] = userPhone;
    if (appointmentDateOnly != null) {
      data['appointment_date_only'] = appointmentDateOnly;
    }
    if (appointmentTimeStart != null) {
      data['appointment_time_start'] = appointmentTimeStart;
    }
    if (appointmentTimeEnd != null) {
      data['appointment_time_end'] = appointmentTimeEnd;
    }
    if (serviceDuration != null) data['service_duration'] = serviceDuration;
    if (status != null) data['status'] = status;

    if (data.isEmpty) return;

    await _client.update(
      table: 'appointments',
      values: data,
      filter: {'id': documentId},
    );
  }
}
