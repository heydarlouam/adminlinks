import 'package:adminlinks/core/models/banner_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 🖼️ دیتاسورسِ آنلاینِ بنرها (جدول `banners`).
abstract class BannerRemoteDataSource {
  Future<List<BannerModel>> getBanners(String profileId);

  Future<BannerModel> createBanner({
    required String profileId,
    required String imageUrl,
    required String linkUrl,
    int sortOrder = 0,
    int isActive = 1,
  });

  Future<void> updateBanner({
    required String documentId,
    String? imageUrl,
    String? linkUrl,
    int? sortOrder,
    int? isActive,
  });

  Future<void> deleteBanner(String documentId);
}

/// 🖼️ پیاده‌سازیِ دیتاسورسِ آنلاینِ بنرها.
@LazySingleton(as: BannerRemoteDataSource)
class BannerRemoteDataSourceImpl implements BannerRemoteDataSource {
  BannerRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<BannerModel>> getBanners(String profileId) async {
    final rows = await _client.query(
      table: 'banners',
      filter: {'profiles_id': profileId},
      orderColumn: 'sort_order',
      ascending: true,
    );
    return rows.map(BannerModel.fromMap).toList();
  }

  @override
  Future<BannerModel> createBanner({
    required String profileId,
    required String imageUrl,
    required String linkUrl,
    int sortOrder = 0,
    int isActive = 1,
  }) async {
    final row = await _client.insert(
      table: 'banners',
      values: {
        'profiles_id': profileId,
        'image_url': imageUrl,
        'link_url': linkUrl,
        'sort_order': sortOrder,
        'is_active': isActive,
      },
    );
    return BannerModel.fromMap(row);
  }

  @override
  Future<void> updateBanner({
    required String documentId,
    String? imageUrl,
    String? linkUrl,
    int? sortOrder,
    int? isActive,
  }) async {
    final data = <String, dynamic>{};

    if (imageUrl != null) data['image_url'] = imageUrl;
    if (linkUrl != null) data['link_url'] = linkUrl;
    if (sortOrder != null) data['sort_order'] = sortOrder;
    if (isActive != null) data['is_active'] = isActive;

    if (data.isEmpty) return;

    await _client.update(
      table: 'banners',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteBanner(String documentId) {
    return _client.delete(table: 'banners', filter: {'id': documentId});
  }
}
