// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// tickets
class Tickets {
  Tickets({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.fullname,
    this.phone,
    this.pathUrl,
    this.requestedType,
    this.status,
    this.message,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// fullname
  final String? fullname;
  /// phone
  final String? phone;
  /// path_url
  final String? pathUrl;
  /// requested_type
  final String? requestedType;
  /// status
  final String? status;
  /// message
  final String? message;
  /// شناسهٔ profiles
  final String? profilesId;

  factory Tickets.fromJson(Map<String, dynamic> j) => Tickets(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        fullname: j['fullname'] as String?,
        phone: j['phone'] as String?,
        pathUrl: j['path_url'] as String?,
        requestedType: j['requested_type'] as String?,
        status: j['status'] as String?,
        message: j['message'] as String?,
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'fullname': fullname,
        'phone': phone,
        'path_url': pathUrl,
        'requested_type': requestedType,
        'status': status,
        'message': message,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `tickets`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class TicketsInput {
  TicketsInput({
    this.fullname,
    this.phone,
    this.pathUrl,
    this.requestedType,
    this.status,
    this.message,
    this.profilesId,
  });

  /// fullname
  final String? fullname;
  /// phone
  final String? phone;
  /// path_url
  final String? pathUrl;
  /// requested_type
  final String? requestedType;
  /// status
  final String? status;
  /// message
  final String? message;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (fullname != null) 'fullname': fullname,
        if (phone != null) 'phone': phone,
        if (pathUrl != null) 'path_url': pathUrl,
        if (requestedType != null) 'requested_type': requestedType,
        if (status != null) 'status': status,
        if (message != null) 'message': message,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
