import 'package:json_annotation/json_annotation.dart';

import 'arvan_config_model.dart';

part 'profile_bucket_response.g.dart';

/// Response of the external Edge Function `get-profile-bucket`.
///
/// ```json
/// {
///   "api_bucket": { "accessKey": "...", ... },
///   "profile": { "expire_date": "1405-12-28", "page_type": "profile,menu,..." }
/// }
/// ```
@JsonSerializable(explicitToJson: true)
class ProfileBucketResponse {
  const ProfileBucketResponse({this.apiBucket, this.profile});

  final ArvanConfigModel? apiBucket;
  final ProfileBucketProfile? profile;

  factory ProfileBucketResponse.fromJson(Map<String, dynamic> json) =>
      _$ProfileBucketResponseFromJson(json);

  factory ProfileBucketResponse.fromMap(Map<String, dynamic> map) {
    final apiBucket = map['api_bucket'];
    final profile = map['profile'];

    return ProfileBucketResponse(
      apiBucket: apiBucket is Map
          ? ArvanConfigModel.fromBucketJson(
              Map<String, dynamic>.from(apiBucket),
            )
          : null,
      profile: profile is Map
          ? ProfileBucketProfile.fromMap(Map<String, dynamic>.from(profile))
          : null,
    );
  }

  @override
  String toString() =>
      'ProfileBucketResponse(apiBucket: ${apiBucket != null}, profile: ${profile != null})';
}

/// Section `profile` of the `get-profile-bucket` response.
@JsonSerializable(explicitToJson: true)
class ProfileBucketProfile {
  const ProfileBucketProfile({this.expireDate = '', this.pageType = const []});

  final String expireDate;
  final List<String> pageType;

  String get pageTypeString => pageType.join(',');

  Map<String, dynamic> toJson() => _$ProfileBucketProfileToJson(this);

  factory ProfileBucketProfile.fromJson(Map<String, dynamic> json) =>
      _$ProfileBucketProfileFromJson(json);

  factory ProfileBucketProfile.fromMap(Map<String, dynamic> map) {
    final raw = map['page_type'] ?? map['pageType'];
    final List<String> types;
    if (raw is List) {
      types = raw.map((e) => e.toString()).toList();
    } else if (raw == null) {
      types = const [];
    } else {
      types = raw
          .toString()
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return ProfileBucketProfile(
      expireDate:
          map['expire_date']?.toString() ?? map['expireDate']?.toString() ?? '',
      pageType: types,
    );
  }

  @override
  String toString() =>
      'ProfileBucketProfile(expireDate: $expireDate, pageType: $pageType)';
}
