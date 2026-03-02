import 'package:flutter/material.dart';

import '../models/image_item.dart';
import 'image_grid_item.dart';

/// Renders one page of the gallery as a 7×10 non-scrollable grid.
/// Physics are locked ([NeverScrollableScrollPhysics]) because scrolling
/// is handled by the parent [PageView].
class ImagePageGrid extends StatelessWidget {
  final List<ImageItem> items;

  const ImagePageGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        return ImageGridItem(
          key: ValueKey(items[index].id),
          item: items[index],
        );
      },
    );
  }
}
