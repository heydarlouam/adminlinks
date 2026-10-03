import 'package:json_annotation/json_annotation.dart';

part 'register_response.g.dart';

/// Response of the `register-user` Edge Function.
///
/// Success (HTTP 201):
/// ```json
/// { "success": true, "user_id": "uuid", "email": "a@b.c", "path_url": "x",
///   "message": "...", "email_confirmed": false }
/// ```
///
/// Error:
/// ```json
/// { "success": false, "error": "message" }
/// ```
@JsonSerializable(explicitToJson: true)
class RegisterResponse {
  const RegisterResponse({
    this.success = false,
    this.userId = '',
    this.email = '',
    this.pathUrl = '',
    this.message = '',
    this.error = '',
    this.emailConfirmed = false,
  });

  final bool success;
  final String userId;
  final String email;
  final String pathUrl;
  final String message;
  final String error;
  final bool emailConfirmed;

  factory RegisterResponse.fromMap(Map<String, dynamic> map) {
    return RegisterResponse(
      success: map['success'] == true,
      userId: map['user_id']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      pathUrl: map['path_url']?.toString() ?? '',
      message: map['message']?.toString() ?? '',
      error: map['error']?.toString() ?? '',
      emailConfirmed: map['email_confirmed'] == true,
    );
  }

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseFromJson(json);

  @override
  String toString() =>
      'RegisterResponse(success: $success, error: $error, pathUrl: $pathUrl)';
}
