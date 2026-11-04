import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Tactile Button with 3D press micro-animation and warm educational aesthetics
class TactileButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? text;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Gradient? gradient;
  final double height;
  final double borderRadius;
  final bool isPrimary;

  const TactileButton({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
    this.height = 56,
    this.borderRadius = 18,
    this.isPrimary = true,
  });

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ??
        (widget.isPrimary ? AppColors.primary : AppColors.surfaceContainerLowest);
    final fg = widget.foregroundColor ??
        (widget.isPrimary ? AppColors.onPrimary : AppColors.onSurface);

    return GestureDetector(
      onTapDown: widget.onPressed != null ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: widget.onPressed != null ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutQuad,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.gradient == null ? bg : null,
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              if (widget.isPrimary)
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  offset: const Offset(0, 4),
                  blurRadius: 10,
                )
              else
                BoxShadow(
                  color: AppColors.onSurface.withOpacity(0.04),
                  offset: const Offset(0, 2),
                  blurRadius: 6,
                ),
            ],
            border: widget.isPrimary
                ? null
                : Border.all(color: AppColors.outlineVariant.withOpacity(0.5)),
          ),
          child: Center(
            child: widget.child ??
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: fg, size: 22),
                      const SizedBox(width: 8),
                    ],
                    if (widget.text != null)
                      Text(
                        widget.text!,
                        style: AppTypography.labelLg.copyWith(color: fg),
                      ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}
