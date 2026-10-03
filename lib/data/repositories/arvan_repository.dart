import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/arvan_config_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/local/local_storage_data_source.dart';
import '../datasources/remote/arvan_remote_data_source.dart';

/// ☁️ ریپازیتوریِ فضای ابری Arvan.
///
/// تنظیمات Arvan را از حافظهٔ محلی می‌خواند و فایل‌ها را به فضای
/// ابری آپلود می‌کند.
abstract class ArvanRepository {
  /// آپلود فایل به فضای ابری Arvan و بازگرداندن URL عمومی.
  Future<Either<Failure, String>> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  });

  /// تنظیمات Arvan از حافظهٔ محلی.
  ArvanConfigModel get config;

  /// آیا تنظیمات Arvan معتبر است؟
  bool get isConfigValid;
}

/// ☁️ پیاده‌سازیِ ریپازیتوریِ فضای ابری Arvan.
@LazySingleton(as: ArvanRepository)
class ArvanRepositoryImpl implements ArvanRepository {
  ArvanRepositoryImpl(this._remote, this._local);

  final ArvanRemoteDataSource _remote;
  final LocalDataSource _local;

  @override
  Future<Either<Failure, String>> uploadFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    return guardFuture(
      () => _remote.uploadFile(
        config: _local.arvanConfig,
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
      ),
    );
  }

  @override
  ArvanConfigModel get config => _local.arvanConfig;

  @override
  bool get isConfigValid => _local.arvanConfig.isValid;
}
