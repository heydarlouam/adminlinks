// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSession _$UserSessionFromJson(Map<String, dynamic> json) => UserSession(
  userId: json['userId'] as String? ?? '',
  email: json['email'] as String? ?? '',
  role: json['role'] as String? ?? 'user',
  documentId: json['documentId'] as String? ?? '',
  isLoggedIn: json['isLoggedIn'] as bool? ?? false,
  user: json['user'] == null
      ? null
      : UserModel.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserSessionToJson(UserSession instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'email': instance.email,
      'role': instance.role,
      'documentId': instance.documentId,
      'isLoggedIn': instance.isLoggedIn,
      'user': instance.user?.toJson(),
    };
