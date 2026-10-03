import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/link_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/link_remote_data_source.dart';

/// 🔗 ریپازیتوریِ لینک‌های پروفایل.
abstract class LinkRepository {
  Future<Either<Failure, List<LinkModel>>> getProfileLinks(String profileId);

  Future<Either<Failure, LinkModel>> createProfileLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  });

  Future<Either<Failure, Unit>> updateProfileLink({
    required String documentId,
    String? nameFa,
    String? linkUrl,
    String? iconUrl,
  });

  Future<Either<Failure, Unit>> deleteProfileLink(String documentId);
}

/// 🔗 پیاده‌سازیِ ریپازیتوریِ لینک‌های پروفایل.
@LazySingleton(as: LinkRepository)
class LinkRepositoryImpl implements LinkRepository {
  LinkRepositoryImpl(this._remote);

  final LinkRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<LinkModel>>> getProfileLinks(String profileId) {
    return guardFuture(() => _remote.getProfileLinks(profileId));
  }

  @override
  Future<Either<Failure, LinkModel>> createProfileLink({
    required String profileId,
    required String iconUrl,
    required String nameFa,
    required String linkUrl,
    required String type,
  }) {
    return guardFuture(
      () => _remote.createProfileLink(
        profileId: profileId,
        iconUrl: iconUrl,
        nameFa: nameFa,
        linkUrl: linkUrl,
        type: type,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateProfileLink({
    required String documentId,
    String? nameFa,
    String? linkUrl,
    String? iconUrl,
  }) {
    return guardFutureUnit(
      () => _remote.updateProfileLink(
        documentId: documentId,
        nameFa: nameFa,
        linkUrl: linkUrl,
        iconUrl: iconUrl,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteProfileLink(String documentId) {
    return guardFutureUnit(() => _remote.deleteProfileLink(documentId));
  }
}
