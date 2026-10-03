import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/profile_bucket_response.dart';
import '../../core/models/user_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/exceptions.dart';
import '../../core/network/failures.dart';
import '../datasources/local/local_storage_data_source.dart';
import '../datasources/remote/user_remote_data_source.dart';

/// 👤 ریپازیتوریِ پروفایل کاربر.
abstract class UserRepository {
  Future<Either<Failure, UserModel?>> findUserByPathUrl(String pathUrl);

  Future<Either<Failure, UserModel?>> getMyProfile();

  Future<Either<Failure, List<UserModel>>> listUsers();

  Future<Either<Failure, Unit>> updateUserPageTypes({
    required String documentId,
    required List<String> pageTypes,
  });

  Future<Either<Failure, Unit>> updateUser({
    required String documentId,
    required String fullname,
    required String brandName,
    required String phone,
    required String pathUrl,
    String? bio,
    String? logoUrl,
    String? domainUrl,
    String? font,
    List<String>? pageType,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? expireDate,
  });

  Future<Either<Failure, Unit>> updateUserLogo({
    required String documentId,
    required String logoUrl,
  });

  /// همگام‌سازی expire_date / page_type با پنل کاربر.
  Future<Either<Failure, bool>> refreshProfileFromPanel();

  /// دریافت اطلاعات پنل از Edge Function خارجی.
  Future<Either<Failure, ProfileBucketResponse?>> fetchProfileBucket({
    required String apiKeyPanel,
  });
}

/// 👤 پیاده‌سازیِ ریپازیتوریِ پروفایل کاربر.
@LazySingleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl(this._userRemote, this._local);

  final UserRemoteDataSource _userRemote;
  final LocalDataSource _local;

  @override
  Future<Either<Failure, UserModel?>> findUserByPathUrl(String pathUrl) {
    return guardFuture(() => _userRemote.findUserByPathUrl(pathUrl));
  }

  @override
  Future<Either<Failure, UserModel?>> getMyProfile() {
    return guardFuture(() => _userRemote.getMyProfile());
  }

  @override
  Future<Either<Failure, List<UserModel>>> listUsers() {
    return guardFuture(() => _userRemote.listUsers());
  }

  @override
  Future<Either<Failure, Unit>> updateUserPageTypes({
    required String documentId,
    required List<String> pageTypes,
  }) {
    return guardFutureUnit(
      () => _userRemote.updateUserPageTypes(
        documentId: documentId,
        pageTypes: pageTypes,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateUser({
    required String documentId,
    required String fullname,
    required String brandName,
    required String phone,
    required String pathUrl,
    String? bio,
    String? logoUrl,
    String? domainUrl,
    String? font,
    List<String>? pageType,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? expireDate,
  }) {
    return guardFutureUnit(
      () => _userRemote.updateUser(
        documentId: documentId,
        fullname: fullname,
        brandName: brandName,
        phone: phone,
        pathUrl: pathUrl,
        bio: bio,
        logoUrl: logoUrl,
        domainUrl: domainUrl,
        font: font,
        pageType: pageType,
        changeLogoColor: changeLogoColor,
        saveContact: saveContact,
        viewPhoneNumber: viewPhoneNumber,
        expireDate: expireDate,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateUserLogo({
    required String documentId,
    required String logoUrl,
  }) {
    return guardFutureUnit(
      () =>
          _userRemote.updateUserLogo(documentId: documentId, logoUrl: logoUrl),
    );
  }

  @override
  Future<Either<Failure, bool>> refreshProfileFromPanel() async {
    try {
      final pathUrl = _local.currentUser.pathUrl;
      if (pathUrl.isEmpty) {
        return const Left(BadRequestFailure(message: 'path_url خالی است'));
      }

      final user = await _userRemote.findUserByPathUrl(pathUrl);
      if (user == null) {
        return const Right(false);
      }

      // ذخیرهٔ apikey_panel برای فراخوانی‌های بعدی.
      await _local.setApiKeyPanel(user.apikeyPanel);

      final bucket = await _userRemote.fetchProfileBucket(
        apiKeyPanel: user.apikeyPanel,
      );
      if (bucket == null || bucket.profile == null) {
        return const Right(false);
      }

      // ذخیرهٔ تنظیمات فضای ابری Arvan.
      if (bucket.apiBucket != null) {
        await _local.saveArvanConfig(bucket.apiBucket!);
      }

      final profile = bucket.profile!;
      final expireDate = profile.expireDate.isNotEmpty
          ? profile.expireDate
          : _local.expireDate;

      // محاسبهٔ page_type نهایی بر اساس نقش کاربر.
      final List<String> finalPageTypes;
      if (_local.isAdmin) {
        finalPageTypes = profile.pageType;
      } else {
        final dbPageTypes = user.pageType;
        finalPageTypes = dbPageTypes
            .where((t) => profile.pageType.contains(t))
            .toList();
      }

      // ذخیره در حافظهٔ محلی.
      await _local.setUserCreatedAt(user.createdAt);
      await _local.saveUserSession(
        user.copyWith(expireDate: expireDate, pageType: finalPageTypes),
      );

      // ذخیره در جدول profiles.
      await _userRemote.updateUserPageTypes(
        documentId: user.id,
        pageTypes: finalPageTypes,
      );

      return const Right(true);
    } on AppException catch (e) {
      return Left(exceptionToFailure(e));
    } catch (e) {
      return const Left(UnknownFailure(message: 'خطای ناشناخته'));
    }
  }

  @override
  Future<Either<Failure, ProfileBucketResponse?>> fetchProfileBucket({
    required String apiKeyPanel,
  }) {
    return guardFuture(
      () => _userRemote.fetchProfileBucket(apiKeyPanel: apiKeyPanel),
    );
  }
}
