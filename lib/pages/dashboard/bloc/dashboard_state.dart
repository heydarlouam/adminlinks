part of 'dashboard_bloc.dart';

/// وضعیت بلاک داشبورد.
final class DashboardState extends Equatable {
  const DashboardState({
    this.isSyncing = false,
    this.qrStatus = QrScanStatus.initial,
    this.qrData = '',
    this.qrErrorMessage,
    this.message,
    this.compressStatus = CompressStatus.initial,
    this.compressPercent = 0,
    this.compressStage = '',
    this.compressErrorMessage,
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

  /// 🗜️ وضعیت کم‌کردن حجم عکس.
  final CompressStatus compressStatus;

  /// درصد پیشرفت کم‌کردن حجم (0..100).
  final int compressPercent;

  /// متن مرحله‌ی فعلی کم‌کردن حجم.
  final String compressStage;

  /// پیام خطای کم‌کردن حجم.
  final String? compressErrorMessage;

  DashboardState copyWith({
    bool? isSyncing,
    QrScanStatus? qrStatus,
    String? qrData,
    String? qrErrorMessage,
    String? message,
    CompressStatus? compressStatus,
    int? compressPercent,
    String? compressStage,
    String? compressErrorMessage,
  }) {
    return DashboardState(
      isSyncing: isSyncing ?? this.isSyncing,
      qrStatus: qrStatus ?? this.qrStatus,
      qrData: qrData ?? this.qrData,
      // ⚠️ عمداً ?? this.x ندارد: null یعنی «پاک کن»
      qrErrorMessage: qrErrorMessage,
      message: message,
      compressStatus: compressStatus ?? this.compressStatus,
      compressPercent: compressPercent ?? this.compressPercent,
      compressStage: compressStage ?? this.compressStage,
      // ⚠️ عمداً ?? this.x ندارد: null یعنی «پاک کن»
      compressErrorMessage: compressErrorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isSyncing,
    qrStatus,
    qrData,
    qrErrorMessage,
    message,
    compressStatus,
    compressPercent,
    compressStage,
    compressErrorMessage,
  ];
}

enum QrScanStatus { initial, scanning, success, failure }

/// 🗜️ وضعیت کم‌کردن حجم عکس.
enum CompressStatus { initial, processing, success, failure }
