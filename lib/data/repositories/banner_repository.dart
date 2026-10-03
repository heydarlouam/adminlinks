import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/banner_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/banner_remote_data_source.dart';

/// 🖼️ ریپازیتوریِ بنرها.
abstract class BannerRepository {
  Future<Either<Failure, List<BannerModel>>> getBanners(String profileId);

  Future<Either<Failure, BannerModel>> createBanner({
    required String profileId,
    required String imageUrl,
    required String linkUrl,
    int sortOrder = 0,
    int isActive = 1,
  });

  Future<Either<Failure, Unit>> updateBanner({
    required String documentId,
    String? imageUrl,
    String? linkUrl,
    int? sortOrder,
    int? isActive,
  });

  Future<Either<Failure, Unit>> deleteBanner(String documentId);
}

/// 🖼️ پیاده‌سازیِ ریپازیتوریِ بنرها.
@LazySingleton(as: BannerRepository)
class BannerRepositoryImpl implements BannerRepository {
  BannerRepositoryImpl(this._remote);

  final BannerRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<BannerModel>>> getBanners(String profileId) {
    return guardFuture(() => _remote.getBanners(profileId));
  }

  @override
  Future<Either<Failure, BannerModel>> createBanner({
    required String profileId,
    required String imageUrl,
    required String linkUrl,
    int sortOrder = 0,
    int isActive = 1,
  }) {
    return guardFuture(
      () => _remote.createBanner(
        profileId: profileId,
        imageUrl: imageUrl,
        linkUrl: linkUrl,
        sortOrder: sortOrder,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateBanner({
    required String documentId,
    String? imageUrl,
    String? linkUrl,
    int? sortOrder,
    int? isActive,
  }) {
    return guardFutureUnit(
      () => _remote.updateBanner(
        documentId: documentId,
        imageUrl: imageUrl,
        linkUrl: linkUrl,
        sortOrder: sortOrder,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteBanner(String documentId) {
    return guardFutureUnit(() => _remote.deleteBanner(documentId));
  }
}
