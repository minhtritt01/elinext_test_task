import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/image_item.dart';
import '../../services/image_service.dart';

part 'gallery_event.dart';
part 'gallery_state.dart';

class GalleryBloc extends Bloc<GalleryEvent, GalleryState> {
  static const int pageSize = 70; // 7 columns × 10 rows
  static const int initialCount = 140;

  GalleryBloc() : super(const GalleryInitial()) {
    on<GalleryStarted>(_onStarted);
    on<GalleryImageAdded>(_onImageAdded);
    on<GalleryReloadRequested>(_onReloadRequested);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Splits a flat list into pages of [pageSize] items.
  static List<List<ImageItem>> _paginate(List<ImageItem> items) {
    final pages = <List<ImageItem>>[];
    for (int i = 0; i < items.length; i += pageSize) {
      final end = (i + pageSize < items.length) ? i + pageSize : items.length;
      pages.add(items.sublist(i, end));
    }
    return pages;
  }

  // ---------------------------------------------------------------------------
  // Handlers
  // ---------------------------------------------------------------------------

  void _onStarted(GalleryStarted event, Emitter<GalleryState> emit) {
    final images = ImageService.generateItems(initialCount);
    emit(GalleryLoaded(images: images, pages: _paginate(images)));
  }

  void _onImageAdded(GalleryImageAdded event, Emitter<GalleryState> emit) {
    if (state is! GalleryLoaded) return;
    final current = state as GalleryLoaded;
    final next = [...current.images, ImageService.generateItem()];
    emit(GalleryLoaded(images: next, pages: _paginate(next)));
  }

  Future<void> _onReloadRequested(
    GalleryReloadRequested event,
    Emitter<GalleryState> emit,
  ) async {
    // Guard against re-entrant reloads.
    if (state is GalleryReloading) return;

    emit(const GalleryReloading());

    // Yield to the event loop so the loading state is painted first.
    await Future.delayed(const Duration(milliseconds: 50));

    final images = ImageService.generateItems(initialCount);
    emit(GalleryLoaded(images: images, pages: _paginate(images)));
  }
}
