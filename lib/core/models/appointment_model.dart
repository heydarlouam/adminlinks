import 'package:json_annotation/json_annotation.dart';

part 'appointment_model.g.dart';

/// Appointment model (table `appointments`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class AppointmentModel {
  const AppointmentModel({
    this.id = '',
    this.profilesId = '',
    this.userFullname = '',
    this.userPhone = '',
    this.appointmentDateOnly = '',
    this.appointmentTimeStart = '',
    this.appointmentTimeEnd = '',
    this.serviceDuration = 0,
    this.status = '',
    this.createdAt = '',
  });

  final String id;
  final String profilesId;
  final String userFullname;
  final String userPhone;
  final String appointmentDateOnly;
  final String appointmentTimeStart;
  final String appointmentTimeEnd;
  final int serviceDuration;
  final String status;
  final String createdAt;

  AppointmentModel copyWith({
    String? id,
    String? profilesId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
    String? createdAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      userFullname: userFullname ?? this.userFullname,
      userPhone: userPhone ?? this.userPhone,
      appointmentDateOnly: appointmentDateOnly ?? this.appointmentDateOnly,
      appointmentTimeStart: appointmentTimeStart ?? this.appointmentTimeStart,
      appointmentTimeEnd: appointmentTimeEnd ?? this.appointmentTimeEnd,
      serviceDuration: serviceDuration ?? this.serviceDuration,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      userFullname: map['user_fullname']?.toString() ?? '',
      userPhone: map['user_phone']?.toString() ?? '',
      appointmentDateOnly: map['appointment_date_only']?.toString() ?? '',
      appointmentTimeStart: map['appointment_time_start']?.toString() ?? '',
      appointmentTimeEnd: map['appointment_time_end']?.toString() ?? '',
      serviceDuration: map['service_duration'] is int
          ? map['service_duration']
          : int.tryParse(map['service_duration']?.toString() ?? '0') ?? 0,
      status: map['status']?.toString() ?? '',
      createdAt: map['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => _$AppointmentModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      _$AppointmentModelFromJson(json);

  @override
  String toString() =>
      'AppointmentModel(id: $id, userFullname: $userFullname, date: $appointmentDateOnly)';
}
