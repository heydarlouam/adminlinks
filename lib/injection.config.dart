// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import 'core/network/api_client.dart' as _i871;
import 'data/datasources/local/access_local_storage.dart' as _i36;
import 'data/datasources/local/arvan_local_storage.dart' as _i919;
import 'data/datasources/local/expiry_local_storage.dart' as _i534;
import 'data/datasources/local/local_storage_data_source.dart' as _i508;
import 'data/datasources/local/role_local_storage.dart' as _i163;
import 'data/datasources/local/user_local_storage.dart' as _i114;
import 'data/datasources/remote/appointment_remote_data_source.dart' as _i693;
import 'data/datasources/remote/arvan_remote_data_source.dart' as _i875;
import 'data/datasources/remote/auth_remote_data_source.dart' as _i386;
import 'data/datasources/remote/bank_card_remote_data_source.dart' as _i42;
import 'data/datasources/remote/banner_remote_data_source.dart' as _i186;
import 'data/datasources/remote/category_item_remote_data_source.dart' as _i872;
import 'data/datasources/remote/category_remote_data_source.dart' as _i865;
import 'data/datasources/remote/certificate_remote_data_source.dart' as _i779;
import 'data/datasources/remote/link_remote_data_source.dart' as _i362;
import 'data/datasources/remote/storage_remote_data_source.dart' as _i179;
import 'data/datasources/remote/user_remote_data_source.dart' as _i163;
import 'data/datasources/remote/working_hour_remote_data_source.dart' as _i318;
import 'data/repositories/appointment_repository.dart' as _i639;
import 'data/repositories/arvan_repository.dart' as _i995;
import 'data/repositories/auth_repository.dart' as _i593;
import 'data/repositories/bank_card_repository.dart' as _i535;
import 'data/repositories/banner_repository.dart' as _i237;
import 'data/repositories/category_item_repository.dart' as _i325;
import 'data/repositories/category_repository.dart' as _i284;
import 'data/repositories/certificate_repository.dart' as _i538;
import 'data/repositories/link_repository.dart' as _i942;
import 'data/repositories/storage_repository.dart' as _i552;
import 'data/repositories/user_repository.dart' as _i443;
import 'data/repositories/working_hours_repository.dart' as _i246;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i871.NetworkClient>(() => _i871.NetworkClient());
    gh.lazySingleton<_i919.ArvanLocalStorage>(
      () => const _i919.ArvanLocalStorage(),
    );
    gh.lazySingleton<_i163.RoleLocalStorage>(
      () => const _i163.RoleLocalStorage(),
    );
    gh.lazySingleton<_i114.UserLocalStorage>(
      () => const _i114.UserLocalStorage(),
    );
    gh.lazySingleton<_i36.AccessLocalStorage>(
      () => _i36.AccessLocalStorage(gh<_i114.UserLocalStorage>()),
    );
    gh.lazySingleton<_i534.ExpiryLocalStorage>(
      () => _i534.ExpiryLocalStorage(gh<_i114.UserLocalStorage>()),
    );
    gh.lazySingleton<_i318.WorkingHourRemoteDataSource>(
      () => _i318.WorkingHourRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i875.ArvanRemoteDataSource>(
      () => _i875.ArvanRemoteDataSourceImpl(),
    );
    gh.lazySingleton<_i693.AppointmentRemoteDataSource>(
      () => _i693.AppointmentRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i872.CategoryItemRemoteDataSource>(
      () => _i872.CategoryItemRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i865.CategoryRemoteDataSource>(
      () => _i865.CategoryRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i179.StorageRemoteDataSource>(
      () => _i179.StorageRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i42.BankCardRemoteDataSource>(
      () => _i42.BankCardRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i284.CategoryRepository>(
      () => _i284.CategoryRepositoryImpl(gh<_i865.CategoryRemoteDataSource>()),
    );
    gh.lazySingleton<_i246.WorkingHourRepository>(
      () => _i246.WorkingHourRepositoryImpl(
        gh<_i318.WorkingHourRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i508.LocalDataSource>(
      () => _i508.LocalDataSourceImpl(
        gh<_i114.UserLocalStorage>(),
        gh<_i163.RoleLocalStorage>(),
        gh<_i36.AccessLocalStorage>(),
        gh<_i919.ArvanLocalStorage>(),
        gh<_i534.ExpiryLocalStorage>(),
      ),
    );
    gh.lazySingleton<_i779.CertificateRemoteDataSource>(
      () => _i779.CertificateRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i386.AuthRemoteDataSource>(
      () => _i386.AuthRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i163.UserRemoteDataSource>(
      () => _i163.UserRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i362.LinkRemoteDataSource>(
      () => _i362.LinkRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i186.BannerRemoteDataSource>(
      () => _i186.BannerRemoteDataSourceImpl(gh<_i871.NetworkClient>()),
    );
    gh.lazySingleton<_i443.UserRepository>(
      () => _i443.UserRepositoryImpl(
        gh<_i163.UserRemoteDataSource>(),
        gh<_i508.LocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i535.BankCardRepository>(
      () => _i535.BankCardRepositoryImpl(gh<_i42.BankCardRemoteDataSource>()),
    );
    gh.lazySingleton<_i325.CategoryItemRepository>(
      () => _i325.CategoryItemRepositoryImpl(
        gh<_i872.CategoryItemRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i552.StorageRepository>(
      () => _i552.StorageRepositoryImpl(gh<_i179.StorageRemoteDataSource>()),
    );
    gh.lazySingleton<_i538.CertificateRepository>(
      () => _i538.CertificateRepositoryImpl(
        gh<_i779.CertificateRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i942.LinkRepository>(
      () => _i942.LinkRepositoryImpl(gh<_i362.LinkRemoteDataSource>()),
    );
    gh.lazySingleton<_i995.ArvanRepository>(
      () => _i995.ArvanRepositoryImpl(
        gh<_i875.ArvanRemoteDataSource>(),
        gh<_i508.LocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i639.AppointmentRepository>(
      () => _i639.AppointmentRepositoryImpl(
        gh<_i693.AppointmentRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i593.AuthRepository>(
      () => _i593.AuthRepositoryImpl(
        gh<_i386.AuthRemoteDataSource>(),
        gh<_i163.UserRemoteDataSource>(),
        gh<_i508.LocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i237.BannerRepository>(
      () => _i237.BannerRepositoryImpl(gh<_i186.BannerRemoteDataSource>()),
    );
    return this;
  }
}
