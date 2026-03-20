import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:room_flex/configs/resources/design_system.dart';
import 'package:room_flex/configs/resources/sizing.dart';

/// Interactive swipe-to-confirm button widget
class SwipeToConfirmButton extends StatefulWidget {
  final String text;
  final String confirmText;
  final VoidCallback onConfirm;
  final Color backgroundColor;
  final Color thumbColor;
  final IconData icon;
  final double height;
  final bool enabled;

  const SwipeToConfirmButton({
    super.key,
    required this.text,
    this.confirmText = 'Confirmed!',
    required this.onConfirm,
    this.backgroundColor = const Color(0xFFD5AC7F),
    this.thumbColor = Colors.white,
    this.icon = Icons.arrow_forward_rounded,
    this.height = 60,
    this.enabled = true,
  });

  @override
  State<SwipeToConfirmButton> createState() => _SwipeToConfirmButtonState();
}

class _SwipeToConfirmButtonState extends State<SwipeToConfirmButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _dragPosition = 0;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignSystem.normalAnimation,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: DesignSystem.defaultCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (!widget.enabled || _confirmed) return;

    setState(() {
      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details, double maxDrag) {
    if (!widget.enabled || _confirmed) return;

    if (_dragPosition > maxDrag * 0.8) {
      // Confirmed
      setState(() {
        _dragPosition = maxDrag;
        _confirmed = true;
      });
      _controller.forward();
      HapticFeedback.mediumImpact();
      Future.delayed(const Duration(milliseconds: 500), () {
        widget.onConfirm();
      });
    } else {
      // Reset
      setState(() {
        _dragPosition = 0;
      });
    }
  }

  void reset() {
    setState(() {
      _dragPosition = 0;
      _confirmed = false;
    });
    _controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - widget.height;

        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.backgroundColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(widget.height / 2),
            border: Border.all(
              color: widget.backgroundColor.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              // Background progress
              AnimatedContainer(
                duration: DesignSystem.fastAnimation,
                width: _dragPosition + widget.height,
                height: widget.height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.backgroundColor.withOpacity(0.3),
                      widget.backgroundColor.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(widget.height / 2),
                ),
              ),

              // Text
              Center(
                child: AnimatedOpacity(
                  duration: DesignSystem.fastAnimation,
                  opacity: _confirmed ? 0 : 1,
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      color: widget.backgroundColor,
                      fontSize: 15.sp,
                      fontWeight: DesignSystem.fontSemiBold,
                    ),
                  ),
                ),
              ),

              // Confirmed text
              if (_confirmed)
                Center(
                  child: FadeTransition(
                    opacity: _animation,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: widget.backgroundColor,
                          size: DesignSystem.iconMd,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          widget.confirmText,
                          style: TextStyle(
                            color: widget.backgroundColor,
                            fontSize: 15.sp,
                            fontWeight: DesignSystem.fontBold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Draggable thumb
              AnimatedPositioned(
                duration: DesignSystem.fastAnimation,
                left: _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) =>
                      _onHorizontalDragUpdate(details, maxDrag),
                  onHorizontalDragEnd: (details) =>
                      _onHorizontalDragEnd(details, maxDrag),
                  child: Container(
                    width: widget.height,
                    height: widget.height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.backgroundColor,
                          widget.backgroundColor.withOpacity(0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        DesignSystem.shadowMd(widget.backgroundColor),
                        DesignSystem.glowEffect(
                          widget.backgroundColor,
                          intensity: 0.3,
                        ),
                      ],
                    ),
                    child: Icon(
                      _confirmed ? Icons.check_rounded : widget.icon,
                      color: widget.thumbColor,
                      size: DesignSystem.iconMd,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
