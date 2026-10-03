import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/category_model.dart';
import '../../core/models/link_catalog_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/category_remote_data_source.dart';

/// 📂 ریپازیتوریِ دسته‌بندی‌ها.
abstract class CategoryRepository {
  Future<Either<Failure, List<LinkCatalogModel>>> getCategoriesByType(
    String type,
  );

  Future<Either<Failure, List<CategoryModel>>> getProfileCategories({
    required String profileId,
    String? type,
  });

  Future<Either<Failure, CategoryModel>> createProfileCategory({
    required String profileId,
    required String nameFa,
    required String type,
    bool isActive = true,
  });

  Future<Either<Failure, Unit>> updateProfileCategory({
    required String documentId,
    String? nameFa,
    bool? isActive,
  });

  Future<Either<Failure, Unit>> deleteProfileCategory(String documentId);
}

/// 📂 پیاده‌سازیِ ریپازیتوریِ دسته‌بندی‌ها.
@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._remote);

  final CategoryRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<LinkCatalogModel>>> getCategoriesByType(
    String type,
  ) {
    return guardFuture(() => _remote.getCategoriesByType(type));
  }

  @override
  Future<Either<Failure, List<CategoryModel>>> getProfileCategories({
    required String profileId,
    String? type,
  }) {
    return guardFuture(
      () => _remote.getProfileCategories(profileId: profileId, type: type),
    );
  }

  @override
  Future<Either<Failure, CategoryModel>> createProfileCategory({
    required String profileId,
    required String nameFa,
    required String type,
    bool isActive = true,
  }) {
    return guardFuture(
      () => _remote.createProfileCategory(
        profileId: profileId,
        nameFa: nameFa,
        type: type,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateProfileCategory({
    required String documentId,
    String? nameFa,
    bool? isActive,
  }) {
    return guardFutureUnit(
      () => _remote.updateProfileCategory(
        documentId: documentId,
        nameFa: nameFa,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteProfileCategory(String documentId) {
    return guardFutureUnit(() => _remote.deleteProfileCategory(documentId));
  }
}
