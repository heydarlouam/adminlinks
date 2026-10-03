import 'package:json_annotation/json_annotation.dart';

part 'certificate_model.g.dart';

/// Certificate model (table `certificates`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class CertificateModel {
  const CertificateModel({
    this.id = '',
    this.profilesId = '',
    this.imageUrl = '',
    this.nameFa = '',
    this.linkUrl = '',
    this.isActive = 1,
  });

  final String id;
  final String profilesId;
  final String imageUrl;
  final String nameFa;
  final String linkUrl;
  final int isActive;

  bool get isActiveBool => isActive == 1;

  CertificateModel copyWith({
    String? id,
    String? profilesId,
    String? imageUrl,
    String? nameFa,
    String? linkUrl,
    int? isActive,
  }) {
    return CertificateModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      imageUrl: imageUrl ?? this.imageUrl,
      nameFa: nameFa ?? this.nameFa,
      linkUrl: linkUrl ?? this.linkUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  factory CertificateModel.fromMap(Map<String, dynamic> map) {
    return CertificateModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      imageUrl: map['image_url']?.toString() ?? '',
      nameFa: map['name_fa']?.toString() ?? '',
      linkUrl: map['link_url']?.toString() ?? '',
      isActive: map['is_active'] is int
          ? map['is_active']
          : int.tryParse(map['is_active']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() => _$CertificateModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory CertificateModel.fromJson(Map<String, dynamic> json) =>
      _$CertificateModelFromJson(json);

  @override
  String toString() => 'CertificateModel(id: $id, nameFa: $nameFa)';
}
