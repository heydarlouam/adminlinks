part of 'dashboard_bloc.dart';

/// وضعیت بلاک داشبورد.
final class DashboardState extends Equatable {
  const DashboardState({
    this.isSyncing = false,
    this.qrStatus = QrScanStatus.initial,
    this.qrData = '',
    this.qrErrorMessage,
    this.message,
  });

  /// 🔒 در حال همگام‌سازی پروفایل از پنل.
  final bool isSyncing;

  /// وضعیت اسکن QR Code.
  final QrScanStatus qrStatus;

  /// مقدار خوانده شده از QR Code.
  final String qrData;

  /// پیام خطای اسکن QR Code.
  final String? qrErrorMessage;

  /// پیام عمومی بلاک (نمایش در اسنackbar).
  final String? message;

  DashboardState copyWith({
    bool? isSyncing,
    QrScanStatus? qrStatus,
    String? qrData,
    String? qrErrorMessage,
    String? message,
  }) {
    return DashboardState(
      isSyncing: isSyncing ?? this.isSyncing,
      qrStatus: qrStatus ?? this.qrStatus,
      qrData: qrData ?? this.qrData,
      qrErrorMessage: qrErrorMessage,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    isSyncing,
    qrStatus,
    qrData,
    qrErrorMessage,
    message,
  ];
}

enum QrScanStatus { initial, scanning, success, failure }
