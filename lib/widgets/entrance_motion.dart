import 'package:flutter/material.dart';

/// Animasi masuk lembut (fade + slide-up ringan) berbasis `TweenAnimationBuilder`
/// dengan dukungan jeda bertahap (staggered) tanpa timer eksternal.
class EntranceMotion extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final Duration staggerDelay;
  final double slideOffsetY;

  const EntranceMotion({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 360),
    this.staggerDelay = const Duration(milliseconds: 55),
    this.slideOffsetY = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    final clampedIndex = index.clamp(0, 7);
    final delayMs = staggerDelay.inMilliseconds * clampedIndex;
    final totalMs = duration.inMilliseconds + delayMs;
    final startFraction = totalMs == 0 ? 0.0 : delayMs / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(
        startFraction,
        1.0,
        curve: Curves.easeOutCubic,
      ),
      child: child,
      builder: (context, value, builtChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, slideOffsetY * (1.0 - value)),
            child: builtChild,
          ),
        );
      },
    );
  }
}

