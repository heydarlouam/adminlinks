import 'package:json_annotation/json_annotation.dart';

part 'arvan_config_model.g.dart';

/// Arvan cloud storage configuration.
///
/// این مقادیر از پاسخ Edge Function `get-profile-bucket` گرفته شده و
/// در SharedPreferences ذخیره می‌شوند. تمام بخش‌هایی که نیاز به آپلود
/// عکس دارند (منو / نمونه‌کار / بنر / گواهی / پروفایل) از همین مدل
/// استفاده می‌کنند.
@JsonSerializable(explicitToJson: true)
class ArvanConfigModel {
  const ArvanConfigModel({
    this.accessKey = '',
    this.secretKey = '',
    this.bucket = '',
    this.region = '',
    this.endpoint = '',
    this.publicBaseUrl = '',
    this.profileId = '',
    this.apiKeyPanel = '',
  });

  final String accessKey;
  final String secretKey;
  final String bucket;
  final String region;
  final String endpoint;
  final String publicBaseUrl;
  final String profileId;
  final String apiKeyPanel;

  /// آیا تمام مقادیر لازم موجود است؟
  bool get isValid =>
      accessKey.isNotEmpty &&
      secretKey.isNotEmpty &&
      bucket.isNotEmpty &&
      region.isNotEmpty &&
      endpoint.isNotEmpty;

  ArvanConfigModel copyWith({
    String? accessKey,
    String? secretKey,
    String? bucket,
    String? region,
    String? endpoint,
    String? publicBaseUrl,
    String? profileId,
    String? apiKeyPanel,
  }) {
    return ArvanConfigModel(
      accessKey: accessKey ?? this.accessKey,
      secretKey: secretKey ?? this.secretKey,
      bucket: bucket ?? this.bucket,
      region: region ?? this.region,
      endpoint: endpoint ?? this.endpoint,
      publicBaseUrl: publicBaseUrl ?? this.publicBaseUrl,
      profileId: profileId ?? this.profileId,
      apiKeyPanel: apiKeyPanel ?? this.apiKeyPanel,
    );
  }

  /// ساخت از روی پاسخ Edge Function (با پشتیبانی از camelCase و snake_case).
  factory ArvanConfigModel.fromBucketJson(Map<String, dynamic> map) {
    String pick(String a, String b) => (map[a]?.toString().isNotEmpty ?? false)
        ? map[a].toString()
        : map[b]?.toString() ?? '';

    return ArvanConfigModel(
      accessKey: pick('accessKey', 'accesskey'),
      secretKey: pick('secretKey', 'secretkey'),
      bucket: map['bucket']?.toString() ?? '',
      region: map['region']?.toString() ?? '',
      endpoint: map['endpoint']?.toString() ?? '',
      publicBaseUrl: pick('publicUrl', 'publicurl'),
      profileId:
          map['profileId']?.toString() ?? map['profile_id']?.toString() ?? '',
      apiKeyPanel:
          map['apiKeyPanel']?.toString() ??
          map['apikey_panel']?.toString() ??
          '',
    );
  }

  Map<String, dynamic> toJson() => _$ArvanConfigModelToJson(this);

  factory ArvanConfigModel.fromJson(Map<String, dynamic> json) =>
      _$ArvanConfigModelFromJson(json);

  @override
  String toString() =>
      'ArvanConfigModel(bucket: $bucket, region: $region, valid: $isValid)';
}
