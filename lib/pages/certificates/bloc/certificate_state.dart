part of 'certificate_bloc.dart';

/// وضعیت بلاک مجوزها.
final class CertificateState extends Equatable {
  const CertificateState({
    this.status = CertificateStatus.initial,
    this.hasArvanConfig = false,
    this.certificates = const [],
    this.message,
  });

  final CertificateStatus status;
  final bool hasArvanConfig;
  final List<Map<String, dynamic>> certificates;
  final String? message;

  CertificateState copyWith({
    CertificateStatus? status,
    bool? hasArvanConfig,
    List<Map<String, dynamic>>? certificates,
    String? message,
  }) {
    return CertificateState(
      status: status ?? this.status,
      hasArvanConfig: hasArvanConfig ?? this.hasArvanConfig,
      certificates: certificates ?? this.certificates,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, hasArvanConfig, certificates, message];
}

enum CertificateStatus { initial, loading, success, failure }
