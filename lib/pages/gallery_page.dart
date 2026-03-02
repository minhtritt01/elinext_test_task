import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/gallery/gallery_bloc.dart';
import '../models/image_item.dart';
import '../widgets/image_page_grid.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GalleryBloc()..add(const GalleryStarted()),
      child: const _GalleryView(),
    );
  }
}

// ---------------------------------------------------------------------------
// Inner view — has access to the BLoC via context
// ---------------------------------------------------------------------------

class _GalleryView extends StatefulWidget {
  const _GalleryView();

  @override
  State<_GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<_GalleryView> {
  final PageController _pageController = PageController();

  // Debounce flag for the Reload All button.
  bool _reloadDebounce = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _onReloadAll(BuildContext context) async {
    if (_reloadDebounce) return;
    _reloadDebounce = true;

    // Jump back to page 1 before clearing.
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }

    context.read<GalleryBloc>().add(const GalleryReloadRequested());

    // Small cooldown to prevent accidental double-tap.
    await Future.delayed(const Duration(milliseconds: 500));
    _reloadDebounce = false;
  }

  void _onAddImage(BuildContext context, List<List<ImageItem>> pages) {
    context.read<GalleryBloc>().add(const GalleryImageAdded());

    // If "+", caused a new page, animate there.
    if (pages.isNotEmpty && _pageController.hasClients) {
      final lastPage = pages.length - 1;
      final currentPage = _pageController.page?.round() ?? 0;
      if (lastPage > currentPage) {
        _pageController.animateToPage(
          lastPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GalleryBloc, GalleryState>(
      builder: (context, state) {
        final isReloading = state is GalleryReloading;
        final pages = state is GalleryLoaded
            ? state.pages
            : <List<ImageItem>>[];

        return Scaffold(
          backgroundColor: const Color(0xFF121212),
          appBar: _buildAppBar(context, isReloading, pages),
          body: switch (state) {
            GalleryInitial() => const SizedBox.shrink(),
            GalleryReloading() => _buildLoadingState(),
            GalleryLoaded(:final pages) when pages.isEmpty =>
              _buildEmptyState(),
            GalleryLoaded(:final pages) => _buildPageView(pages),
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-builders
  // ---------------------------------------------------------------------------

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    bool isReloading,
    List<List<ImageItem>> pages,
  ) {
    return AppBar(
      backgroundColor: const Color(0xFF1E1E1E),
      elevation: 0,
      title: const Text(
        'Image Gallery',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        _AppBarIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Add image',
          onPressed: isReloading ? null : () => _onAddImage(context, pages),
        ),
        const SizedBox(width: 4),
        _AppBarIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Reload All',
          label: 'Reload',
          isLoading: isReloading,
          onPressed: isReloading ? null : () => _onReloadAll(context),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildPageView(List<List<ImageItem>> pages) {
    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: pages.length,
          itemBuilder: (context, pageIndex) {
            final state = context.read<GalleryBloc>().state;
            if (state is! GalleryLoaded) return const SizedBox.shrink();
            return ImagePageGrid(
              key: ValueKey('page_$pageIndex'),
              items: state.pages[pageIndex],
            );
          },
        ),
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: _PageIndicator(
            pageController: _pageController,
            pageCount: pages.length,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading 140 images…',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No images yet.\nTap "+" to add one.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.5),
          fontSize: 16,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable sub-widgets (unchanged from before)
// ---------------------------------------------------------------------------

class _AppBarIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final String? label;
  final bool isLoading;

  const _AppBarIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.label,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: onPressed == null
              ? Colors.white30
              : const Color(0xFF6C63FF),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white38),
                ),
              )
            : Icon(icon, size: 20),
        label: label != null
            ? Text(
                label!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _PageIndicator extends StatefulWidget {
  final PageController pageController;
  final int pageCount;

  const _PageIndicator({required this.pageController, required this.pageCount});

  @override
  State<_PageIndicator> createState() => _PageIndicatorState();
}

class _PageIndicatorState extends State<_PageIndicator> {
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    widget.pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_onPageChanged);
    super.dispose();
  }

  void _onPageChanged() {
    final page = widget.pageController.page?.round() ?? 0;
    if (page != _currentPage && mounted) {
      setState(() => _currentPage = page);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pageCount <= 1) return const SizedBox.shrink();

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < widget.pageCount; i++) ...[
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: i == _currentPage ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: i == _currentPage
                      ? const Color(0xFF6C63FF)
                      : Colors.white30,
                ),
              ),
              if (i < widget.pageCount - 1) const SizedBox(width: 4),
            ],
            const SizedBox(width: 8),
            Text(
              '${_currentPage + 1} / ${widget.pageCount}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
