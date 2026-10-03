import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/certificate_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/certificate_remote_data_source.dart';

/// 🎓 ریپازیتوریِ گواهی‌ها.
abstract class CertificateRepository {
  Future<Either<Failure, List<CertificateModel>>> getCertificates(
    String profileId,
  );

  Future<Either<Failure, CertificateModel>> createCertificate({
    required String profileId,
    required String imageUrl,
    required String nameFa,
    required String linkUrl,
    int isActive = 1,
  });

  Future<Either<Failure, Unit>> updateCertificate({
    required String documentId,
    String? imageUrl,
    String? nameFa,
    String? linkUrl,
    int? isActive,
  });

  Future<Either<Failure, Unit>> deleteCertificate(String documentId);
}

/// 🎓 پیاده‌سازیِ ریپازیتوریِ گواهی‌ها.
@LazySingleton(as: CertificateRepository)
class CertificateRepositoryImpl implements CertificateRepository {
  CertificateRepositoryImpl(this._remote);

  final CertificateRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<CertificateModel>>> getCertificates(
    String profileId,
  ) {
    return guardFuture(() => _remote.getCertificates(profileId));
  }

  @override
  Future<Either<Failure, CertificateModel>> createCertificate({
    required String profileId,
    required String imageUrl,
    required String nameFa,
    required String linkUrl,
    int isActive = 1,
  }) {
    return guardFuture(
      () => _remote.createCertificate(
        profileId: profileId,
        imageUrl: imageUrl,
        nameFa: nameFa,
        linkUrl: linkUrl,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateCertificate({
    required String documentId,
    String? imageUrl,
    String? nameFa,
    String? linkUrl,
    int? isActive,
  }) {
    return guardFutureUnit(
      () => _remote.updateCertificate(
        documentId: documentId,
        imageUrl: imageUrl,
        nameFa: nameFa,
        linkUrl: linkUrl,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteCertificate(String documentId) {
    return guardFutureUnit(() => _remote.deleteCertificate(documentId));
  }
}
