import 'package:adminlinks/core/models/category_item_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 📋 دیتاسورسِ آنلاینِ آیتم‌های دسته‌بندی (جدول `category_items`).
abstract class CategoryItemRemoteDataSource {
  Future<List<CategoryItemModel>> getCategoryItems(String profileCategoryId);

  Future<CategoryItemModel> createCategoryItem({
    required String profileCategoryId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool isActive = true,
  });

  Future<void> updateCategoryItem({
    required String documentId,
    String? title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  });

  Future<void> deleteCategoryItem(String documentId);
}

/// 📋 پیاده‌سازیِ دیتاسورسِ آنلاینِ آیتم‌های دسته‌بندی.
@LazySingleton(as: CategoryItemRemoteDataSource)
class CategoryItemRemoteDataSourceImpl implements CategoryItemRemoteDataSource {
  CategoryItemRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<CategoryItemModel>> getCategoryItems(
    String profileCategoryId,
  ) async {
    final rows = await _client.query(
      table: 'category_items',
      filter: {'profile_categories_id': profileCategoryId},
    );
    return rows.map(CategoryItemModel.fromMap).toList();
  }

  @override
  Future<CategoryItemModel> createCategoryItem({
    required String profileCategoryId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool isActive = true,
  }) async {
    final row = await _client.insert(
      table: 'category_items',
      values: {
        'profile_categories_id': profileCategoryId,
        'title': title,
        if (description != null) 'description': description,
        if (imageUrl != null) 'image_url': imageUrl,
        if (price != null) 'price': price,
        if (clickUrl != null) 'click_url': clickUrl,
        'is_active': isActive,
      },
    );
    return CategoryItemModel.fromMap(row);
  }

  @override
  Future<void> updateCategoryItem({
    required String documentId,
    String? title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  }) async {
    final data = <String, dynamic>{};

    if (title != null) data['title'] = title;
    if (description != null) data['description'] = description;
    if (imageUrl != null) data['image_url'] = imageUrl;
    if (price != null) data['price'] = price;
    if (clickUrl != null) data['click_url'] = clickUrl;
    if (isActive != null) data['is_active'] = isActive;

    if (data.isEmpty) return;

    await _client.update(
      table: 'category_items',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteCategoryItem(String documentId) {
    return _client.delete(table: 'category_items', filter: {'id': documentId});
  }
}
