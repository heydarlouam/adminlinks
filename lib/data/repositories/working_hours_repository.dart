import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/working_hour_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/working_hour_remote_data_source.dart';

/// 🕐 ریپازیتوریِ ساعات کاری.
abstract class WorkingHourRepository {
  Future<Either<Failure, List<WorkingHourModel>>> getWorkingHours(
    String profileId,
  );

  Future<Either<Failure, WorkingHourModel>> createWorkingHour({
    required String profileId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    int isActive = 1,
    String lunchBreak = '',
    int breakDuration = 0,
    int slotDuration = 0,
    int slotGap = 0,
    int breakAfterSlots = 0,
  });

  Future<Either<Failure, Unit>> updateWorkingHour({
    required String documentId,
    String? startTime,
    String? endTime,
    int? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  });

  Future<Either<Failure, Unit>> deleteWorkingHour(String documentId);
}

/// 🕐 پیاده‌سازیِ ریپازیتوریِ ساعات کاری.
@LazySingleton(as: WorkingHourRepository)
class WorkingHourRepositoryImpl implements WorkingHourRepository {
  WorkingHourRepositoryImpl(this._remote);

  final WorkingHourRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<WorkingHourModel>>> getWorkingHours(
    String profileId,
  ) {
    return guardFuture(() => _remote.getWorkingHours(profileId));
  }

  @override
  Future<Either<Failure, WorkingHourModel>> createWorkingHour({
    required String profileId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    int isActive = 1,
    String lunchBreak = '',
    int breakDuration = 0,
    int slotDuration = 0,
    int slotGap = 0,
    int breakAfterSlots = 0,
  }) {
    return guardFuture(
      () => _remote.createWorkingHour(
        profileId: profileId,
        dayOfWeek: dayOfWeek,
        startTime: startTime,
        endTime: endTime,
        isActive: isActive,
        lunchBreak: lunchBreak,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateWorkingHour({
    required String documentId,
    String? startTime,
    String? endTime,
    int? isActive,
    String? lunchBreak,
    int? breakDuration,
    int? slotDuration,
    int? slotGap,
    int? breakAfterSlots,
  }) {
    return guardFutureUnit(
      () => _remote.updateWorkingHour(
        documentId: documentId,
        startTime: startTime,
        endTime: endTime,
        isActive: isActive,
        lunchBreak: lunchBreak,
        breakDuration: breakDuration,
        slotDuration: slotDuration,
        slotGap: slotGap,
        breakAfterSlots: breakAfterSlots,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteWorkingHour(String documentId) {
    return guardFutureUnit(() => _remote.deleteWorkingHour(documentId));
  }
}
