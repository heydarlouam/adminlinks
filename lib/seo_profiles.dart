// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// seo_profiles
class SeoProfiles {
  SeoProfiles({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.displayname,
    this.brandname,
    this.jobtitle,
    this.description,
    this.location,
    this.profileurl,
    this.seotitle,
    this.seodescription,
    this.canonicalurl,
    this.alternatenames,
    this.searchterms,
    this.knowsabout,
    this.launchericon,
    this.splashlogolight,
    this.splashlogodark,
    this.pwaenabled,
    this.googleVerificationUrl,
    this.robotsUrl,
    this.sitemapUrl,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// displayName
  final String? displayname;
  /// brandName
  final String? brandname;
  /// jobTitle
  final String? jobtitle;
  /// description
  final String? description;
  /// location
  final String? location;
  /// profileUrl
  final String? profileurl;
  /// seoTitle
  final String? seotitle;
  /// seoDescription
  final String? seodescription;
  /// canonicalUrl
  final String? canonicalurl;
  /// alternateNames
  final String? alternatenames;
  /// searchTerms
  final String? searchterms;
  /// knowsAbout
  final String? knowsabout;
  /// launcherIcon
  final String? launchericon;
  /// splashLogoLight
  final String? splashlogolight;
  /// splashLogoDark
  final String? splashlogodark;
  /// pwaEnabled
  final bool? pwaenabled;
  /// google_verification_url
  final String? googleVerificationUrl;
  /// robots_url
  final String? robotsUrl;
  /// sitemap_url
  final String? sitemapUrl;
  /// شناسهٔ profiles
  final String? profilesId;

  factory SeoProfiles.fromJson(Map<String, dynamic> j) => SeoProfiles(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        displayname: j['displayname'] as String?,
        brandname: j['brandname'] as String?,
        jobtitle: j['jobtitle'] as String?,
        description: j['description'] as String?,
        location: j['location'] as String?,
        profileurl: j['profileurl'] as String?,
        seotitle: j['seotitle'] as String?,
        seodescription: j['seodescription'] as String?,
        canonicalurl: j['canonicalurl'] as String?,
        alternatenames: j['alternatenames'] as String?,
        searchterms: j['searchterms'] as String?,
        knowsabout: j['knowsabout'] as String?,
        launchericon: j['launchericon'] as String?,
        splashlogolight: j['splashlogolight'] as String?,
        splashlogodark: j['splashlogodark'] as String?,
        pwaenabled: j['pwaenabled'] as bool?,
        googleVerificationUrl: j['google_verification_url'] as String?,
        robotsUrl: j['robots_url'] as String?,
        sitemapUrl: j['sitemap_url'] as String?,
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'displayname': displayname,
        'brandname': brandname,
        'jobtitle': jobtitle,
        'description': description,
        'location': location,
        'profileurl': profileurl,
        'seotitle': seotitle,
        'seodescription': seodescription,
        'canonicalurl': canonicalurl,
        'alternatenames': alternatenames,
        'searchterms': searchterms,
        'knowsabout': knowsabout,
        'launchericon': launchericon,
        'splashlogolight': splashlogolight,
        'splashlogodark': splashlogodark,
        'pwaenabled': pwaenabled,
        'google_verification_url': googleVerificationUrl,
        'robots_url': robotsUrl,
        'sitemap_url': sitemapUrl,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `seo_profiles`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class SeoProfilesInput {
  SeoProfilesInput({
    this.displayname,
    this.brandname,
    this.jobtitle,
    this.description,
    this.location,
    this.profileurl,
    this.seotitle,
    this.seodescription,
    this.canonicalurl,
    this.alternatenames,
    this.searchterms,
    this.knowsabout,
    this.launchericon,
    this.splashlogolight,
    this.splashlogodark,
    this.pwaenabled,
    this.googleVerificationUrl,
    this.robotsUrl,
    this.sitemapUrl,
    this.profilesId,
  });

  /// displayName
  final String? displayname;
  /// brandName
  final String? brandname;
  /// jobTitle
  final String? jobtitle;
  /// description
  final String? description;
  /// location
  final String? location;
  /// profileUrl
  final String? profileurl;
  /// seoTitle
  final String? seotitle;
  /// seoDescription
  final String? seodescription;
  /// canonicalUrl
  final String? canonicalurl;
  /// alternateNames
  final String? alternatenames;
  /// searchTerms
  final String? searchterms;
  /// knowsAbout
  final String? knowsabout;
  /// launcherIcon
  final String? launchericon;
  /// splashLogoLight
  final String? splashlogolight;
  /// splashLogoDark
  final String? splashlogodark;
  /// pwaEnabled
  final bool? pwaenabled;
  /// google_verification_url
  final String? googleVerificationUrl;
  /// robots_url
  final String? robotsUrl;
  /// sitemap_url
  final String? sitemapUrl;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (displayname != null) 'displayname': displayname,
        if (brandname != null) 'brandname': brandname,
        if (jobtitle != null) 'jobtitle': jobtitle,
        if (description != null) 'description': description,
        if (location != null) 'location': location,
        if (profileurl != null) 'profileurl': profileurl,
        if (seotitle != null) 'seotitle': seotitle,
        if (seodescription != null) 'seodescription': seodescription,
        if (canonicalurl != null) 'canonicalurl': canonicalurl,
        if (alternatenames != null) 'alternatenames': alternatenames,
        if (searchterms != null) 'searchterms': searchterms,
        if (knowsabout != null) 'knowsabout': knowsabout,
        if (launchericon != null) 'launchericon': launchericon,
        if (splashlogolight != null) 'splashlogolight': splashlogolight,
        if (splashlogodark != null) 'splashlogodark': splashlogodark,
        if (pwaenabled != null) 'pwaenabled': pwaenabled,
        if (googleVerificationUrl != null) 'google_verification_url': googleVerificationUrl,
        if (robotsUrl != null) 'robots_url': robotsUrl,
        if (sitemapUrl != null) 'sitemap_url': sitemapUrl,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
