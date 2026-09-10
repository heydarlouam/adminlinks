// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// category_items
class CategoryItems {
  CategoryItems({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.title,
    this.description,
    this.imageUrl,
    this.price,
    this.clickUrl,
    this.isActive,
    this.profileCategoriesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// title
  final String? title;
  /// description
  final String? description;
  /// image_url
  final String? imageUrl;
  /// price
  final String? price;
  /// click_url
  final String? clickUrl;
  /// is_active
  final bool? isActive;
  /// شناسهٔ profile_categories
  final String? profileCategoriesId;

  factory CategoryItems.fromJson(Map<String, dynamic> j) => CategoryItems(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        title: j['title'] as String?,
        description: j['description'] as String?,
        imageUrl: j['image_url'] as String?,
        price: j['price'] as String?,
        clickUrl: j['click_url'] as String?,
        isActive: j['is_active'] as bool?,
        profileCategoriesId: j['profile_categories_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'title': title,
        'description': description,
        'image_url': imageUrl,
        'price': price,
        'click_url': clickUrl,
        'is_active': isActive,
        'profile_categories_id': profileCategoriesId,
      };
}

/// ورودی ساخت یا ویرایش `category_items`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class CategoryItemsInput {
  CategoryItemsInput({
    this.title,
    this.description,
    this.imageUrl,
    this.price,
    this.clickUrl,
    this.isActive,
    this.profileCategoriesId,
  });

  /// title
  final String? title;
  /// description
  final String? description;
  /// image_url
  final String? imageUrl;
  /// price
  final String? price;
  /// click_url
  final String? clickUrl;
  /// is_active
  final bool? isActive;
  /// شناسهٔ profile_categories
  final String? profileCategoriesId;

  Map<String, dynamic> toJson() => {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (imageUrl != null) 'image_url': imageUrl,
        if (price != null) 'price': price,
        if (clickUrl != null) 'click_url': clickUrl,
        if (isActive != null) 'is_active': isActive,
        if (profileCategoriesId != null) 'profile_categories_id': profileCategoriesId,
      };
}
