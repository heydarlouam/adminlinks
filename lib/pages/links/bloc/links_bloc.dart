import 'package:adminlinks/core/models/link_catalog_model.dart';
import 'package:adminlinks/core/models/link_model.dart';
import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/category_repository.dart';
import 'package:adminlinks/data/repositories/link_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'links_event.dart';
part 'links_state.dart';

/// بلاک بخش لینک‌ها.
///
/// بارگذاری لینک‌های پروفایل و دسته‌بندی‌ها، ایجاد، ویرایش و حذف لینک
/// را مدیریت می‌کند.
class LinksBloc extends Bloc<LinksEvent, LinksState> {
  LinksBloc() : super(const LinksState()) {
    on<LinksLoadRequested>(_onLoadRequested);
    on<LinkCreated>(_onLinkCreated);
    on<LinkUpdated>(_onLinkUpdated);
    on<LinkDeleted>(_onLinkDeleted);
  }

  final _linkRepository = getIt<LinkRepository>();
  final _categoryRepository = getIt<CategoryRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();

  /// انواع لینک‌هایی که دسته‌بندی آن‌ها بارگذاری می‌شود.
  static const List<String> linkTypes = [
    'social',
    'audio',
    'video',
    'messenger',
    'custom',
    'address',
  ];

  Future<void> _onLoadRequested(
    LinksLoadRequested event,
    Emitter<LinksState> emit,
  ) async {
    emit(state.copyWith(status: LinksStatus.loading, message: null));

    try {
      final links = await _linkRepository
          .getProfileLinks(_userLocalStorage.userId)
          .then((r) => r.fold((_) => <LinkModel>[], (l) => l));

      final allCategories = <Map<String, dynamic>>[];
      for (final type in linkTypes) {
        final cats = await _categoryRepository
            .getCategoriesByType(type)
            .then((r) => r.fold((_) => <LinkCatalogModel>[], (c) => c));
        allCategories.addAll(cats.map((c) => c.toMap()));
      }

      emit(
        state.copyWith(
          status: LinksStatus.success,
          links: links.map((l) => l.toMap()).toList(),
          categories: allCategories,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: LinksStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  Future<void> _onLinkCreated(
    LinkCreated event,
    Emitter<LinksState> emit,
  ) async {
    emit(state.copyWith(status: LinksStatus.loading, message: null));

    final result = await _linkRepository.createProfileLink(
      profileId: event.profileId,
      iconUrl: event.iconUrl,
      nameFa: event.nameFa,
      linkUrl: event.linkUrl,
      type: event.type,
    );

    await result.fold(
      (_) async {
        emit(
          state.copyWith(
            status: LinksStatus.failure,
            message: 'خطا در افزودن لینک',
          ),
        );
      },
      (link) async {
        emit(
          state.copyWith(
            status: LinksStatus.success,
            links: [...state.links, link.toMap()],
            message: 'لینک با موفقیت اضافه شد',
          ),
        );
      },
    );
  }

  Future<void> _onLinkUpdated(
    LinkUpdated event,
    Emitter<LinksState> emit,
  ) async {
    emit(state.copyWith(status: LinksStatus.loading, message: null));

    final success = (await _linkRepository.updateProfileLink(
      documentId: event.documentId,
      nameFa: event.nameFa,
      linkUrl: event.linkUrl,
      iconUrl: event.iconUrl,
    )).isRight();

    if (success) {
      final links = List<Map<String, dynamic>>.from(state.links);
      final index = links.indexWhere((link) => link['id'] == event.documentId);
      if (index != -1) {
        links[index]['name_fa'] = event.nameFa;
        links[index]['link_url'] = event.linkUrl;
        links[index]['icon_url'] = event.iconUrl;
      }
      emit(
        state.copyWith(
          status: LinksStatus.success,
          links: links,
          message: 'لینک با موفقیت ویرایش شد',
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: LinksStatus.failure,
          message: 'خطا در ویرایش لینک',
        ),
      );
    }
  }

  Future<void> _onLinkDeleted(
    LinkDeleted event,
    Emitter<LinksState> emit,
  ) async {
    emit(state.copyWith(status: LinksStatus.loading, message: null));

    final success = (await _linkRepository.deleteProfileLink(
      event.documentId,
    )).isRight();

    if (success) {
      final links = List<Map<String, dynamic>>.from(state.links)
        ..removeWhere((link) => link['id'] == event.documentId);
      emit(
        state.copyWith(
          status: LinksStatus.success,
          links: links,
          message: 'لینک با موفقیت حذف شد',
        ),
      );
    } else {
      emit(
        state.copyWith(status: LinksStatus.failure, message: 'خطا در حذف لینک'),
      );
    }
  }
}
