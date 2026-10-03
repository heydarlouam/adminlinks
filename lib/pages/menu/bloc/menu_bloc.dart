import 'package:bloc/bloc.dart';

import 'package:adminlinks/core/models/category_item_model.dart';
import 'package:adminlinks/core/models/category_model.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/category_item_repository.dart';
import 'package:adminlinks/data/repositories/category_repository.dart';
import 'package:adminlinks/injection.dart';

import 'menu_event.dart';
import 'menu_state.dart';

/// 📋 بلاک مدیریت دسته‌بندی‌های منو.
///
/// تمام منطق غیرِ UI صفحه‌ی منو (بارگذاری، افزودن، ویرایش و حذف
/// دسته‌بندی‌ها) را در خود جای داده است. ویجت‌ها فقط رویداد ارسال
/// می‌کنند و بر اساس state رندر می‌شوند.
class MenuBloc extends Bloc<MenuEvent, MenuState> {
  MenuBloc() : super(const MenuState()) {
    on<MenuLoadRequested>(_onLoadRequested);
    on<MenuCategoryCreated>(_onCategoryCreated);
    on<MenuCategoryUpdated>(_onCategoryUpdated);
    on<MenuCategoryDeleted>(_onCategoryDeleted);
  }

  final CategoryRepository _repository = getIt<CategoryRepository>();
  final CategoryItemRepository _itemRepository =
      getIt<CategoryItemRepository>();
  final UserLocalStorage _userStorage = getIt<UserLocalStorage>();

  /// نوع دسته‌بندی‌های این صفحه. همیشه 'menu' است.
  static const String type = 'menu';

  // ============================================================
  // 📥 بارگذاری
  // ============================================================
  Future<void> _onLoadRequested(
    MenuLoadRequested event,
    Emitter<MenuState> emit,
  ) async {
    emit(state.copyWith(status: MenuStatus.loading));

    try {
      final categories = await _repository
          .getProfileCategories(profileId: _userStorage.userId, type: type)
          .then((r) => r.fold((_) => <CategoryModel>[], (c) => c));

      // 📊 بارگذاری تعداد آیتم‌های هر دسته
      final Map<String, int> counts = {};
      for (final cat in categories) {
        try {
          final items = await _itemRepository
              .getCategoryItems(cat.id)
              .then((r) => r.fold((_) => <CategoryItemModel>[], (i) => i));
          counts[cat.id] = items.length;
        } catch (_) {
          counts[cat.id] = 0;
        }
      }

      emit(
        state.copyWith(
          status: MenuStatus.success,
          categories: categories.map((c) => c.toMap()).toList(),
          itemCounts: counts,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MenuStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  // ============================================================
  // ➕ افزودن
  // ============================================================
  Future<void> _onCategoryCreated(
    MenuCategoryCreated event,
    Emitter<MenuState> emit,
  ) async {
    emit(state.copyWith(status: MenuStatus.loading));

    try {
      final result = await _repository.createProfileCategory(
        profileId: _userStorage.userId,
        nameFa: event.name,
        type: type,
        isActive: true,
      );

      await result.fold(
        (_) {
          emit(
            state.copyWith(
              status: MenuStatus.failure,
              message: 'خطا در افزودن دسته‌بندی',
            ),
          );
        },
        (cat) {
          final categories = List<Map<String, dynamic>>.from(state.categories)
            ..add(cat.toMap());
          final counts = Map<String, int>.from(state.itemCounts)..[cat.id] = 0;

          emit(
            state.copyWith(
              status: MenuStatus.success,
              categories: categories,
              itemCounts: counts,
              message: 'دسته‌بندی با موفقیت اضافه شد',
            ),
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(status: MenuStatus.failure, message: 'خطا: $e'));
    }
  }

  // ============================================================
  // ✏️ ویرایش
  // ============================================================
  Future<void> _onCategoryUpdated(
    MenuCategoryUpdated event,
    Emitter<MenuState> emit,
  ) async {
    emit(state.copyWith(status: MenuStatus.loading));

    try {
      final success = (await _repository.updateProfileCategory(
        documentId: event.documentId,
        nameFa: event.name,
        isActive: event.isActive,
      )).isRight();

      if (success) {
        final categories = List<Map<String, dynamic>>.from(state.categories);
        final index = categories.indexWhere((c) => c['id'] == event.documentId);
        if (index != -1) {
          categories[index]['name_fa'] = event.name;
          categories[index]['is_active'] = event.isActive;
        }

        emit(
          state.copyWith(
            status: MenuStatus.success,
            categories: categories,
            message: 'دسته‌بندی با موفقیت ویرایش شد',
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: MenuStatus.failure,
            message: 'خطا در ویرایش دسته‌بندی',
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(status: MenuStatus.failure, message: 'خطا: $e'));
    }
  }

  // ============================================================
  // 🗑 حذف
  // ============================================================
  Future<void> _onCategoryDeleted(
    MenuCategoryDeleted event,
    Emitter<MenuState> emit,
  ) async {
    emit(state.copyWith(status: MenuStatus.loading));

    try {
      final success = (await _repository.deleteProfileCategory(
        event.documentId,
      )).isRight();

      if (success) {
        final categories = List<Map<String, dynamic>>.from(state.categories)
          ..removeWhere((c) => c['id'] == event.documentId);
        final counts = Map<String, int>.from(state.itemCounts)
          ..remove(event.documentId);

        emit(
          state.copyWith(
            status: MenuStatus.success,
            categories: categories,
            itemCounts: counts,
            message: 'دسته‌بندی با موفقیت حذف شد',
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: MenuStatus.failure,
            message: 'خطا در حذف دسته‌بندی',
          ),
        );
      }
    } catch (e) {
      emit(state.copyWith(status: MenuStatus.failure, message: 'خطا: $e'));
    }
  }
}
