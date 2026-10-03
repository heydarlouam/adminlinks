import 'package:adminlinks/core/models/profile_bucket_response.dart';
import 'package:adminlinks/core/models/user_model.dart';
import 'package:adminlinks/core/network/api_config.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 👤 دیتاسورسِ آنلاینِ پروفایل کاربر (جدول `profiles`).
abstract class UserRemoteDataSource {
  Future<UserModel?> findUserByPathUrl(String pathUrl);

  Future<UserModel?> getMyProfile();

  Future<List<UserModel>> listUsers();

  Future<void> updateUserPageTypes({
    required String documentId,
    required List<String> pageTypes,
  });

  Future<void> updateUser({
    required String documentId,
    required String fullname,
    required String brandName,
    required String phone,
    required String pathUrl,
    String? bio,
    String? logoUrl,
    String? domainUrl,
    String? font,
    List<String>? pageType,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? expireDate,
  });

  Future<void> updateUserLogo({
    required String documentId,
    required String logoUrl,
  });

  Future<ProfileBucketResponse?> fetchProfileBucket({
    required String apiKeyPanel,
  });
}

/// 👤 پیاده‌سازیِ دیتاسورسِ آنلاینِ پروفایل کاربر.
@LazySingleton(as: UserRemoteDataSource)
class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  UserRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<UserModel?> findUserByPathUrl(String pathUrl) async {
    final rows = await _client.query(
      table: 'profiles',
      filter: {'path_url': pathUrl},
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<UserModel?> getMyProfile() async {
    final userId = _client.currentUserId;
    if (userId == null) return null;

    final rows = await _client.query(
      table: 'profiles',
      filter: {'user_id': userId},
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<List<UserModel>> listUsers() async {
    final rows = await _client.query(
      table: 'profiles',
      orderColumn: 'created_at',
      ascending: false,
    );
    return rows.map(UserModel.fromMap).toList();
  }

  @override
  Future<void> updateUserPageTypes({
    required String documentId,
    required List<String> pageTypes,
  }) {
    return _client.update(
      table: 'profiles',
      values: {'page_type': pageTypes.join(',')},
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> updateUser({
    required String documentId,
    required String fullname,
    required String brandName,
    required String phone,
    required String pathUrl,
    String? bio,
    String? logoUrl,
    String? domainUrl,
    String? font,
    List<String>? pageType,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? expireDate,
  }) async {
    final data = <String, dynamic>{
      'fullname': fullname,
      'brand_name': brandName,
      'phone': phone,
      'path_url': pathUrl,
    };

    if (bio != null) data['bio'] = bio;
    if (logoUrl != null) data['logo_url'] = logoUrl;
    if (domainUrl != null) data['domain_url'] = domainUrl;
    if (font != null) data['fonts'] = font;
    if (pageType != null) data['page_type'] = pageType.join(',');
    if (changeLogoColor != null) data['change_logo_color'] = changeLogoColor;
    if (saveContact != null) data['save_contact'] = saveContact;
    if (viewPhoneNumber != null) data['view_phone_number'] = viewPhoneNumber;
    if (expireDate != null) data['expire_date'] = expireDate;

    await _client.update(
      table: 'profiles',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> updateUserLogo({
    required String documentId,
    required String logoUrl,
  }) {
    return _client.update(
      table: 'profiles',
      values: {'logo_url': logoUrl},
      filter: {'id': documentId},
    );
  }

  @override
  Future<ProfileBucketResponse?> fetchProfileBucket({
    required String apiKeyPanel,
  }) async {
    if (apiKeyPanel.isEmpty) return null;

    final body = await _client.postToExternalFunction(
      url: ApiConfig.profileBucketUrl,
      body: {'apikey_panel': apiKeyPanel},
    );

    return ProfileBucketResponse.fromMap(body);
  }
}
