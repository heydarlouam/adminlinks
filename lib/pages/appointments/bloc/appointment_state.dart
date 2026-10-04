part of 'appointment_bloc.dart';

/// وضعیت بلاک نوبت‌ها.
final class AppointmentState extends Equatable {
  const AppointmentState({
    this.status = AppointmentStatus.initial,
    this.appointments = const [],
    this.currentPage = 0,
    this.totalDocuments = 0,
    this.hasMoreData = true,
    this.isLoadingMore = false,
    this.message,
  });

  final AppointmentStatus status;
  final List<Map<String, dynamic>> appointments;
  final int currentPage;
  final int totalDocuments;
  final bool hasMoreData;
  final bool isLoadingMore;
  final String? message;

  AppointmentState copyWith({
    AppointmentStatus? status,
    List<Map<String, dynamic>>? appointments,
    int? currentPage,
    int? totalDocuments,
    bool? hasMoreData,
    bool? isLoadingMore,
    String? message,
  }) {
    return AppointmentState(
      status: status ?? this.status,
      appointments: appointments ?? this.appointments,
      currentPage: currentPage ?? this.currentPage,
      totalDocuments: totalDocuments ?? this.totalDocuments,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    appointments,
    currentPage,
    totalDocuments,
    hasMoreData,
    isLoadingMore,
    message,
  ];
}

enum AppointmentStatus { initial, loading, success, failure }
