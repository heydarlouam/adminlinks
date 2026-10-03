// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterResponse _$RegisterResponseFromJson(Map<String, dynamic> json) =>
    RegisterResponse(
      success: json['success'] as bool? ?? false,
      userId: json['userId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      pathUrl: json['pathUrl'] as String? ?? '',
      message: json['message'] as String? ?? '',
      error: json['error'] as String? ?? '',
      emailConfirmed: json['emailConfirmed'] as bool? ?? false,
    );

Map<String, dynamic> _$RegisterResponseToJson(RegisterResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'userId': instance.userId,
      'email': instance.email,
      'pathUrl': instance.pathUrl,
      'message': instance.message,
      'error': instance.error,
      'emailConfirmed': instance.emailConfirmed,
    };
