// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'arvan_config_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ArvanConfigModel _$ArvanConfigModelFromJson(Map<String, dynamic> json) =>
    ArvanConfigModel(
      accessKey: json['accessKey'] as String? ?? '',
      secretKey: json['secretKey'] as String? ?? '',
      bucket: json['bucket'] as String? ?? '',
      region: json['region'] as String? ?? '',
      endpoint: json['endpoint'] as String? ?? '',
      publicBaseUrl: json['publicBaseUrl'] as String? ?? '',
      profileId: json['profileId'] as String? ?? '',
      apiKeyPanel: json['apiKeyPanel'] as String? ?? '',
    );

Map<String, dynamic> _$ArvanConfigModelToJson(ArvanConfigModel instance) =>
    <String, dynamic>{
      'accessKey': instance.accessKey,
      'secretKey': instance.secretKey,
      'bucket': instance.bucket,
      'region': instance.region,
      'endpoint': instance.endpoint,
      'publicBaseUrl': instance.publicBaseUrl,
      'profileId': instance.profileId,
      'apiKeyPanel': instance.apiKeyPanel,
    };
