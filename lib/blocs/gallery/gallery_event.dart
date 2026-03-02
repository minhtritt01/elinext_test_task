part of 'gallery_bloc.dart';

sealed class GalleryEvent {
  const GalleryEvent();
}

/// Fired once on startup — loads [GalleryBloc.initialCount] images.
final class GalleryStarted extends GalleryEvent {
  const GalleryStarted();
}

/// Appends a single new image to the end of the list.
final class GalleryImageAdded extends GalleryEvent {
  const GalleryImageAdded();
}

/// Clears the list and loads [GalleryBloc.initialCount] fresh images.
final class GalleryReloadRequested extends GalleryEvent {
  const GalleryReloadRequested();
}
