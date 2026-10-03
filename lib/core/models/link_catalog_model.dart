import 'package:json_annotation/json_annotation.dart';

part 'link_catalog_model.g.dart';

/// Link catalog model (table `categories_link`).
///
/// این جدول فقط خواندنی است و آیکون‌های آماده برای انواع لینک‌ها
/// (social / audio / video / messenger / custom / address / card) را
/// در اختیار قرار می‌دهد.
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class LinkCatalogModel {
  const LinkCatalogModel({
    this.id = '',
    this.type = '',
    this.nameFa = '',
    this.iconUrl = '',
  });

  final String id;
  final String type;
  final String nameFa;
  final String iconUrl;

  LinkCatalogModel copyWith({
    String? id,
    String? type,
    String? nameFa,
    String? iconUrl,
  }) {
    return LinkCatalogModel(
      id: id ?? this.id,
      type: type ?? this.type,
      nameFa: nameFa ?? this.nameFa,
      iconUrl: iconUrl ?? this.iconUrl,
    );
  }

  factory LinkCatalogModel.fromMap(Map<String, dynamic> map) {
    return LinkCatalogModel(
      id: map['id']?.toString() ?? '',
      type: map['type']?.toString() ?? '',
      nameFa: map['name_fa']?.toString() ?? '',
      iconUrl: map['icon_url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => _$LinkCatalogModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory LinkCatalogModel.fromJson(Map<String, dynamic> json) =>
      _$LinkCatalogModelFromJson(json);

  @override
  String toString() =>
      'LinkCatalogModel(id: $id, type: $type, nameFa: $nameFa)';
}
