import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';

class FloatingNavTabItem {
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;

  const FloatingNavTabItem({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
  });
}

/// Floating glassmorphic bottom navigation dock untuk 5 tab utama Puthu Lanang.
class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTabSelected;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  static const List<FloatingNavTabItem> tabs = [
    FloatingNavTabItem(
      label: 'Beranda',
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
    ),
    FloatingNavTabItem(
      label: 'Menu',
      activeIcon: Icons.restaurant_menu_rounded,
      inactiveIcon: Icons.restaurant_menu_outlined,
    ),
    FloatingNavTabItem(
      label: 'Cerita',
      activeIcon: Icons.auto_stories_rounded,
      inactiveIcon: Icons.auto_stories_outlined,
    ),
    FloatingNavTabItem(
      label: 'Pesanan',
      activeIcon: Icons.confirmation_num_rounded,
      inactiveIcon: Icons.confirmation_num_outlined,
    ),
    FloatingNavTabItem(
      label: 'Profil',
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomMargin = 12.0 + bottomInset;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.48),
              blurRadius: 24,
              spreadRadius: 1,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: gold.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: espressoGlass.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: gold.withValues(alpha: 0.22),
                  width: 1,
                ),
              ),
              child: Row(
                children: List.generate(tabs.length, (index) {
                  return Expanded(
                    child: _FloatingNavTabButton(
                      tab: tabs[index],
                      isSelected: currentIndex == index,
                      onTap: () => onTabSelected(index),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavTabButton extends StatefulWidget {
  final FloatingNavTabItem tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _FloatingNavTabButton({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_FloatingNavTabButton> createState() => _FloatingNavTabButtonState();
}

class _FloatingNavTabButtonState extends State<_FloatingNavTabButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.isSelected;

    return Semantics(
      label: widget.tab.label,
      selected: isSelected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          if (mounted) setState(() => _isPressed = true);
        },
        onTapUp: (_) {
          if (mounted) setState(() => _isPressed = false);
        },
        onTapCancel: () {
          if (mounted) setState(() => _isPressed = false);
        },
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: _isPressed ? 0.90 : 1.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 54 : 36,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? green.withValues(alpha: 0.30)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected
                        ? Border.all(
                            color: gold.withValues(alpha: 0.35),
                            width: 0.9,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: Icon(
                      isSelected
                          ? widget.tab.activeIcon
                          : widget.tab.inactiveIcon,
                      key: ValueKey<bool>(isSelected),
                      size: isSelected ? 22 : 21,
                      color: isSelected ? gold : muted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    color: isSelected ? cream : muted,
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.15,
                    height: 1.15,
                  ),
                  child: Text(
                    widget.tab.label,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
