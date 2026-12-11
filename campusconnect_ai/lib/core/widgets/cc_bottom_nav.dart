import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_typography.dart';

/// Metadata for a single tab in [CCBottomNav].
class CCNavTabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badgeCount;
  final Color badgeColor;

  const CCNavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount = 0,
    this.badgeColor = AppColors.coral,
  });
}

/// Floating bottom navigation bar with a magnetic lifted gradient orb,
/// spring-tilt icon choreography, and an elastic liquid-wave bottom tracker.
class CCBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int unreadCount;
  final List<CCNavTabItem>? items;

  const CCBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadCount = 2,
    this.items,
  });

  @override
  State<CCBottomNav> createState() => _CCBottomNavState();
}

class _CCBottomNavState extends State<CCBottomNav>
    with SingleTickerProviderStateMixin {
  late AnimationController _travelController;
  late double _fromIndex;
  late double _toIndex;

  @override
  void initState() {
    super.initState();
    final initial = widget.currentIndex.toDouble();
    _fromIndex = initial;
    _toIndex = initial;
    _travelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant CCBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final currentVisualPos = _lerpPos(_travelController.value);
      _fromIndex = currentVisualPos;
      _toIndex = widget.currentIndex.toDouble();
      _travelController.forward(from: 0.0);
    }
  }

  double _lerpPos(double t) {
    final curved = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
    return _fromIndex + (_toIndex - _fromIndex) * curved;
  }

  @override
  void dispose() {
    _travelController.dispose();
    super.dispose();
  }

  List<CCNavTabItem> _resolveItems() {
    if (widget.items != null && widget.items!.isNotEmpty) {
      return widget.items!;
    }
    return [
      const CCNavTabItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Home',
      ),
      const CCNavTabItem(
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        label: 'Explore',
      ),
      const CCNavTabItem(
        icon: Icons.groups_outlined,
        activeIcon: Icons.groups_rounded,
        label: 'Teams',
      ),
      CCNavTabItem(
        icon: Icons.notifications_none_rounded,
        activeIcon: Icons.notifications_rounded,
        label: 'Activity',
        badgeCount: widget.unreadCount,
      ),
      const CCNavTabItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _resolveItems();
    final safeIndex = widget.currentIndex.clamp(0, items.length - 1);

    return SafeArea(
      top: false,
      bottom: true,
      child: Container(
        height: 72,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.52),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.09),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFEBE8F2),
            width: 1.2,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            final activeColor =
                isDark ? AppColors.primaryLight : AppColors.primary;
            final inactiveColor = isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Elastic Liquid-Wave Bottom Tracker + Radial Aura
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _travelController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _LiquidNavTrackerPainter(
                          fromIndex: _fromIndex,
                          toIndex: _toIndex,
                          progress: _travelController.value,
                          slotWidth: slotWidth,
                          accentColor: activeColor,
                          isDark: isDark,
                        ),
                      );
                    },
                  ),
                ),

                // Interactive Tab Slots with Floating Gradient Orb
                Row(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = safeIndex == index;

                    return Expanded(
                      child: _AnimatedNavTabSlot(
                        item: item,
                        isSelected: isSelected,
                        isDark: isDark,
                        activeColor: activeColor,
                        inactiveColor: inactiveColor,
                        onTap: () => widget.onTap(index),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AnimatedNavTabSlot extends StatelessWidget {
  final CCNavTabItem item;
  final bool isSelected;
  final bool isDark;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _AnimatedNavTabSlot({
    required this.item,
    required this.isSelected,
    required this.isDark,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Floating Elevated Gradient Orb + Spring Bounce & Micro-Tilt
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: isSelected ? 1.0 : 0.0),
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeOutBack,
            builder: (context, t, child) {
              final clamped = t.clamp(0.0, 1.18);
              final liftY = -5.5 * clamped;
              final tilt = isSelected
                  ? math.sin(t * math.pi) * -0.14
                  : 0.0;
              final scale = 0.94 + (0.14 * clamped);

              return Transform.translate(
                offset: Offset(0, liftY),
                child: Transform.rotate(
                  angle: tilt,
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: isSelected ? 38 : 32,
                  height: isSelected ? 34 : 28,
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    color: isSelected ? null : Colors.transparent,
                    borderRadius: BorderRadius.circular(isSelected ? 14 : 10),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.36),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: Tween<double>(begin: 0.72, end: 1.0).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        key: ValueKey('${item.label}_$isSelected'),
                        size: isSelected ? 20 : 21,
                        color: isSelected ? Colors.white : inactiveColor,
                      ),
                    ),
                  ),
                ),
                if (item.badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      scale: isSelected ? 1.05 : 1.0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: item.badgeColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? AppColors.darkCard : Colors.white,
                            width: 1.5,
                          ),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 15,
                          minHeight: 15,
                        ),
                        child: Center(
                          child: Text(
                            '${item.badgeCount}',
                            style: AppTypography.highlight(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            style: TextStyle(
              fontSize: isSelected ? 10.5 : 10.0,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              letterSpacing: isSelected ? 0.1 : 0.0,
              color: isSelected ? activeColor : inactiveColor,
            ),
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// Draws an elastic stretching liquid-worm indicator at the bottom edge
/// of the nav bar plus a soft radial spotlight under the active tab.
class _LiquidNavTrackerPainter extends CustomPainter {
  final double fromIndex;
  final double toIndex;
  final double progress;
  final double slotWidth;
  final Color accentColor;
  final bool isDark;

  _LiquidNavTrackerPainter({
    required this.fromIndex,
    required this.toIndex,
    required this.progress,
    required this.slotWidth,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final movingRight = toIndex >= fromIndex;

    // Leading edge arrives faster than trailing edge, creating an elastic stretch
    final fastT = Curves.easeOutCubic.transform(t);
    final slowT = Curves.easeInOutCubic.transform((t * 1.15 - 0.15).clamp(0.0, 1.0));

    final fromCenter = (fromIndex + 0.5) * slotWidth;
    final toCenter = (toIndex + 0.5) * slotWidth;

    final leftCenter = movingRight
        ? fromCenter + (toCenter - fromCenter) * slowT
        : fromCenter + (toCenter - fromCenter) * fastT;
    final rightCenter = movingRight
        ? fromCenter + (toCenter - fromCenter) * fastT
        : fromCenter + (toCenter - fromCenter) * slowT;

    final activeCenter = fromCenter + (toCenter - fromCenter) * Curves.easeOutCubic.transform(t);

    // 1. Soft radial spotlight wash under the active orb
    final auraRect = Rect.fromCenter(
      center: Offset(activeCenter, size.height * 0.44),
      width: slotWidth * 0.92,
      height: size.height * 0.82,
    );
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: isDark ? 0.18 : 0.11),
          Colors.transparent,
        ],
      ).createShader(auraRect);
    canvas.drawOval(auraRect, auraPaint);

    // 2. Elastic liquid-worm pill at the bottom edge
    const restHalfWidth = 9.0;
    final startX = math.min(leftCenter, rightCenter) - restHalfWidth;
    final endX = math.max(leftCenter, rightCenter) + restHalfWidth;
    final barY = size.height - 7.0;

    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(startX, barY, endX, barY + 3.5),
      const Radius.circular(3),
    );
    final pillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.primary,
          AppColors.coralEnd,
        ],
      ).createShader(pillRect.outerRect);

    canvas.drawRRect(pillRect, pillPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidNavTrackerPainter oldDelegate) =>
      oldDelegate.fromIndex != fromIndex ||
      oldDelegate.toIndex != toIndex ||
      oldDelegate.progress != progress ||
      oldDelegate.slotWidth != slotWidth ||
      oldDelegate.isDark != isDark;
}
