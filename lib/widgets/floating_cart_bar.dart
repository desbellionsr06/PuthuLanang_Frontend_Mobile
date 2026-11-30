import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/presentation/views/auth_view.dart';
import '../features/checkout/presentation/views/takeaway_view.dart';
import '../state/app_state.dart';
import 'animated_press_wrapper.dart';

/// Floating cart bar yang mengambang di atas FloatingNavBar dengan animasi badge pop.
class FloatingCartBar extends StatelessWidget {
  final AppState state;

  const FloatingCartBar({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final hasItems = state.totalItems > 0;

    return Positioned(
      left: 16,
      right: 16,
      bottom: bottomInset + 94,
      child: IgnorePointer(
        ignoring: !hasItems,
        child: AnimatedSlide(
          offset: hasItems ? Offset.zero : const Offset(0, 0.35),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: hasItems ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: brown2.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: gold.withValues(alpha: 0.45),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.42),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_rounded,
                              color: gold,
                              size: 20,
                            ),
                          ),
                          Positioned(
                            top: -5,
                            right: -5,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, anim) =>
                                  ScaleTransition(scale: anim, child: child),
                              child: Container(
                                key: ValueKey<int>(state.totalItems),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: green,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: brown2,
                                    width: 1.2,
                                  ),
                                ),
                                child: Text(
                                  '${state.totalItems}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          layoutBuilder: (currentChild, previousChildren) {
                            return Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                ...previousChildren,
                                if (currentChild != null) currentChild,
                              ],
                            );
                          },
                          child: Text(
                            '${state.totalItems} item • ${rupiah(state.totalPrice)}',
                            key: ValueKey<String>(
                              '${state.totalItems}-${state.totalPrice}',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: cream,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedPressWrapper(
                        child: ElevatedButton(
                          onPressed: () async {
                            HapticFeedback.lightImpact();
                            if (!state.loggedIn) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Silakan masuk atau daftar akun terlebih dahulu untuk melanjutkan pesanan.',
                                  ),
                                  backgroundColor: gold,
                                  duration: Duration(seconds: 2),
                                ),
                              );

                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AuthView(state: state),
                                ),
                              );

                              if (!state.loggedIn || !context.mounted) return;
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TakeawayView(state: state),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Lanjut',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

