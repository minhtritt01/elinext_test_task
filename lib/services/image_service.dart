import 'dart:math';

import 'package:flutter/material.dart';

import '../models/image_item.dart';

class ImageService {
  static const String _baseUrl = 'https://picsum.photos/200/200';
  static int _counter = 0;

  static final _random = Random();
  static final _placeholderColors = [
    const Color(0xFF2D2D2D),
    const Color(0xFF1A1A2E),
    const Color(0xFF16213E),
    const Color(0xFF0F3460),
    const Color(0xFF533483),
    const Color(0xFF2B2D42),
    const Color(0xFF1B4332),
    const Color(0xFF370617),
  ];

  /// Generates a single [ImageItem] with a unique picsum URL.
  /// Using `?random=` plus a unique seed ensures picsum redirects
  /// to a DIFFERENT image for every request.
  static ImageItem generateItem() {
    _counter++;
    final seed = DateTime.now().microsecondsSinceEpoch + _counter;
    final color =
        _placeholderColors[_random.nextInt(_placeholderColors.length)];
    return ImageItem(
      id: 'img_$seed',
      url: '$_baseUrl?random=$seed',
      placeholderColor: color,
    );
  }

  /// Generates [count] items quickly without blocking the UI.
  static List<ImageItem> generateItems(int count) {
    return List.generate(count, (_) => generateItem());
  }
}
