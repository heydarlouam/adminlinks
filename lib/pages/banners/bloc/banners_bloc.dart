import 'package:bloc/bloc.dart';

import 'package:adminlinks/core/models/banner_model.dart';
import 'package:adminlinks/data/datasources/local/arvan_local_storage.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/banner_repository.dart';
import 'package:adminlinks/injection.dart';

import 'banners_event.dart';
import 'banners_state.dart';

/// 📋 بلاک مدیریت بنرها.
///
/// تمام منطق غیرِ UI صفحه‌ی بنرها (بارگذاری، افزودن، ویرایش، حذف و
/// مرتب‌سازی) را در خود جای داده است. ویجت‌ها فقط رویداد ارسال می‌کنند
/// و بر اساس state رندر می‌شوند.
class BannersBloc extends Bloc<BannersEvent, BannersState> {
  BannersBloc() : super(const BannersState()) {
    on<BannersLoadRequested>(_onLoadRequested);
    on<BannerCreated>(_onBannerCreated);
    on<BannerUpdated>(_onBannerUpdated);
    on<BannerDeleted>(_onBannerDeleted);
    on<BannersReordered>(_onBannersReordered);
  }

  final BannerRepository _repository = getIt<BannerRepository>();
  final UserLocalStorage _userStorage = getIt<UserLocalStorage>();

  // ============================================================
  // 📥 بارگذاری
  // ============================================================
  Future<void> _onLoadRequested(
    BannersLoadRequested event,
    Emitter<BannersState> emit,
  ) async {
    emit(state.copyWith(status: BannersStatus.loading));

    try {
      final hasArvan = _checkArvanConfig();
      if (!hasArvan) {
        emit(
          state.copyWith(
            status: BannersStatus.failure,
            hasArvanConfig: false,
            message: 'لطفاً ابتدا تنظیمات Arvan را در پروفایل وارد کنید',
          ),
        );
        return;
      }

      final banners = await _repository
          .getBanners(_userStorage.userId)
          .then((r) => r.fold((_) => <BannerModel>[], (b) => b));

      emit(
        state.copyWith(
          status: BannersStatus.success,
          hasArvanConfig: true,
          banners: banners.map((b) => b.toMap()).toList(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: BannersStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  // ============================================================
  // ➕ افزودن
  // ============================================================
  Future<void> _onBannerCreated(
    BannerCreated event,
    Emitter<BannersState> emit,
  ) async {
    emit(state.copyWith(status: BannersStatus.loading));

    try {
      final sortOrder = _calculateSortOrder(event.sortOrderInput);

      final isDuplicate = state.banners.any(
        (b) => (b['sort_order'] ?? 0) == sortOrder,
      );

      if (isDuplicate) {
        await _shiftSortOrders(fromOrder: sortOrder, emit: emit);
      }

      final result = await _repository.createBanner(
        profileId: _userStorage.userId,
        imageUrl: event.imageUrl,
        linkUrl: event.linkUrl ?? '',
        sortOrder: sortOrder,
        isActive: event.isActive,
      );

      await result.fold(
        (failure) async {
          emit(
            state.copyWith(
              status: BannersStatus.failure,
              message: 'خطا در افزودن بنر',
            ),
          );
        },
        (_) async {
          await _reload(emit);
          emit(
            state.copyWith(
              status: BannersStatus.success,
              message: isDuplicate
                  ? 'بنر اضافه شد و ترتیب‌ها به‌روزرسانی شد'
                  : 'بنر با موفقیت اضافه شد',
            ),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(status: BannersStatus.failure, message: 'خطا: $e'));
    }
  }

  // ============================================================
  // ✏️ ویرایش
  // ============================================================
  Future<void> _onBannerUpdated(
    BannerUpdated event,
    Emitter<BannersState> emit,
  ) async {
    emit(state.copyWith(status: BannersStatus.loading));

    try {
      final sortOrder = _calculateSortOrder(event.sortOrderInput);

      final isDuplicate = state.banners.any(
        (b) =>
            b['id'] != event.documentId && (b['sort_order'] ?? 0) == sortOrder,
      );

      if (isDuplicate) {
        await _shiftSortOrders(
          fromOrder: sortOrder,
          excludeBannerId: event.documentId,
          emit: emit,
        );
      }

      final success = (await _repository.updateBanner(
        documentId: event.documentId,
        imageUrl: event.imageUrl,
        linkUrl: event.linkUrl,
        sortOrder: sortOrder,
        isActive: event.isActive,
      )).isRight();

      if (success) {
        await _reload(emit);
        emit(
          state.copyWith(
            status: BannersStatus.success,
            message: isDuplicate
                ? 'بنر ویرایش شد و ترتیب‌ها به‌روزرسانی شد'
                : 'بنر با موفقیت ویرایش شد',
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: BannersStatus.failure,
            message: 'خطا در ویرایش بنر',
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(status: BannersStatus.failure, message: 'خطا: $e'));
    }
  }

  // ============================================================
  // 🗑 حذف
  // ============================================================
  Future<void> _onBannerDeleted(
    BannerDeleted event,
    Emitter<BannersState> emit,
  ) async {
    emit(state.copyWith(status: BannersStatus.loading));

    try {
      final success = (await _repository.deleteBanner(
        event.documentId,
      )).isRight();

      if (success) {
        emit(
          state.copyWith(
            status: BannersStatus.success,
            banners: state.banners
                .where((b) => b['id'] != event.documentId)
                .toList(),
            message: 'بنر با موفقیت حذف شد',
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: BannersStatus.failure,
            message: 'خطا در حذف بنر',
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(status: BannersStatus.failure, message: 'خطا: $e'));
    }
  }

  // ============================================================
  // 🔀 جابجایی ترتیب
  // ============================================================
  Future<void> _onBannersReordered(
    BannersReordered event,
    Emitter<BannersState> emit,
  ) async {
    final sorted = List<Map<String, dynamic>>.from(state.banners)
      ..sort((a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0));

    var newIndex = event.newIndex;
    if (newIndex > event.oldIndex) newIndex -= 1;

    final moved = sorted.removeAt(event.oldIndex);
    sorted.insert(newIndex, moved);

    for (var i = 0; i < sorted.length; i++) {
      sorted[i]['sort_order'] = i + 1;
    }

    emit(state.copyWith(banners: List.from(sorted)));

    try {
      for (var i = 0; i < sorted.length; i++) {
        final banner = sorted[i];
        await _repository.updateBanner(
          documentId: banner['id'].toString(),
          imageUrl: banner['image_url']?.toString() ?? '',
          linkUrl: banner['link_url'].toString(),
          sortOrder: i + 1,
          isActive: (banner['is_active'] ?? 1) as int,
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: BannersStatus.failure,
          message: 'خطا در ذخیره ترتیب',
        ),
      );
      await _reload(emit);
    }
  }

  // ============================================================
  // 🧰 متدهای کمکی
  // ============================================================

  bool _checkArvanConfig() {
    try {
      return getIt<ArvanLocalStorage>().hasConfig;
    } catch (e) {
      return false;
    }
  }

  /// بارگذاری مجدد بنرها بدون تغییر پیام خطا.
  Future<void> _reload(Emitter<BannersState> emit) async {
    final banners = await _repository
        .getBanners(_userStorage.userId)
        .then((r) => r.fold((_) => <BannerModel>[], (b) => b));
    emit(
      state.copyWith(
        status: BannersStatus.success,
        banners: banners.map((b) => b.toMap()).toList(),
      ),
    );
  }

  int _calculateSortOrder(String? inputSortOrder) {
    if (inputSortOrder == null || inputSortOrder.trim().isEmpty) {
      if (state.banners.isEmpty) return 1;

      final maxOrder = state.banners
          .map((b) => (b['sort_order'] ?? 0) as int)
          .fold<int>(0, (prev, curr) => curr > prev ? curr : prev);

      return maxOrder + 1;
    }

    final parsed = int.tryParse(inputSortOrder.trim());
    if (parsed == null || parsed < 1) return 1;

    return parsed;
  }

  /// شیفت دادن sort_order بنرهایی که از [fromOrder] بزرگتر یا مساوی هستند.
  Future<void> _shiftSortOrders({
    required int fromOrder,
    String? excludeBannerId,
    required Emitter<BannersState> emit,
  }) async {
    final toShift =
        state.banners
            .where(
              (b) =>
                  (b['sort_order'] ?? 0) >= fromOrder &&
                  b['id'] != excludeBannerId,
            )
            .toList()
          ..sort(
            (a, b) => (a['sort_order'] ?? 0).compareTo(b['sort_order'] ?? 0),
          );

    for (final banner in toShift) {
      final newOrder = ((banner['sort_order'] ?? 0) as int) + 1;
      banner['sort_order'] = newOrder;

      await _repository.updateBanner(
        documentId: banner['id'].toString(),
        imageUrl: banner['image_url']?.toString() ?? '',
        linkUrl: banner['link_url'].toString(),
        sortOrder: newOrder,
        isActive: (banner['is_active'] ?? 1) as int,
      );
    }
  }
}
