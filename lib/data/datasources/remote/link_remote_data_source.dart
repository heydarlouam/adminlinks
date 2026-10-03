import 'package:adminlinks/core/models/link_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 🔗 دیتاسورسِ آنلاینِ لینک‌های پروفایل (جدول `profile_links`).
abstract class LinkRemoteDataSource {
  Future<List<LinkModel>> getProfileLinks(String profileId);

  Future<LinkModel> createProfileLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  });

  Future<void> updateProfileLink({
    required String documentId,
    String? nameFa,
    String? linkUrl,
    String? iconUrl,
  });

  Future<void> deleteProfileLink(String documentId);
}

/// 🔗 پیاده‌سازیِ دیتاسورسِ آنلاینِ لینک‌های پروفایل.
@LazySingleton(as: LinkRemoteDataSource)
class LinkRemoteDataSourceImpl implements LinkRemoteDataSource {
  LinkRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<LinkModel>> getProfileLinks(String profileId) async {
    final rows = await _client.query(
      table: 'profile_links',
      filter: {'profiles_id': profileId},
    );
    return rows.map(LinkModel.fromMap).toList();
  }

  @override
  Future<LinkModel> createProfileLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) async {
    final row = await _client.insert(
      table: 'profile_links',
      values: {
        'profiles_id': profileId,
        'icon_url': iconUrl,
        'name_fa': nameFa,
        'link_url': linkUrl,
        'type': type,
      },
    );
    return LinkModel.fromMap(row);
  }

  @override
  Future<void> updateProfileLink({
    required String documentId,
    String? nameFa,
    String? linkUrl,
    String? iconUrl,
  }) async {
    final data = <String, dynamic>{};

    if (nameFa != null) data['name_fa'] = nameFa;
    if (linkUrl != null) data['link_url'] = linkUrl;
    if (iconUrl != null) data['icon_url'] = iconUrl;

    if (data.isEmpty) return;

    await _client.update(
      table: 'profile_links',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteProfileLink(String documentId) {
    return _client.delete(table: 'profile_links', filter: {'id': documentId});
  }
}
