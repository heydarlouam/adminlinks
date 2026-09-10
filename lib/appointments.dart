// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// appointments
class Appointments {
  Appointments({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.userFullname,
    this.userPhone,
    this.appointmentDateOnly,
    this.status,
    this.appointmentTimeStart,
    this.appointmentTimeEnd,
    this.serviceDuration,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// user_fullname
  final String? userFullname;
  /// user_phone
  final String? userPhone;
  /// appointment_date_only
  final String? appointmentDateOnly;
  /// status
  final String? status;
  /// appointment_time_start
  final String? appointmentTimeStart;
  /// appointment_time_end
  final String? appointmentTimeEnd;
  /// service_duration
  final double? serviceDuration;
  /// شناسهٔ profiles
  final String? profilesId;

  factory Appointments.fromJson(Map<String, dynamic> j) => Appointments(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        userFullname: j['user_fullname'] as String?,
        userPhone: j['user_phone'] as String?,
        appointmentDateOnly: j['appointment_date_only'] as String?,
        status: j['status'] as String?,
        appointmentTimeStart: j['appointment_time_start'] as String?,
        appointmentTimeEnd: j['appointment_time_end'] as String?,
        serviceDuration: (j['service_duration'] as num?)?.toDouble(),
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'user_fullname': userFullname,
        'user_phone': userPhone,
        'appointment_date_only': appointmentDateOnly,
        'status': status,
        'appointment_time_start': appointmentTimeStart,
        'appointment_time_end': appointmentTimeEnd,
        'service_duration': serviceDuration,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `appointments`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class AppointmentsInput {
  AppointmentsInput({
    this.userFullname,
    this.userPhone,
    this.appointmentDateOnly,
    this.status,
    this.appointmentTimeStart,
    this.appointmentTimeEnd,
    this.serviceDuration,
    this.profilesId,
  });

  /// user_fullname
  final String? userFullname;
  /// user_phone
  final String? userPhone;
  /// appointment_date_only
  final String? appointmentDateOnly;
  /// status
  final String? status;
  /// appointment_time_start
  final String? appointmentTimeStart;
  /// appointment_time_end
  final String? appointmentTimeEnd;
  /// service_duration
  final double? serviceDuration;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (userFullname != null) 'user_fullname': userFullname,
        if (userPhone != null) 'user_phone': userPhone,
        if (appointmentDateOnly != null) 'appointment_date_only': appointmentDateOnly,
        if (status != null) 'status': status,
        if (appointmentTimeStart != null) 'appointment_time_start': appointmentTimeStart,
        if (appointmentTimeEnd != null) 'appointment_time_end': appointmentTimeEnd,
        if (serviceDuration != null) 'service_duration': serviceDuration,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
