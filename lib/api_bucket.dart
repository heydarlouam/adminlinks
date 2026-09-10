// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// api_bucket
class ApiBucket {
  ApiBucket({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.accesskey,
    this.secretkey,
    this.bucket,
    this.region,
    this.endpoint,
    this.publicurl,
    this.apikeypanel,
    this.bucketProjectName,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// accessKey
  final String? accesskey;
  /// secretKey
  final String? secretkey;
  /// bucket
  final String? bucket;
  /// region
  final String? region;
  /// endpoint
  final String? endpoint;
  /// publicUrl
  final String? publicurl;
  /// apikeypanel
  final String? apikeypanel;
  /// bucket_project_name
  final String? bucketProjectName;
  /// شناسهٔ profiles
  final String? profilesId;

  factory ApiBucket.fromJson(Map<String, dynamic> j) => ApiBucket(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        accesskey: j['accesskey'] as String?,
        secretkey: j['secretkey'] as String?,
        bucket: j['bucket'] as String?,
        region: j['region'] as String?,
        endpoint: j['endpoint'] as String?,
        publicurl: j['publicurl'] as String?,
        apikeypanel: j['apikeypanel'] as String?,
        bucketProjectName: j['bucket_project_name'] as String?,
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'accesskey': accesskey,
        'secretkey': secretkey,
        'bucket': bucket,
        'region': region,
        'endpoint': endpoint,
        'publicurl': publicurl,
        'apikeypanel': apikeypanel,
        'bucket_project_name': bucketProjectName,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `api_bucket`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class ApiBucketInput {
  ApiBucketInput({
    this.accesskey,
    this.secretkey,
    this.bucket,
    this.region,
    this.endpoint,
    this.publicurl,
    this.apikeypanel,
    this.bucketProjectName,
    this.profilesId,
  });

  /// accessKey
  final String? accesskey;
  /// secretKey
  final String? secretkey;
  /// bucket
  final String? bucket;
  /// region
  final String? region;
  /// endpoint
  final String? endpoint;
  /// publicUrl
  final String? publicurl;
  /// apikeypanel
  final String? apikeypanel;
  /// bucket_project_name
  final String? bucketProjectName;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (accesskey != null) 'accesskey': accesskey,
        if (secretkey != null) 'secretkey': secretkey,
        if (bucket != null) 'bucket': bucket,
        if (region != null) 'region': region,
        if (endpoint != null) 'endpoint': endpoint,
        if (publicurl != null) 'publicurl': publicurl,
        if (apikeypanel != null) 'apikeypanel': apikeypanel,
        if (bucketProjectName != null) 'bucket_project_name': bucketProjectName,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
