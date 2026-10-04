part of 'dashboard_bloc.dart';

/// رویدادهای بلاک داشبورد.
sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست همگام‌سازی پروفایل از پنل (منو قفل می‌شود).
final class DashboardSyncRequested extends DashboardEvent {
  const DashboardSyncRequested();
}

/// شروع اسکن QR Code.
final class DashboardQrScanStarted extends DashboardEvent {
  const DashboardQrScanStarted();
}

/// موفقیت در اسکن QR Code.
final class DashboardQrScanCompleted extends DashboardEvent {
  const DashboardQrScanCompleted(this.qrData);

  final String qrData;

  @override
  List<Object?> get props => [qrData];
}

/// شکست در اسکن QR Code.
final class DashboardQrScanFailed extends DashboardEvent {
  const DashboardQrScanFailed(this.errorMessage);

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

/// پاک کردن نتیجهٔ QR Code.
final class DashboardQrCleared extends DashboardEvent {
  const DashboardQrCleared();
}

// ============================================================
// 🗜️ رویدادهای Image Compressor
// ============================================================

/// شروع کم‌کردن حجم عکس.
final class DashboardCompressStarted extends DashboardEvent {
  const DashboardCompressStarted();
}

/// پیشرفت کم‌کردن حجم عکس (0..100).
final class DashboardCompressProgressed extends DashboardEvent {
  const DashboardCompressProgressed(this.percent, this.stage);

  final int percent;
  final String stage;

  @override
  List<Object?> get props => [percent, stage];
}

/// پایان موفق کم‌کردن حجم عکس.
final class DashboardCompressCompleted extends DashboardEvent {
  const DashboardCompressCompleted(this.result);

  final CompressedImageResult result;

  @override
  List<Object?> get props => [result];
}

/// شکست در کم‌کردن حجم عکس.
final class DashboardCompressFailed extends DashboardEvent {
  const DashboardCompressFailed(this.errorMessage);

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

/// پاک کردن نتیجهٔ Image Compressor.
final class DashboardCompressCleared extends DashboardEvent {
  const DashboardCompressCleared();
}
