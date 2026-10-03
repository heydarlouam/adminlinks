import 'package:json_annotation/json_annotation.dart';

part 'link_model.g.dart';

/// Profile link model (table `profile_links`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class LinkModel {
  const LinkModel({
    this.id = '',
    this.profilesId = '',
    this.iconUrl = '',
    this.nameFa = '',
    this.linkUrl = '',
    this.type = '',
    this.visit = 0,
  });

  final String id;
  final String profilesId;
  final String iconUrl;
  final String nameFa;
  final String linkUrl;
  final String type;
  final int visit;

  LinkModel copyWith({
    String? id,
    String? profilesId,
    String? iconUrl,
    String? nameFa,
    String? linkUrl,
    String? type,
    int? visit,
  }) {
    return LinkModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      iconUrl: iconUrl ?? this.iconUrl,
      nameFa: nameFa ?? this.nameFa,
      linkUrl: linkUrl ?? this.linkUrl,
      type: type ?? this.type,
      visit: visit ?? this.visit,
    );
  }

  factory LinkModel.fromMap(Map<String, dynamic> map) {
    return LinkModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      iconUrl: map['icon_url']?.toString() ?? '',
      nameFa: map['name_fa']?.toString() ?? '',
      linkUrl: map['link_url']?.toString() ?? '',
      type: map['type']?.toString() ?? '',
      visit: map['visit'] is int
          ? map['visit']
          : int.tryParse(map['visit']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => _$LinkModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory LinkModel.fromJson(Map<String, dynamic> json) =>
      _$LinkModelFromJson(json);

  @override
  String toString() => 'LinkModel(id: $id, nameFa: $nameFa, type: $type)';
}
