import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/storage_remote_data_source.dart';

/// 🖼️ ریپازیتوریِ ذخیره‌سازی فایل.
abstract class StorageRepository {
  /// آپلود فایل و بازگرداندن مسیر و URL عمومی.
  Future<Either<Failure, ({String path, String publicUrl})>> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  /// حذف یک یا چند فایل.
  Future<Either<Failure, Unit>> deleteFiles({required List<String> paths});

  /// ساخت URL امضا شده.
  Future<Either<Failure, String>> createSignedUrl({
    required String bucketId,
    required String fileId,
    int expiresInSeconds = 60 * 60,
  });

  /// استخراج مسیر فایل از URL.
  String? extractFilePath(String imageUrl);
}

/// 🖼️ پیاده‌سازیِ ریپازیتوریِ ذخیره‌سازی فایل.
@LazySingleton(as: StorageRepository)
class StorageRepositoryImpl implements StorageRepository {
  StorageRepositoryImpl(this._remote);

  final StorageRemoteDataSource _remote;

  @override
  Future<Either<Failure, ({String path, String publicUrl})>> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    return guardFuture(
      () => _remote.uploadFile(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteFiles({required List<String> paths}) {
    return guardFutureUnit(() => _remote.deleteFiles(paths: paths));
  }

  @override
  Future<Either<Failure, String>> createSignedUrl({
    required String bucketId,
    required String fileId,
    int expiresInSeconds = 60 * 60,
  }) {
    return guardFuture(
      () => _remote.createSignedUrl(
        bucketId: bucketId,
        fileId: fileId,
        expiresInSeconds: expiresInSeconds,
      ),
    );
  }

  @override
  String? extractFilePath(String imageUrl) => _remote.extractFilePath(imageUrl);
}
