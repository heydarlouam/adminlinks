import 'package:adminlinks/core/models/user_model.dart';
import 'package:adminlinks/data/datasources/local/local_storage_data_source.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/auth_repository.dart';
import 'package:adminlinks/data/repositories/user_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'profile_section_event.dart';
part 'profile_section_state.dart';

/// بلاک بخش پروفایل.
///
/// بارگذاری، به‌روزرسانی فیلدها، آپلود/حذف لوگو و خروج از حساب را مدیریت
/// می‌کند. منبع حقیقت داده‌های کاربر `UserLocalStorage` است؛ این بلاک
/// پس از هر تغییر، سشن را ذخیره و سپس از `UserLocalStorage` می‌خواند.
class ProfileSectionBloc
    extends Bloc<ProfileSectionEvent, ProfileSectionState> {
  ProfileSectionBloc() : super(const ProfileSectionState()) {
    on<ProfileSectionLoadRequested>(_onLoadRequested);
    on<ProfileSectionRefreshRequested>(_onRefreshRequested);
    on<ProfileSectionFieldUpdated>(_onFieldUpdated);
    on<ProfileSectionLogoUpdated>(_onLogoUpdated);
    on<ProfileSectionLogoutRequested>(_onLogoutRequested);
  }

  final _userRepository = getIt<UserRepository>();
  final _authRepository = getIt<AuthRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();
  final _localDataSource = getIt<LocalDataSource>();

  /// خواندن داده‌های کاربر از حافظهٔ محلی.
  ProfileSectionState _stateFromStorage() {
    final user = _userLocalStorage;
    return state.copyWith(
      isLoggedIn: user.isLoggedIn,
      documentId: user.documentId,
      userFullName: user.userFullName,
      userBrandName: user.userBrandName,
      userPhone: user.userPhone,
      userPathUrl: user.userPathUrl,
      userLogoUrl: user.userLogoUrl,
      userBio: user.userBio,
      userDomainUrl: user.userDomainUrl,
      userFont: user.userFont,
      userPageType: user.userPageType,
      userVisit: user.userVisit,
      userChangeLogoColor: user.userChangeLogoColor,
      userSaveContact: user.userSaveContact,
      userViewPhoneNumber: user.userViewPhoneNumber,
      userExpireDate: user.userExpireDate,
      userCreatedAt: user.userCreatedAt,
    );
  }

  Future<void> _onLoadRequested(
    ProfileSectionLoadRequested event,
    Emitter<ProfileSectionState> emit,
  ) async {
    emit(_stateFromStorage().copyWith(status: ProfileSectionStatus.success));
  }

  Future<void> _onRefreshRequested(
    ProfileSectionRefreshRequested event,
    Emitter<ProfileSectionState> emit,
  ) async {
    emit(state.copyWith(status: ProfileSectionStatus.loading, message: null));
    final result = await _userRepository.findUserByPathUrl(
      _userLocalStorage.userPathUrl,
    );
    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ProfileSectionStatus.failure,
            message: failure.message,
          ),
        );
      },
      (user) async {
        if (user != null) {
          await _localDataSource.saveUserSession(user);
          emit(
            _stateFromStorage().copyWith(
              status: ProfileSectionStatus.success,
              message: 'اطلاعات با موفقیت به‌روزرسانی شد',
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: ProfileSectionStatus.failure,
              message: 'کاربر یافت نشد',
            ),
          );
        }
      },
    );
  }

  Future<void> _onFieldUpdated(
    ProfileSectionFieldUpdated event,
    Emitter<ProfileSectionState> emit,
  ) async {
    emit(state.copyWith(status: ProfileSectionStatus.loading, message: null));
    final updates = _buildUpdates(event.fieldKey, event.newValue);
    final result = await _userRepository.updateUser(
      documentId: state.documentId,
      fullname: updates['fullname'] as String,
      brandName: updates['brandName'] as String,
      phone: updates['phone'] as String,
      pathUrl: updates['pathUrl'] as String,
      bio: updates['bio'] as String,
      logoUrl: updates['logoUrl'] as String,
      domainUrl: updates['domainUrl'] as String,
      font: updates['font'] as String,
      pageType: (updates['pageType'] as List).cast<String>(),
      changeLogoColor: updates['changeLogoColor'] as bool,
      saveContact: updates['saveContact'] as bool,
      viewPhoneNumber: updates['viewPhoneNumber'] as bool,
      expireDate: updates['expireDate'] as String,
    );

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ProfileSectionStatus.failure,
            message: failure.message,
          ),
        );
      },
      (_) async {
        await _localDataSource.saveUserSession(_buildUserModel(updates));
        emit(
          _stateFromStorage().copyWith(
            status: ProfileSectionStatus.success,
            message: 'اطلاعات با موفقیت به‌روزرسانی شد',
          ),
        );
      },
    );
  }

  Future<void> _onLogoUpdated(
    ProfileSectionLogoUpdated event,
    Emitter<ProfileSectionState> emit,
  ) async {
    emit(state.copyWith(status: ProfileSectionStatus.loading, message: null));
    final result = await _userRepository.updateUserLogo(
      documentId: state.documentId,
      logoUrl: event.logoUrl,
    );

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ProfileSectionStatus.failure,
            message: failure.message,
          ),
        );
      },
      (_) async {
        final user = _userLocalStorage;
        await _localDataSource.saveUserSession(
          UserModel(
            id: user.documentId,
            userId: user.userEmail,
            fullname: user.userFullName,
            brandName: user.userBrandName,
            phone: user.userPhone,
            pathUrl: user.userPathUrl,
            logoUrl: event.logoUrl,
            bio: user.userBio,
            domainUrl: user.userDomainUrl,
            fonts: user.userFont,
            pageType: user.userPageType,
            visit: user.userVisit,
            changeLogoColor: user.userChangeLogoColor,
            saveContact: user.userSaveContact,
            viewPhoneNumber: user.userViewPhoneNumber,
            expireDate: user.userExpireDate,
            createdAt: user.userCreatedAt,
          ),
        );
        emit(
          _stateFromStorage().copyWith(
            status: ProfileSectionStatus.success,
            message: event.logoUrl.isEmpty
                ? 'عکس پروفایل حذف شد'
                : 'عکس پروفایل با موفقیت به‌روزرسانی شد',
          ),
        );
      },
    );
  }

  Future<void> _onLogoutRequested(
    ProfileSectionLogoutRequested event,
    Emitter<ProfileSectionState> emit,
  ) async {
    emit(state.copyWith(status: ProfileSectionStatus.loading, message: null));
    await _authRepository.signOut();
    emit(
      state.copyWith(
        status: ProfileSectionStatus.success,
        isLoggedIn: false,
        message: null,
      ),
    );
  }

  /// ساخت Map به‌روزرسانی بر اساس فیلد تغییر یافته.
  Map<String, dynamic> _buildUpdates(String fieldKey, dynamic newValue) {
    final updates = <String, dynamic>{
      'fullname': state.userFullName,
      'brandName': state.userBrandName,
      'phone': state.userPhone,
      'pathUrl': state.userPathUrl,
      'bio': state.userBio,
      'logoUrl': state.userLogoUrl,
      'domainUrl': state.userDomainUrl,
      'font': state.userFont,
      'pageType': state.userPageType,
      'changeLogoColor': state.userChangeLogoColor,
      'saveContact': state.userSaveContact,
      'viewPhoneNumber': state.userViewPhoneNumber,
      'expireDate': state.userExpireDate,
    };

    switch (fieldKey) {
      case 'fullname':
        updates['fullname'] = newValue.toString();
        break;
      case 'brand_name':
        updates['brandName'] = newValue.toString();
        break;
      case 'phone':
        updates['phone'] = newValue.toString();
        break;
      case 'bio':
        updates['bio'] = newValue.toString();
        break;
      case 'domain_url':
        updates['domainUrl'] = newValue.toString();
        break;
      case 'font':
        updates['font'] = newValue.toString();
        break;
      case 'change_logo_color':
        updates['changeLogoColor'] = newValue == 'true';
        break;
      case 'save_contact':
        updates['saveContact'] = newValue == 'true';
        break;
      case 'view_phone_number':
        updates['viewPhoneNumber'] = newValue == 'true';
        break;
    }

    return updates;
  }

  /// ساخت UserModel از روی Map به‌روزرسانی‌ها.
  UserModel _buildUserModel(Map<String, dynamic> updates) {
    return UserModel(
      id: state.documentId,
      userId: _userLocalStorage.userEmail,
      fullname: updates['fullname'] as String,
      brandName: updates['brandName'] as String,
      phone: updates['phone'] as String,
      pathUrl: updates['pathUrl'] as String,
      logoUrl: updates['logoUrl'] as String,
      bio: updates['bio'] as String,
      domainUrl: updates['domainUrl'] as String,
      fonts: updates['font'] as String,
      pageType: (updates['pageType'] as List).cast<String>(),
      visit: state.userVisit,
      changeLogoColor: updates['changeLogoColor'] as bool,
      saveContact: updates['saveContact'] as bool,
      viewPhoneNumber: updates['viewPhoneNumber'] as bool,
      expireDate: updates['expireDate'] as String,
      createdAt: state.userCreatedAt,
    );
  }
}
