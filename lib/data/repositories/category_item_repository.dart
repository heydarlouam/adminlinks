import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/category_item_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/category_item_remote_data_source.dart';

/// 📋 ریپازیتوریِ آیتم‌های دسته‌بندی.
abstract class CategoryItemRepository {
  Future<Either<Failure, List<CategoryItemModel>>> getCategoryItems(
    String profileCategoryId,
  );

  Future<Either<Failure, CategoryItemModel>> createCategoryItem({
    required String profileCategoryId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool isActive = true,
  });

  Future<Either<Failure, Unit>> updateCategoryItem({
    required String documentId,
    String? title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  });

  Future<Either<Failure, Unit>> deleteCategoryItem(String documentId);
}

/// 📋 پیاده‌سازیِ ریپازیتوریِ آیتم‌های دسته‌بندی.
@LazySingleton(as: CategoryItemRepository)
class CategoryItemRepositoryImpl implements CategoryItemRepository {
  CategoryItemRepositoryImpl(this._remote);

  final CategoryItemRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<CategoryItemModel>>> getCategoryItems(
    String profileCategoryId,
  ) {
    return guardFuture(() => _remote.getCategoryItems(profileCategoryId));
  }

  @override
  Future<Either<Failure, CategoryItemModel>> createCategoryItem({
    required String profileCategoryId,
    required String title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool isActive = true,
  }) {
    return guardFuture(
      () => _remote.createCategoryItem(
        profileCategoryId: profileCategoryId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        price: price,
        clickUrl: clickUrl,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateCategoryItem({
    required String documentId,
    String? title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  }) {
    return guardFutureUnit(
      () => _remote.updateCategoryItem(
        documentId: documentId,
        title: title,
        description: description,
        imageUrl: imageUrl,
        price: price,
        clickUrl: clickUrl,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteCategoryItem(String documentId) {
    return guardFutureUnit(() => _remote.deleteCategoryItem(documentId));
  }
}
