import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wrapper ringan yang memberikan efek tekan membal (`AnimatedScale`)
/// dan umpan balik haptik lembut tanpa mengganggu logika tombol atau gestur anak.
class AnimatedPressWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;
  final bool enabled;
  final bool enableHaptic;
  final BorderRadius? borderRadius;

  const AnimatedPressWrapper({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.duration = const Duration(milliseconds: 160),
    this.enabled = true,
    this.enableHaptic = true,
    this.borderRadius,
  });

  @override
  State<AnimatedPressWrapper> createState() => _AnimatedPressWrapperState();
}

class _AnimatedPressWrapperState extends State<AnimatedPressWrapper> {
  bool _isPressed = false;
  Offset? _downPosition;

  void _setPressed(bool value) {
    if (!widget.enabled || _isPressed == value) return;
    if (mounted) {
      setState(() => _isPressed = value);
    }
  }

  void _triggerHaptic() {
    if (widget.enableHaptic && widget.enabled) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaledChild = AnimatedScale(
      scale: (_isPressed && widget.enabled) ? widget.pressedScale : 1.0,
      duration: widget.duration,
      curve: Curves.easeOutBack,
      child: widget.child,
    );

    if (widget.onTap != null) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled
            ? (_) => _setPressed(true)
            : null,
        onTapUp: widget.enabled
            ? (_) => _setPressed(false)
            : null,
        onTapCancel: () => _setPressed(false),
        onTap: widget.enabled
            ? () {
                _triggerHaptic();
                widget.onTap!();
              }
            : null,
        child: widget.borderRadius != null
            ? ClipRRect(
                borderRadius: widget.borderRadius!,
                child: scaledChild,
              )
            : scaledChild,
      );
    }

    // Jika membungkus widget yang sudah memiliki onPressed sendiri (ElevatedButton, dll.),
    // gunakan Listener agar event tekan tetap terasa tanpa memblokir gesture arena anak.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled
          ? (event) {
              _downPosition = event.position;
              _setPressed(true);
            }
          : null,
      onPointerMove: widget.enabled
          ? (event) {
              if (_downPosition != null &&
                  (event.position - _downPosition!).distance > 12) {
                _setPressed(false);
              }
            }
          : null,
      onPointerUp: widget.enabled
          ? (_) {
              if (_isPressed) {
                _triggerHaptic();
              }
              _downPosition = null;
              _setPressed(false);
            }
          : null,
      onPointerCancel: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      child: scaledChild,
    );
  }
}

