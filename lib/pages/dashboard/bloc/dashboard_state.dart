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
    this.batchStatus = CompressStatus.initial,
    this.batchPercent = 0,
    this.batchStage = '',
    this.batchCurrentIndex = 0,
    this.batchTotal = 0,
    this.batchCurrentFileName = '',
    this.batchFilePercent = 0,
    this.batchErrorMessage,
    this.batchResult,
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

  // ============================================================
  // 📦 حالت دسته‌ای (Batch) — خروجی ZIP
  // ============================================================

  /// وضعیت کم‌کردن حجم دسته‌ای.
  final CompressStatus batchStatus;

  /// درصد پیشرفت کلی حالت دسته‌ای (0..100).
  final int batchPercent;

  /// متن مرحله‌ی فعلی حالت دسته‌ای.
  final String batchStage;

  /// شمارهٔ فایلی که اکنون در حال پردازش است (از ۱).
  final int batchCurrentIndex;

  /// تعداد کل فایل‌های حالت دسته‌ای.
  final int batchTotal;

  /// نام فایلی که اکنون در حال پردازش است.
  final String batchCurrentFileName;

  /// درصد پیشرفتِ فایلِ فعلی (0..100).
  final int batchFilePercent;

  /// پیام خطای حالت دسته‌ای.
  final String? batchErrorMessage;

  /// نتیجهٔ نهایی حالت دسته‌ای (فایل ZIP).
  final BatchCompressResult? batchResult;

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
    CompressStatus? batchStatus,
    int? batchPercent,
    String? batchStage,
    int? batchCurrentIndex,
    int? batchTotal,
    String? batchCurrentFileName,
    int? batchFilePercent,
    String? batchErrorMessage,
    BatchCompressResult? batchResult,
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
      batchStatus: batchStatus ?? this.batchStatus,
      batchPercent: batchPercent ?? this.batchPercent,
      batchStage: batchStage ?? this.batchStage,
      batchCurrentIndex: batchCurrentIndex ?? this.batchCurrentIndex,
      batchTotal: batchTotal ?? this.batchTotal,
      batchCurrentFileName: batchCurrentFileName ?? this.batchCurrentFileName,
      batchFilePercent: batchFilePercent ?? this.batchFilePercent,
      // ⚠️ عمداً ?? this.x ندارد: null یعنی «پاک کن»
      batchErrorMessage: batchErrorMessage,
      batchResult: batchResult ?? this.batchResult,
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
    batchStatus,
    batchPercent,
    batchStage,
    batchCurrentIndex,
    batchTotal,
    batchCurrentFileName,
    batchFilePercent,
    batchErrorMessage,
    batchResult,
  ];
}

enum QrScanStatus { initial, scanning, success, failure }

/// 🗜️ وضعیت کم‌کردن حجم عکس.
enum CompressStatus { initial, processing, success, failure }
