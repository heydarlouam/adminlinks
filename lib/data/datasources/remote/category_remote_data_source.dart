import 'package:adminlinks/core/models/category_model.dart';
import 'package:adminlinks/core/models/link_catalog_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 📂 دیتاسورسِ آنلاینِ دسته‌بندی‌ها.
///
/// شامل دو بخش است:
/// 1. `categories_link` — کاتالوگ آیکون‌های پیش‌فرض.
/// 2. `profile_categories` — دسته‌بندی‌های خود کاربر.
abstract class CategoryRemoteDataSource {
  /// کاتالوگ آیکون‌ها بر اساس نوع (مثلاً `social`).
  Future<List<LinkCatalogModel>> getCategoriesByType(String type);

  /// دسته‌بندی‌های پروفایل کاربر (با فیلتر اختیاری نوع).
  Future<List<CategoryModel>> getProfileCategories({
    required String profileId,
    String? type,
  });

  Future<CategoryModel> createProfileCategory({
    required String profileId,
    required String nameFa,
    required String type,
    bool isActive = true,
  });

  Future<void> updateProfileCategory({
    required String documentId,
    String? nameFa,
    bool? isActive,
  });

  Future<void> deleteProfileCategory(String documentId);
}

/// 📂 پیاده‌سازیِ دیتاسورسِ آنلاینِ دسته‌بندی‌ها.
@LazySingleton(as: CategoryRemoteDataSource)
class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  CategoryRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<LinkCatalogModel>> getCategoriesByType(String type) async {
    final rows = await _client.query(
      table: 'categories_link',
      filter: {'type': type},
    );
    return rows.map(LinkCatalogModel.fromMap).toList();
  }

  @override
  Future<List<CategoryModel>> getProfileCategories({
    required String profileId,
    String? type,
  }) async {
    final filter = <String, dynamic>{'profiles_id': profileId};
    if (type != null) filter['type'] = type;

    final rows = await _client.query(
      table: 'profile_categories',
      filter: filter,
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<CategoryModel> createProfileCategory({
    required String profileId,
    required String nameFa,
    required String type,
    bool isActive = true,
  }) async {
    final row = await _client.insert(
      table: 'profile_categories',
      values: {
        'profiles_id': profileId,
        'name_fa': nameFa,
        'type': type,
        'is_active': isActive,
      },
    );
    return CategoryModel.fromMap(row);
  }

  @override
  Future<void> updateProfileCategory({
    required String documentId,
    String? nameFa,
    bool? isActive,
  }) async {
    final data = <String, dynamic>{};

    if (nameFa != null) data['name_fa'] = nameFa;
    if (isActive != null) data['is_active'] = isActive;

    if (data.isEmpty) return;

    await _client.update(
      table: 'profile_categories',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteProfileCategory(String documentId) {
    return _client.delete(
      table: 'profile_categories',
      filter: {'id': documentId},
    );
  }
}
