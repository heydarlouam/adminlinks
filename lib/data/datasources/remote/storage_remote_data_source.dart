import 'dart:typed_data';

import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 🖼️ دیتاسورسِ آنلاینِ ذخیره‌سازی فایل (Supabase Storage).
abstract class StorageRemoteDataSource {
  /// آپلود فایل در باکت پیش‌فرض و بازگرداندن مسیر و URL عمومی.
  Future<({String path, String publicUrl})> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  /// حذف یک یا چند فایل از باکت پیش‌فرض.
  Future<void> deleteFiles({required List<String> paths});

  /// ساخت URL امضا شده برای فایل‌های private.
  Future<String> createSignedUrl({
    required String bucketId,
    required String fileId,
    int expiresInSeconds = 60 * 60,
  });

  /// استخراج مسیر فایل از URL عمومی Supabase Storage.
  String? extractFilePath(String imageUrl);
}

/// 🖼️ پیاده‌سازیِ دیتاسورسِ آنلاینِ ذخیره‌سازی فایل.
@LazySingleton(as: StorageRemoteDataSource)
class StorageRemoteDataSourceImpl implements StorageRemoteDataSource {
  StorageRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<({String path, String publicUrl})> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    return _client.uploadFile(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  @override
  Future<void> deleteFiles({required List<String> paths}) {
    return _client.deleteFiles(paths: paths);
  }

  @override
  Future<String> createSignedUrl({
    required String bucketId,
    required String fileId,
    int expiresInSeconds = 60 * 60,
  }) {
    return _client.createSignedUrl(
      bucketId: bucketId,
      fileId: fileId,
      expiresInSeconds: expiresInSeconds,
    );
  }

  @override
  String? extractFilePath(String imageUrl) {
    try {
      final uri = Uri.parse(imageUrl);

      const publicPrefix = '/storage/v1/object/public/';
      const signPrefix = '/storage/v1/object/sign/';

      if (uri.path.contains(publicPrefix)) {
        final after = uri.path.split(publicPrefix).last;
        final parts = after.split('/');
        if (parts.length > 1) return parts.sublist(1).join('/');
      }

      if (uri.path.contains(signPrefix)) {
        final after = uri.path.split(signPrefix).last;
        final parts = after.split('/');
        if (parts.length > 1) return parts.sublist(1).join('/');
      }

      return uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
    } catch (_) {
      return null;
    }
  }
}
