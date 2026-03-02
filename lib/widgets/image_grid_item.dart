import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/image_item.dart';

/// A single cell in the image grid.
/// Wrapped in [RepaintBoundary] so Flutter only repaints this widget
/// when its own image changes – avoiding expensive full-grid repaints.
class ImageGridItem extends StatelessWidget {
  final ImageItem item;

  const ImageGridItem({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: CachedNetworkImage(
          imageUrl: item.url,
          fit: BoxFit.cover,
          memCacheWidth: 200,
          memCacheHeight: 200,
          fadeInDuration: const Duration(milliseconds: 300),
          placeholder: (context, url) =>
              _Placeholder(color: item.placeholderColor),
          errorWidget: (context, url, error) =>
              _ErrorCell(color: item.placeholderColor),
        ),
      ),
    );
  }
}

/// Shown while the network image is loading.
class _Placeholder extends StatefulWidget {
  final Color color;
  const _Placeholder({required this.color});

  @override
  State<_Placeholder> createState() => _PlaceholderState();
}

class _PlaceholderState
    extends
        State<_Placeholder> // ignore: unused_element
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _shimmerAnim = CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (_, _) {
        final shimmerColor = Color.lerp(
          widget.color,
          widget.color.withValues(alpha: 0.4),
          _shimmerAnim.value,
        )!;
        return Container(
          color: shimmerColor,
          child: Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shown when the image fails to load.
class _ErrorCell extends StatelessWidget {
  final Color color;
  const _ErrorCell({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      child: const Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: Colors.white38,
          size: 18,
        ),
      ),
    );
  }
}
