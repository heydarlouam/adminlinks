// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import 'package:adminlinks/api_bucket.dart';

import 'auth.dart';
import 'http.dart';

import 'package:adminlinks/appointments.dart';
import 'package:adminlinks/bank_cards.dart';
import 'package:adminlinks/categories_link.dart';
import 'package:adminlinks/category_items.dart';
import 'package:adminlinks/profile_categories.dart';
import 'package:adminlinks/profile_links.dart';
import 'package:adminlinks/profiles.dart';
import 'package:adminlinks/seo_profiles.dart';
import 'package:adminlinks/tickets.dart';
import 'package:adminlinks/user.dart';
import 'package:adminlinks/verifications.dart';
import 'package:adminlinks/working_hours.dart';

/// نقطهٔ ورود کلاینت پروژهٔ `tmlinks`.
class TmlinksClient {
  TmlinksClient({Transport? transport}) : _t = transport ?? Transport();

  final Transport _t;

  /// ثبت‌نام، ورود و پروفایل.
  Auth get auth => Auth(_t);

  /// api_bucket
  ApiBucketApi get apiBucket => ApiBucketApi(_t);

  /// appointments
  AppointmentsApi get appointments => AppointmentsApi(_t);

  /// bank_cards
  BankCardsApi get bankCards => BankCardsApi(_t);

  /// categories_link
  CategoriesLinkApi get categoriesLink => CategoriesLinkApi(_t);

  /// category_items
  CategoryItemsApi get categoryItems => CategoryItemsApi(_t);

  /// profile_categories
  ProfileCategoriesApi get profileCategories => ProfileCategoriesApi(_t);

  /// profile_links
  ProfileLinksApi get profileLinks => ProfileLinksApi(_t);

  /// profiles
  ProfilesApi get profiles => ProfilesApi(_t);

  /// seo_profiles
  SeoProfilesApi get seoProfiles => SeoProfilesApi(_t);

  /// tickets
  TicketsApi get tickets => TicketsApi(_t);

  /// کاربران
  UserApi get user => UserApi(_t);

  /// verifications
  VerificationsApi get verifications => VerificationsApi(_t);

  /// working_hours
  WorkingHoursApi get workingHours => WorkingHoursApi(_t);
}

/// عملیات روی `api_bucket`.
class ApiBucketApi {
  ApiBucketApi(this._t);
  final Transport _t;

  /// یک صفحه از api_bucket.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<ApiBucket>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/api_bucket', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<ApiBucket>(
      (b['data'] as List).map((e) => ApiBucket.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<ApiBucket> get(String id, {String? include}) async => ApiBucket.fromJson(
      await _t.authed('GET', '/api_bucket/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<ApiBucket> create(ApiBucketInput input) async => ApiBucket.fromJson(
      await _t.authed('POST', '/api_bucket', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<ApiBucket> update(String id, ApiBucketInput input) async => ApiBucket.fromJson(
      await _t.authed('PATCH', '/api_bucket/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/api_bucket/$id');
}

/// عملیات روی `appointments`.
class AppointmentsApi {
  AppointmentsApi(this._t);
  final Transport _t;

  /// یک صفحه از appointments.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<Appointments>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/appointments', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<Appointments>(
      (b['data'] as List).map((e) => Appointments.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<Appointments> get(String id, {String? include}) async => Appointments.fromJson(
      await _t.authed('GET', '/appointments/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<Appointments> create(AppointmentsInput input) async => Appointments.fromJson(
      await _t.authed('POST', '/appointments', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<Appointments> update(String id, AppointmentsInput input) async => Appointments.fromJson(
      await _t.authed('PATCH', '/appointments/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/appointments/$id');
}

/// عملیات روی `bank_cards`.
class BankCardsApi {
  BankCardsApi(this._t);
  final Transport _t;

  /// یک صفحه از bank_cards.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<BankCards>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/bank_cards', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<BankCards>(
      (b['data'] as List).map((e) => BankCards.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<BankCards> get(String id, {String? include}) async => BankCards.fromJson(
      await _t.authed('GET', '/bank_cards/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<BankCards> create(BankCardsInput input) async => BankCards.fromJson(
      await _t.authed('POST', '/bank_cards', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<BankCards> update(String id, BankCardsInput input) async => BankCards.fromJson(
      await _t.authed('PATCH', '/bank_cards/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/bank_cards/$id');
}

/// عملیات روی `categories_link`.
class CategoriesLinkApi {
  CategoriesLinkApi(this._t);
  final Transport _t;

  /// یک صفحه از categories_link.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<CategoriesLink>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/categories_link', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<CategoriesLink>(
      (b['data'] as List).map((e) => CategoriesLink.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<CategoriesLink> get(String id, {String? include}) async => CategoriesLink.fromJson(
      await _t.authed('GET', '/categories_link/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<CategoriesLink> create(CategoriesLinkInput input) async => CategoriesLink.fromJson(
      await _t.authed('POST', '/categories_link', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<CategoriesLink> update(String id, CategoriesLinkInput input) async => CategoriesLink.fromJson(
      await _t.authed('PATCH', '/categories_link/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/categories_link/$id');
}

/// عملیات روی `category_items`.
class CategoryItemsApi {
  CategoryItemsApi(this._t);
  final Transport _t;

  /// یک صفحه از category_items.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<CategoryItems>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/category_items', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<CategoryItems>(
      (b['data'] as List).map((e) => CategoryItems.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<CategoryItems> get(String id, {String? include}) async => CategoryItems.fromJson(
      await _t.authed('GET', '/category_items/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<CategoryItems> create(CategoryItemsInput input) async => CategoryItems.fromJson(
      await _t.authed('POST', '/category_items', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<CategoryItems> update(String id, CategoryItemsInput input) async => CategoryItems.fromJson(
      await _t.authed('PATCH', '/category_items/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/category_items/$id');
}

/// عملیات روی `profile_categories`.
class ProfileCategoriesApi {
  ProfileCategoriesApi(this._t);
  final Transport _t;

  /// یک صفحه از profile_categories.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<ProfileCategories>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/profile_categories', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<ProfileCategories>(
      (b['data'] as List).map((e) => ProfileCategories.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<ProfileCategories> get(String id, {String? include}) async => ProfileCategories.fromJson(
      await _t.authed('GET', '/profile_categories/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<ProfileCategories> create(ProfileCategoriesInput input) async => ProfileCategories.fromJson(
      await _t.authed('POST', '/profile_categories', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<ProfileCategories> update(String id, ProfileCategoriesInput input) async => ProfileCategories.fromJson(
      await _t.authed('PATCH', '/profile_categories/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/profile_categories/$id');
}

/// عملیات روی `profile_links`.
class ProfileLinksApi {
  ProfileLinksApi(this._t);
  final Transport _t;

  /// یک صفحه از profile_links.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<ProfileLinks>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/profile_links', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<ProfileLinks>(
      (b['data'] as List).map((e) => ProfileLinks.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<ProfileLinks> get(String id, {String? include}) async => ProfileLinks.fromJson(
      await _t.authed('GET', '/profile_links/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<ProfileLinks> create(ProfileLinksInput input) async => ProfileLinks.fromJson(
      await _t.authed('POST', '/profile_links', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<ProfileLinks> update(String id, ProfileLinksInput input) async => ProfileLinks.fromJson(
      await _t.authed('PATCH', '/profile_links/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/profile_links/$id');
}

/// عملیات روی `profiles`.
class ProfilesApi {
  ProfilesApi(this._t);
  final Transport _t;

  /// یک صفحه از profiles.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<Profiles>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/profiles', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<Profiles>(
      (b['data'] as List).map((e) => Profiles.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<Profiles> get(String id, {String? include}) async => Profiles.fromJson(
      await _t.authed('GET', '/profiles/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<Profiles> create(ProfilesInput input) async => Profiles.fromJson(
      await _t.authed('POST', '/profiles', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<Profiles> update(String id, ProfilesInput input) async => Profiles.fromJson(
      await _t.authed('PATCH', '/profiles/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/profiles/$id');
}

/// عملیات روی `seo_profiles`.
class SeoProfilesApi {
  SeoProfilesApi(this._t);
  final Transport _t;

  /// یک صفحه از seo_profiles.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<SeoProfiles>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/seo_profiles', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<SeoProfiles>(
      (b['data'] as List).map((e) => SeoProfiles.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<SeoProfiles> get(String id, {String? include}) async => SeoProfiles.fromJson(
      await _t.authed('GET', '/seo_profiles/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<SeoProfiles> create(SeoProfilesInput input) async => SeoProfiles.fromJson(
      await _t.authed('POST', '/seo_profiles', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<SeoProfiles> update(String id, SeoProfilesInput input) async => SeoProfiles.fromJson(
      await _t.authed('PATCH', '/seo_profiles/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/seo_profiles/$id');
}

/// عملیات روی `tickets`.
class TicketsApi {
  TicketsApi(this._t);
  final Transport _t;

  /// یک صفحه از tickets.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<Tickets>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/tickets', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<Tickets>(
      (b['data'] as List).map((e) => Tickets.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<Tickets> get(String id, {String? include}) async => Tickets.fromJson(
      await _t.authed('GET', '/tickets/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<Tickets> create(TicketsInput input) async => Tickets.fromJson(
      await _t.authed('POST', '/tickets', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<Tickets> update(String id, TicketsInput input) async => Tickets.fromJson(
      await _t.authed('PATCH', '/tickets/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/tickets/$id');
}

/// عملیات روی `user`.
class UserApi {
  UserApi(this._t);
  final Transport _t;

  /// یک صفحه از user.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<User>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/user', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<User>(
      (b['data'] as List).map((e) => User.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<User> get(String id, {String? include}) async => User.fromJson(
      await _t.authed('GET', '/user/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  // ساخت کاربر از این مسیر ممکن نیست — از auth.signup یا auth.verifyOtp استفاده کنید.

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<User> update(String id, UserInput input) async => User.fromJson(
      await _t.authed('PATCH', '/user/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/user/$id');
}

/// عملیات روی `verifications`.
class VerificationsApi {
  VerificationsApi(this._t);
  final Transport _t;

  /// یک صفحه از verifications.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<Verifications>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/verifications', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<Verifications>(
      (b['data'] as List).map((e) => Verifications.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<Verifications> get(String id, {String? include}) async => Verifications.fromJson(
      await _t.authed('GET', '/verifications/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<Verifications> create(VerificationsInput input) async => Verifications.fromJson(
      await _t.authed('POST', '/verifications', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<Verifications> update(String id, VerificationsInput input) async => Verifications.fromJson(
      await _t.authed('PATCH', '/verifications/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/verifications/$id');
}

/// عملیات روی `working_hours`.
class WorkingHoursApi {
  WorkingHoursApi(this._t);
  final Transport _t;

  /// یک صفحه از working_hours.
  ///
  /// [filter] کلیدهایش نام فیلد است، یا `نام[عملگر]` با عملگرهای
  /// eq, ne, gt, gte, lt, lte, like, in — مثال: {'price[gt]': '1000'}.
  /// [sort] نام فیلد است و با `-` نزولی می‌شود. [include] روابط را همراه می‌آورد.
  Future<Page<WorkingHours>> list({
    int? limit,
    String? cursor,
    String? sort,
    String? include,
    Map<String, String>? filter,
  }) async {
    final q = <String, String>{
      if (limit != null) 'limit': '$limit',
      if (cursor != null) 'cursor': cursor,
      if (sort != null) 'sort': sort,
      if (include != null) 'include': include,
    };
    filter?.forEach((k, v) => q['filter[$k]'] = v);
    final b = await _t.authed('GET', '/working_hours', query: q) as Map<String, dynamic>;
    final pg = (b['pagination'] as Map<String, dynamic>?) ?? const {};
    return Page<WorkingHours>(
      (b['data'] as List).map((e) => WorkingHours.fromJson(e as Map<String, dynamic>)).toList(),
      (pg['limit'] as int?) ?? 0,
      pg['nextCursor'] as String?,
    );
  }

  /// یک رکورد با شناسه.
  Future<WorkingHours> get(String id, {String? include}) async => WorkingHours.fromJson(
      await _t.authed('GET', '/working_hours/$id',
              query: include == null ? null : {'include': include})
          as Map<String, dynamic>);

  /// ساخت رکورد تازه.
  Future<WorkingHours> create(WorkingHoursInput input) async => WorkingHours.fromJson(
      await _t.authed('POST', '/working_hours', body: input.toJson()) as Map<String, dynamic>);

  /// ویرایش جزئی — فقط فیلدهایی که در [input] مقدار دارند فرستاده می‌شوند.
  Future<WorkingHours> update(String id, WorkingHoursInput input) async => WorkingHours.fromJson(
      await _t.authed('PATCH', '/working_hours/$id', body: input.toJson()) as Map<String, dynamic>);

  /// حذف رکورد.
  Future<void> delete(String id) => _t.authed('DELETE', '/working_hours/$id');
}
