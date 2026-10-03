// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentModel _$AppointmentModelFromJson(Map<String, dynamic> json) =>
    AppointmentModel(
      id: json['id'] as String? ?? '',
      profilesId: json['profiles_id'] as String? ?? '',
      userFullname: json['user_fullname'] as String? ?? '',
      userPhone: json['user_phone'] as String? ?? '',
      appointmentDateOnly: json['appointment_date_only'] as String? ?? '',
      appointmentTimeStart: json['appointment_time_start'] as String? ?? '',
      appointmentTimeEnd: json['appointment_time_end'] as String? ?? '',
      serviceDuration: (json['service_duration'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );

Map<String, dynamic> _$AppointmentModelToJson(AppointmentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profilesId,
      'user_fullname': instance.userFullname,
      'user_phone': instance.userPhone,
      'appointment_date_only': instance.appointmentDateOnly,
      'appointment_time_start': instance.appointmentTimeStart,
      'appointment_time_end': instance.appointmentTimeEnd,
      'service_duration': instance.serviceDuration,
      'status': instance.status,
      'created_at': instance.createdAt,
    };
