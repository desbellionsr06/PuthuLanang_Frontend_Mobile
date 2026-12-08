import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ProductImage extends StatelessWidget {
  final String assetPath;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.assetPath,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: brown,
          alignment: Alignment.center,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: gold.withValues(alpha: 0.35)),
            ),
            child: const Icon(
              Icons.bakery_dining_outlined,
              color: gold,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
