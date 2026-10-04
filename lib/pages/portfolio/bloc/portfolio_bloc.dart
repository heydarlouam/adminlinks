import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/category_item_repository.dart';
import 'package:adminlinks/data/repositories/category_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'portfolio_event.dart';
part 'portfolio_state.dart';

/// بلاک مدیریت دسته‌بندی‌های نمونه‌کار.
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc() : super(const PortfolioState()) {
    on<PortfolioLoadRequested>(_onLoadRequested);
    on<PortfolioCategoryCreated>(_onCategoryCreated);
    on<PortfolioCategoryUpdated>(_onCategoryUpdated);
    on<PortfolioCategoryDeleted>(_onCategoryDeleted);
  }

  static const String type = 'portfolio';

  final _categoryRepository = getIt<CategoryRepository>();
  final _itemRepository = getIt<CategoryItemRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();

  Future<void> _onLoadRequested(
    PortfolioLoadRequested event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));
    try {
      final categories = await _categoryRepository.getProfileCategories(
        profileId: _userLocalStorage.userId,
        type: type,
      );

      await categories.fold(
        (failure) async {
          emit(
            state.copyWith(
              status: PortfolioStatus.failure,
              message: failure.message,
            ),
          );
        },
        (cats) async {
          final Map<String, int> counts = {};
          for (final cat in cats) {
            final items = await _itemRepository.getCategoryItems(cat.id);
            counts[cat.id] = items.fold((_) => 0, (i) => i.length);
          }
          emit(
            state.copyWith(
              status: PortfolioStatus.success,
              categories: cats.map((c) => c.toMap()).toList(),
              itemCounts: counts,
              message: null,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PortfolioStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  Future<void> _onCategoryCreated(
    PortfolioCategoryCreated event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));
    final result = await _categoryRepository.createProfileCategory(
      profileId: _userLocalStorage.userId,
      nameFa: event.name,
      type: type,
      isActive: true,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PortfolioStatus.failure,
          message: failure.message,
        ),
      ),
      (cat) => emit(
        state.copyWith(
          status: PortfolioStatus.success,
          categories: [...state.categories, cat.toMap()],
          itemCounts: {...state.itemCounts, cat.id: 0},
          message: 'دسته‌بندی با موفقیت اضافه شد',
        ),
      ),
    );
  }

  Future<void> _onCategoryUpdated(
    PortfolioCategoryUpdated event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));
    final result = await _categoryRepository.updateProfileCategory(
      documentId: event.documentId,
      nameFa: event.name,
      isActive: event.isActive,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PortfolioStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final categories = List<Map<String, dynamic>>.from(state.categories);
        final index = categories.indexWhere(
          (c) => c['id'] == event.documentId,
        );
        if (index != -1) {
          categories[index]['name_fa'] = event.name;
          categories[index]['is_active'] = event.isActive;
        }
        emit(
          state.copyWith(
            status: PortfolioStatus.success,
            categories: categories,
            message: 'دسته‌بندی با موفقیت ویرایش شد',
          ),
        );
      },
    );
  }

  Future<void> _onCategoryDeleted(
    PortfolioCategoryDeleted event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(state.copyWith(status: PortfolioStatus.loading));
    final result = await _categoryRepository.deleteProfileCategory(
      event.documentId,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PortfolioStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final categories = List<Map<String, dynamic>>.from(state.categories);
        categories.removeWhere((c) => c['id'] == event.documentId);
        emit(
          state.copyWith(
            status: PortfolioStatus.success,
            categories: categories,
            message: 'دسته‌بندی با موفقیت حذف شد',
          ),
        );
      },
    );
  }
}
