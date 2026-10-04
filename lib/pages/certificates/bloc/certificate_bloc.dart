import 'package:adminlinks/data/datasources/local/arvan_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/certificate_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'certificate_event.dart';
part 'certificate_state.dart';

/// بلاک مدیریت مجوزها (certificates).
class CertificateBloc extends Bloc<CertificateEvent, CertificateState> {
  CertificateBloc() : super(const CertificateState()) {
    on<CertificatesLoadRequested>(_onLoadRequested);
    on<CertificateCreated>(_onCreated);
    on<CertificateUpdated>(_onUpdated);
    on<CertificateDeleted>(_onDeleted);
  }

  final _repository = getIt<CertificateRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();

  Future<void> _onLoadRequested(
    CertificatesLoadRequested event,
    Emitter<CertificateState> emit,
  ) async {
    final hasArvanConfig = getIt<ArvanLocalStorage>().hasConfig;
    if (!hasArvanConfig) {
      emit(
        state.copyWith(
          status: CertificateStatus.failure,
          hasArvanConfig: false,
          message: 'لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: CertificateStatus.loading, hasArvanConfig: true),
    );
    try {
      final result = await _repository.getCertificates(
        _userLocalStorage.userId,
      );
      result.fold(
        (failure) => emit(
          state.copyWith(
            status: CertificateStatus.failure,
            message: failure.message,
          ),
        ),
        (certs) => emit(
          state.copyWith(
            status: CertificateStatus.success,
            certificates: certs.map((c) => c.toMap()).toList(),
            message: null,
          ),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CertificateStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  Future<void> _onCreated(
    CertificateCreated event,
    Emitter<CertificateState> emit,
  ) async {
    emit(state.copyWith(status: CertificateStatus.loading));
    final result = await _repository.createCertificate(
      profileId: _userLocalStorage.userId,
      imageUrl: event.imageUrl,
      nameFa: event.nameFa,
      linkUrl: event.linkUrl ?? '',
      isActive: event.isActive,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CertificateStatus.failure,
          message: failure.message,
        ),
      ),
      (cert) => emit(
        state.copyWith(
          status: CertificateStatus.success,
          certificates: [cert.toMap(), ...state.certificates],
          message: 'مجوز با موفقیت اضافه شد',
        ),
      ),
    );
  }

  Future<void> _onUpdated(
    CertificateUpdated event,
    Emitter<CertificateState> emit,
  ) async {
    emit(state.copyWith(status: CertificateStatus.loading));
    final result = await _repository.updateCertificate(
      documentId: event.documentId,
      imageUrl: event.imageUrl,
      nameFa: event.nameFa,
      linkUrl: event.linkUrl,
      isActive: event.isActive,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CertificateStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final certs = List<Map<String, dynamic>>.from(state.certificates);
        final index = certs.indexWhere((c) => c['id'] == event.documentId);
        if (index != -1) {
          certs[index]['image_url'] = event.imageUrl;
          certs[index]['name_fa'] = event.nameFa;
          certs[index]['link_url'] = event.linkUrl;
          certs[index]['is_active'] = event.isActive;
        }
        emit(
          state.copyWith(
            status: CertificateStatus.success,
            certificates: certs,
            message: 'مجوز با موفقیت ویرایش شد',
          ),
        );
      },
    );
  }

  Future<void> _onDeleted(
    CertificateDeleted event,
    Emitter<CertificateState> emit,
  ) async {
    emit(state.copyWith(status: CertificateStatus.loading));
    final result = await _repository.deleteCertificate(event.documentId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CertificateStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final certs = List<Map<String, dynamic>>.from(state.certificates);
        certs.removeWhere((c) => c['id'] == event.documentId);
        emit(
          state.copyWith(
            status: CertificateStatus.success,
            certificates: certs,
            message: 'مجوز با موفقیت حذف شد',
          ),
        );
      },
    );
  }
}
