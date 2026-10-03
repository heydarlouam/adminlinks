import 'package:adminlinks/core/models/certificate_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 🎓 دیتاسورسِ آنلاینِ گواهی‌ها (جدول `certificates`).
abstract class CertificateRemoteDataSource {
  Future<List<CertificateModel>> getCertificates(String profileId);

  Future<CertificateModel> createCertificate({
    required String profileId,
    required String imageUrl,
    required String nameFa,
    required String linkUrl,
    int isActive = 1,
  });

  Future<void> updateCertificate({
    required String documentId,
    String? imageUrl,
    String? nameFa,
    String? linkUrl,
    int? isActive,
  });

  Future<void> deleteCertificate(String documentId);
}

/// 🎓 پیاده‌سازیِ دیتاسورسِ آنلاینِ گواهی‌ها.
@LazySingleton(as: CertificateRemoteDataSource)
class CertificateRemoteDataSourceImpl implements CertificateRemoteDataSource {
  CertificateRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<CertificateModel>> getCertificates(String profileId) async {
    final rows = await _client.query(
      table: 'certificates',
      filter: {'profiles_id': profileId},
    );
    return rows.map(CertificateModel.fromMap).toList();
  }

  @override
  Future<CertificateModel> createCertificate({
    required String profileId,
    required String imageUrl,
    required String nameFa,
    required String linkUrl,
    int isActive = 1,
  }) async {
    final row = await _client.insert(
      table: 'certificates',
      values: {
        'profiles_id': profileId,
        'image_url': imageUrl,
        'name_fa': nameFa,
        'link_url': linkUrl,
        'is_active': isActive,
      },
    );
    return CertificateModel.fromMap(row);
  }

  @override
  Future<void> updateCertificate({
    required String documentId,
    String? imageUrl,
    String? nameFa,
    String? linkUrl,
    int? isActive,
  }) async {
    final data = <String, dynamic>{};

    if (imageUrl != null) data['image_url'] = imageUrl;
    if (nameFa != null) data['name_fa'] = nameFa;
    if (linkUrl != null) data['link_url'] = linkUrl;
    if (isActive != null) data['is_active'] = isActive;

    if (data.isEmpty) return;

    await _client.update(
      table: 'certificates',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteCertificate(String documentId) {
    return _client.delete(table: 'certificates', filter: {'id': documentId});
  }
}
