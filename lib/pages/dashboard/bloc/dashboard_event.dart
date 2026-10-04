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
