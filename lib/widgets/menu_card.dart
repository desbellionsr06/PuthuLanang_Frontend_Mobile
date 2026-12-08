import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../models/menu_item.dart';
import '../state/app_state.dart';
import 'animated_press_wrapper.dart';
import 'app_card.dart';
import 'product_image.dart';

class MenuCard extends StatelessWidget {
  final MenuItem item;
  final AppState state;

  const MenuCard({
    super.key,
    required this.item,
    required this.state,
  });

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: brown2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ProductImage(
                  assetPath: item.image,
                  width: double.infinity,
                  height: 180,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 14),
              Text(item.name,
                  style: const TextStyle(
                      color: cream, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(item.description,
                  style:
                      const TextStyle(color: muted, fontSize: 12, height: 1.4)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(rupiah(item.price),
                      style: const TextStyle(
                          color: gold,
                          fontSize: 16,
                          fontWeight: FontWeight.w900)),
                  Text(item.stock > 0 ? 'Stok ${item.stock}' : 'Stok habis',
                      style: TextStyle(
                          color: item.stock > 0 ? green : Colors.redAccent,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: item.stock > 0
                      ? () {
                          state.add(item);
                          Navigator.pop(context);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12)),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Tambah ke Keranjang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: brown2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
        title: const Text(
          'Hapus dari keranjang?',
          style: TextStyle(color: cream, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${item.name} akan dihapus dari keranjang.',
          style: const TextStyle(color: muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal', style: TextStyle(color: muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      state.remove(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = state.cart
        .where((x) => x.item.id == item.id)
        .fold(0, (s, x) => s + x.quantity);

    return AnimatedPressWrapper(
      pressedScale: 0.985,
      enableHaptic: false,
      onTap: () => _showDetails(context),
      child: AppCard(
        borderColor: q > 0 ? green.withValues(alpha: 0.55) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ProductImage(
                assetPath: item.image,
                width: 86,
                height: 86,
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
                                        if (q == 1) {
                                          _confirmRemove(context);
                                        } else {
                                          state.remove(item);
                                        }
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
