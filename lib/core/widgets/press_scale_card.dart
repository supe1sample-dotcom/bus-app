import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Tactile interactive card matching the Parent App PressScaleCard animation.
class PressScaleCard extends StatefulWidget {
  const PressScaleCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = AppTheme.cardRadius,
    this.backgroundColor,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  State<PressScaleCard> createState() => _PressScaleCardState();
}

class _PressScaleCardState extends State<PressScaleCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final resolvedBorder = _isPressed
        ? colors.secondary.withValues(alpha: isDark ? 0.60 : 0.45)
        : (widget.borderColor ?? colors.border);

    return AnimatedScale(
      scale: _isPressed ? 0.978 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? colors.card,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: resolvedBorder),
          boxShadow: isDark
              ? const []
              : [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: _isPressed ? 6 : 16,
                    offset: Offset(0, _isPressed ? 2 : 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _setPressed,
            child: Padding(
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
