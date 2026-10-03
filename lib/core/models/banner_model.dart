import 'package:json_annotation/json_annotation.dart';

part 'banner_model.g.dart';

/// Banner model (table `banners`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class BannerModel {
  const BannerModel({
    this.id = '',
    this.profilesId = '',
    this.imageUrl = '',
    this.linkUrl = '',
    this.sortOrder = 0,
    this.isActive = 1,
  });

  final String id;
  final String profilesId;
  final String imageUrl;
  final String linkUrl;
  final int sortOrder;
  final int isActive;

  bool get isActiveBool => isActive == 1;

  BannerModel copyWith({
    String? id,
    String? profilesId,
    String? imageUrl,
    String? linkUrl,
    int? sortOrder,
    int? isActive,
  }) {
    return BannerModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      imageUrl: imageUrl ?? this.imageUrl,
      linkUrl: linkUrl ?? this.linkUrl,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
    );
  }

  factory BannerModel.fromMap(Map<String, dynamic> map) {
    return BannerModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      imageUrl: map['image_url']?.toString() ?? '',
      linkUrl: map['link_url']?.toString() ?? '',
      sortOrder: map['sort_order'] is int
          ? map['sort_order']
          : int.tryParse(map['sort_order']?.toString() ?? '0') ?? 0,
      isActive: map['is_active'] is int
          ? map['is_active']
          : int.tryParse(map['is_active']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() => _$BannerModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory BannerModel.fromJson(Map<String, dynamic> json) =>
      _$BannerModelFromJson(json);

  @override
  String toString() => 'BannerModel(id: $id, imageUrl: $imageUrl)';
}
