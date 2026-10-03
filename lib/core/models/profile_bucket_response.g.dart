// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_bucket_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileBucketResponse _$ProfileBucketResponseFromJson(
  Map<String, dynamic> json,
) => ProfileBucketResponse(
  apiBucket: json['apiBucket'] == null
      ? null
      : ArvanConfigModel.fromJson(json['apiBucket'] as Map<String, dynamic>),
  profile: json['profile'] == null
      ? null
      : ProfileBucketProfile.fromJson(json['profile'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProfileBucketResponseToJson(
  ProfileBucketResponse instance,
) => <String, dynamic>{
  'apiBucket': instance.apiBucket?.toJson(),
  'profile': instance.profile?.toJson(),
};

ProfileBucketProfile _$ProfileBucketProfileFromJson(
  Map<String, dynamic> json,
) => ProfileBucketProfile(
  expireDate: json['expireDate'] as String? ?? '',
  pageType:
      (json['pageType'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$ProfileBucketProfileToJson(
  ProfileBucketProfile instance,
) => <String, dynamic>{
  'expireDate': instance.expireDate,
  'pageType': instance.pageType,
};
