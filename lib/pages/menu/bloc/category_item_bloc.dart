import 'package:adminlinks/data/repositories/category_item_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'category_item_event.dart';
part 'category_item_state.dart';

/// بلاک مدیریت آیتم‌های یک دسته‌بندی (منو یا نمونه‌کار).
class CategoryItemBloc extends Bloc<CategoryItemEvent, CategoryItemState> {
  CategoryItemBloc({required this.categoryId})
    : super(const CategoryItemState()) {
    on<CategoryItemLoadRequested>(_onLoadRequested);
    on<CategoryItemCreated>(_onItemCreated);
    on<CategoryItemUpdated>(_onItemUpdated);
    on<CategoryItemDeleted>(_onItemDeleted);
  }

  /// شناسه‌ی دسته‌بندی والد که این صفحه برای آن آیتم می‌آورد.
  final String categoryId;

  final _repository = getIt<CategoryItemRepository>();

  Future<void> _onLoadRequested(
    CategoryItemLoadRequested event,
    Emitter<CategoryItemState> emit,
  ) async {
    emit(state.copyWith(status: CategoryItemStatus.loading));
    final items = await _repository.getCategoryItems(categoryId);
    items.fold(
      (failure) => emit(
        state.copyWith(
          status: CategoryItemStatus.failure,
          message: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          status: CategoryItemStatus.success,
          items: items.map((i) => i.toMap()).toList(),
          message: null,
        ),
      ),
    );
  }

  Future<void> _onItemCreated(
    CategoryItemCreated event,
    Emitter<CategoryItemState> emit,
  ) async {
    emit(state.copyWith(status: CategoryItemStatus.loading));
    final result = await _repository.createCategoryItem(
      profileCategoryId: categoryId,
      title: event.title,
      description: event.description,
      imageUrl: event.imageUrl,
      price: event.price,
      clickUrl: event.clickUrl,
      isActive: event.isActive,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CategoryItemStatus.failure,
          message: failure.message,
        ),
      ),
      (item) => emit(
        state.copyWith(
          status: CategoryItemStatus.success,
          items: [...state.items, item.toMap()],
          message: 'آیتم با موفقیت اضافه شد',
        ),
      ),
    );
  }

  Future<void> _onItemUpdated(
    CategoryItemUpdated event,
    Emitter<CategoryItemState> emit,
  ) async {
    emit(state.copyWith(status: CategoryItemStatus.loading));
    final result = await _repository.updateCategoryItem(
      documentId: event.documentId,
      title: event.title,
      description: event.description,
      imageUrl: event.imageUrl,
      price: event.price,
      clickUrl: event.clickUrl,
      isActive: event.isActive,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CategoryItemStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final items = List<Map<String, dynamic>>.from(state.items);
        final index = items.indexWhere((i) => i['id'] == event.documentId);
        if (index != -1) {
          items[index]['title'] = event.title;
          items[index]['description'] = event.description;
          items[index]['image_url'] = event.imageUrl;
          items[index]['price'] = event.price;
          items[index]['click_url'] = event.clickUrl;
          items[index]['is_active'] = event.isActive;
        }
        emit(
          state.copyWith(
            status: CategoryItemStatus.success,
            items: items,
            message: 'آیتم با موفقیت ویرایش شد',
          ),
        );
      },
    );
  }

  Future<void> _onItemDeleted(
    CategoryItemDeleted event,
    Emitter<CategoryItemState> emit,
  ) async {
    emit(state.copyWith(status: CategoryItemStatus.loading));
    final result = await _repository.deleteCategoryItem(event.documentId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CategoryItemStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final items = List<Map<String, dynamic>>.from(state.items);
        items.removeWhere((i) => i['id'] == event.documentId);
        emit(
          state.copyWith(
            status: CategoryItemStatus.success,
            items: items,
            message: 'آیتم با موفقیت حذف شد',
          ),
        );
      },
    );
  }
}
