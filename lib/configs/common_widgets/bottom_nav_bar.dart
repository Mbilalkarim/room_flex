import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/design_system.dart';
import 'package:room_flex/configs/resources/sizing.dart';

/// Glassmorphism bottom navigation bar with animated transitions
class GlassBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<BottomNavItem> items;

  const GlassBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        DesignSystem.spaceMd,
        0,
        DesignSystem.spaceMd,
        DesignSystem.spaceMd,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DesignSystem.radiusXl),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: DesignSystem.glassBlurStrong,
            sigmaY: DesignSystem.glassBlurStrong,
          ),
          child: Container(
            height: 90.h,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(DesignSystem.glassOpacityStrong),
              borderRadius: BorderRadius.circular(DesignSystem.radiusXl),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [DesignSystem.shadowXl(Colors.black)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                items.length,
                (index) => _NavBarItem(
                  item: items[index],
                  isSelected: currentIndex == index,
                  onTap: () => onTap(index),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final BottomNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DesignSystem.radiusMd),
          child: AnimatedContainer(
            duration: DesignSystem.normalAnimation,
            curve: DesignSystem.defaultCurve,
            padding: EdgeInsets.symmetric(vertical: DesignSystem.spaceSm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: DesignSystem.normalAnimation,
                      curve: DesignSystem.defaultCurve,
                      padding: EdgeInsets.all(isSelected ? 10.w : 8.w),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? DesignSystem.primaryGradient
                            : null,
                        borderRadius: BorderRadius.circular(
                          DesignSystem.radiusMd,
                        ),
                        boxShadow: isSelected
                            ? [
                                DesignSystem.glowEffect(
                                  const Color(0xFFD5AC7F),
                                  intensity: 0.4,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        isSelected ? item.activeIcon : item.icon,
                        color: isSelected ? Colors.white : Colors.grey.shade600,
                        size: DesignSystem.iconMd,
                      ),
                    ),
                    if (item.badge != null && item.badge! > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.5),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          constraints: BoxConstraints(
                            minWidth: 16.w,
                            minHeight: 16.w,
                          ),
                          child: Center(
                            child: Text(
                              item.badge! > 99 ? '99+' : '${item.badge}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: DesignSystem.fontBold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4.h),
                AnimatedDefaultTextStyle(
                  duration: DesignSystem.normalAnimation,
                  curve: DesignSystem.defaultCurve,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: isSelected
                        ? DesignSystem.fontSemiBold
                        : DesignSystem.fontMedium,
                    color: isSelected
                        ? const Color(0xFFD5AC7F)
                        : Colors.grey.shade600,
                  ),
                  child: Text(item.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom navigation item model
class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int? badge;

  const BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge,
  });
}
