import 'package:flutter/material.dart';
import 'package:room_flex/configs/resources/design_system.dart';
import 'package:room_flex/configs/resources/sizing.dart';

/// Animated statistics card for dashboards
class StatCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? trend;
  final bool isPositiveTrend;
  final VoidCallback? onTap;
  final bool useGradient;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.trend,
    this.isPositiveTrend = true,
    this.onTap,
    this.useGradient = false,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignSystem.slowAnimation,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: EdgeInsets.all(DesignSystem.spaceMd),
            decoration: BoxDecoration(
              gradient: widget.useGradient
                  ? LinearGradient(
                      colors: [widget.color, widget.color.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: widget.useGradient ? null : Colors.white,
              borderRadius: BorderRadius.circular(DesignSystem.radiusLg),
              boxShadow: [
                DesignSystem.shadowMd(
                  widget.useGradient ? widget.color : Colors.black,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        gradient: widget.useGradient
                            ? null
                            : LinearGradient(
                                colors: [
                                  widget.color,
                                  widget.color.withOpacity(0.7),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        color: widget.useGradient
                            ? Colors.white.withOpacity(0.2)
                            : null,
                        borderRadius: BorderRadius.circular(
                          DesignSystem.radiusMd,
                        ),
                        boxShadow: widget.useGradient
                            ? null
                            : [
                                DesignSystem.glowEffect(
                                  widget.color,
                                  intensity: 0.3,
                                ),
                              ],
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.useGradient ? Colors.white : Colors.white,
                        size: DesignSystem.iconMd,
                      ),
                    ),
                    if (widget.trend != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: widget.useGradient
                              ? Colors.white.withOpacity(0.2)
                              : (widget.isPositiveTrend
                                        ? Colors.green
                                        : Colors.red)
                                    .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            DesignSystem.radiusFull,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              widget.isPositiveTrend
                                  ? Icons.arrow_upward_rounded
                                  : Icons.arrow_downward_rounded,
                              color: widget.useGradient
                                  ? Colors.white
                                  : (widget.isPositiveTrend
                                        ? Colors.green
                                        : Colors.red),
                              size: 12.sp,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              widget.trend!,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: DesignSystem.fontBold,
                                color: widget.useGradient
                                    ? Colors.white
                                    : (widget.isPositiveTrend
                                          ? Colors.green
                                          : Colors.red),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                SizedBox(height: DesignSystem.spaceMd),
                Text(
                  widget.value,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: DesignSystem.fontBold,
                    color: widget.useGradient ? Colors.white : Colors.black87,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: DesignSystem.fontMedium,
                    color: widget.useGradient
                        ? Colors.white.withOpacity(0.9)
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mini stat card for compact displays
class MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const MiniStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(DesignSystem.spaceMd),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(DesignSystem.radiusMd),
          boxShadow: [DesignSystem.shadowSm(Colors.black)],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(DesignSystem.radiusSm),
              ),
              child: Icon(icon, color: color, size: DesignSystem.iconSm),
            ),
            SizedBox(width: DesignSystem.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: DesignSystem.fontBold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
