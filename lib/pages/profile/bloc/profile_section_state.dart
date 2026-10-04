part of 'profile_section_bloc.dart';

/// وضعیت بلاک بخش پروفایل.
final class ProfileSectionState extends Equatable {
  const ProfileSectionState({
    this.status = ProfileSectionStatus.initial,
    this.isLoggedIn = false,
    this.documentId = '',
    this.userFullName = '',
    this.userBrandName = '',
    this.userPhone = '',
    this.userPathUrl = '',
    this.userLogoUrl = '',
    this.userBio = '',
    this.userDomainUrl = '',
    this.userFont = 'vazir',
    this.userPageType = const [],
    this.userVisit = 0,
    this.userChangeLogoColor = false,
    this.userSaveContact = false,
    this.userViewPhoneNumber = false,
    this.userExpireDate = '',
    this.userCreatedAt = '',
    this.message,
  });

  final ProfileSectionStatus status;
  final bool isLoggedIn;
  final String documentId;
  final String userFullName;
  final String userBrandName;
  final String userPhone;
  final String userPathUrl;
  final String userLogoUrl;
  final String userBio;
  final String userDomainUrl;
  final String userFont;
  final List<String> userPageType;
  final int userVisit;
  final bool userChangeLogoColor;
  final bool userSaveContact;
  final bool userViewPhoneNumber;
  final String userExpireDate;
  final String userCreatedAt;
  final String? message;

  ProfileSectionState copyWith({
    ProfileSectionStatus? status,
    bool? isLoggedIn,
    String? documentId,
    String? userFullName,
    String? userBrandName,
    String? userPhone,
    String? userPathUrl,
    String? userLogoUrl,
    String? userBio,
    String? userDomainUrl,
    String? userFont,
    List<String>? userPageType,
    int? userVisit,
    bool? userChangeLogoColor,
    bool? userSaveContact,
    bool? userViewPhoneNumber,
    String? userExpireDate,
    String? userCreatedAt,
    String? message,
  }) {
    return ProfileSectionState(
      status: status ?? this.status,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      documentId: documentId ?? this.documentId,
      userFullName: userFullName ?? this.userFullName,
      userBrandName: userBrandName ?? this.userBrandName,
      userPhone: userPhone ?? this.userPhone,
      userPathUrl: userPathUrl ?? this.userPathUrl,
      userLogoUrl: userLogoUrl ?? this.userLogoUrl,
      userBio: userBio ?? this.userBio,
      userDomainUrl: userDomainUrl ?? this.userDomainUrl,
      userFont: userFont ?? this.userFont,
      userPageType: userPageType ?? this.userPageType,
      userVisit: userVisit ?? this.userVisit,
      userChangeLogoColor: userChangeLogoColor ?? this.userChangeLogoColor,
      userSaveContact: userSaveContact ?? this.userSaveContact,
      userViewPhoneNumber: userViewPhoneNumber ?? this.userViewPhoneNumber,
      userExpireDate: userExpireDate ?? this.userExpireDate,
      userCreatedAt: userCreatedAt ?? this.userCreatedAt,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isLoggedIn,
    documentId,
    userFullName,
    userBrandName,
    userPhone,
    userPathUrl,
    userLogoUrl,
    userBio,
    userDomainUrl,
    userFont,
    userPageType,
    userVisit,
    userChangeLogoColor,
    userSaveContact,
    userViewPhoneNumber,
    userExpireDate,
    userCreatedAt,
    message,
  ];
}

enum ProfileSectionStatus { initial, loading, success, failure }
