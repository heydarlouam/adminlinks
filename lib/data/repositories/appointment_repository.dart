import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/appointment_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/appointment_remote_data_source.dart';

/// 📅 ریپازیتوریِ نوبت‌ها.
abstract class AppointmentRepository {
  Future<Either<Failure, List<AppointmentModel>>> getAppointments({
    required String profileId,
    int offset = 0,
    int limit = 20,
  });

  Future<Either<Failure, int>> getAppointmentsCount(String profileId);

  Future<Either<Failure, Unit>> deleteAppointment(String documentId);

  Future<Either<Failure, Unit>> updateAppointmentTime({
    required String documentId,
    required String startTime,
    required String endTime,
  });

  Future<Either<Failure, Unit>> updateAppointment({
    required String documentId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
  });
}

/// 📅 پیاده‌سازیِ ریپازیتوریِ نوبت‌ها.
@LazySingleton(as: AppointmentRepository)
class AppointmentRepositoryImpl implements AppointmentRepository {
  AppointmentRepositoryImpl(this._remote);

  final AppointmentRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<AppointmentModel>>> getAppointments({
    required String profileId,
    int offset = 0,
    int limit = 20,
  }) {
    return guardFuture(
      () => _remote.getAppointments(
        profileId: profileId,
        offset: offset,
        limit: limit,
      ),
    );
  }

  @override
  Future<Either<Failure, int>> getAppointmentsCount(String profileId) {
    return guardFuture(() => _remote.getAppointmentsCount(profileId));
  }

  @override
  Future<Either<Failure, Unit>> deleteAppointment(String documentId) {
    return guardFutureUnit(() => _remote.deleteAppointment(documentId));
  }

  @override
  Future<Either<Failure, Unit>> updateAppointmentTime({
    required String documentId,
    required String startTime,
    required String endTime,
  }) {
    return guardFutureUnit(
      () => _remote.updateAppointmentTime(
        documentId: documentId,
        startTime: startTime,
        endTime: endTime,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateAppointment({
    required String documentId,
    String? userFullname,
    String? userPhone,
    String? appointmentDateOnly,
    String? appointmentTimeStart,
    String? appointmentTimeEnd,
    int? serviceDuration,
    String? status,
  }) {
    return guardFutureUnit(
      () => _remote.updateAppointment(
        documentId: documentId,
        userFullname: userFullname,
        userPhone: userPhone,
        appointmentDateOnly: appointmentDateOnly,
        appointmentTimeStart: appointmentTimeStart,
        appointmentTimeEnd: appointmentTimeEnd,
        serviceDuration: serviceDuration,
        status: status,
      ),
    );
  }
}
