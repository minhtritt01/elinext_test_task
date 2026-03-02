part of 'gallery_bloc.dart';

sealed class GalleryState {
  const GalleryState();
}

/// Initial state before any images are loaded.
final class GalleryInitial extends GalleryState {
  const GalleryInitial();
}

/// Images are available (and possibly still loading via network per-cell).
final class GalleryLoaded extends GalleryState {
  /// Full flat list of images across all pages.
  final List<ImageItem> images;

  /// Pre-computed pages (70 items each).
  final List<List<ImageItem>> pages;

  const GalleryLoaded({required this.images, required this.pages});

  GalleryLoaded copyWith({List<ImageItem>? images}) {
    final next = images ?? this.images;
    return GalleryLoaded(images: next, pages: GalleryBloc._paginate(next));
  }
}

/// Reload is in progress — list is empty while new ones are fetched.
final class GalleryReloading extends GalleryState {
  const GalleryReloading();
}
