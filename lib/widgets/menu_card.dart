import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';
import '../state/app_state.dart';
import 'animated_press_wrapper.dart';
import 'app_card.dart';

class MenuCard extends StatelessWidget {
  final MenuItem item;
  final AppState state;

  const MenuCard({
    super.key,
    required this.item,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final q = state.cart
        .where((x) => x.item.id == item.id)
        .fold(0, (s, x) => s + x.quantity);

    return AnimatedPressWrapper(
      pressedScale: 0.985,
      enableHaptic: false,
      child: AppCard(
        borderColor: q > 0 ? green.withValues(alpha: 0.55) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                item.image,
                width: 86,
                height: 86,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    width: 86,
                    height: 86,
                    color: brown,
                    child: const Icon(
                      Icons.image_not_supported,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: cream,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '★ ${item.rating}',
                        style: const TextStyle(
                          color: gold,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            rupiah(item.price),
                            style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(scale: anim, child: child),
                        ),
                        child: q == 0
                            ? AnimatedPressWrapper(
                                key: const ValueKey('add-btn'),
                                child: ElevatedButton.icon(
                                  onPressed: item.stock > 0
                                      ? () {
                                          HapticFeedback.lightImpact();
                                          state.add(item);
                                        }
                                      : null,
                                  icon: const Icon(
                                    Icons.add,
                                    size: 14,
                                  ),
                                  label: const Text('Tambah'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              )
                            : Row(
                                key: const ValueKey('qty-stepper'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedPressWrapper(
                                    pressedScale: 0.90,
                                    child: IconButton(
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        state.remove(item);
                                      },
                                      icon: const Icon(
                                        Icons.remove,
                                        size: 15,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 28,
                                      ),
                                      padding: EdgeInsets.zero,
                                      style: IconButton.styleFrom(
                                        backgroundColor: brown,
                                        foregroundColor: cream,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      transitionBuilder: (child, anim) =>
                                          ScaleTransition(
                                        scale: anim,
                                        child: child,
                                      ),
                                      child: Text(
                                        '$q',
                                        key: ValueKey<int>(q),
                                        style: const TextStyle(
                                          color: gold,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  AnimatedPressWrapper(
                                    pressedScale: 0.90,
                                    child: IconButton(
                                      onPressed: item.stock > 0
                                          ? () {
                                              HapticFeedback.lightImpact();
                                              state.add(item);
                                            }
                                          : null,
                                      icon: const Icon(
                                        Icons.add,
                                        size: 15,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 28,
                                      ),
                                      padding: EdgeInsets.zero,
                                      style: IconButton.styleFrom(
                                        backgroundColor: green,
                                        foregroundColor: Colors.white,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        constraints: const BoxConstraints(maxWidth: 92),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: gold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: gold.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          item.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: gold,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        item.stock > 0
                            ? Icons.inventory_2_outlined
                            : Icons.highlight_off_rounded,
                        color: item.stock > 0 ? green : Colors.redAccent,
                        size: 13,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        item.stock > 0 ? 'Tersedia' : 'Habis',
                        style: TextStyle(
                          color: item.stock > 0 ? green : Colors.redAccent,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
