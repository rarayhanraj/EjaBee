import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Bento Grid Container Card with warm ambient drop shadow and soft rounded corners
/// Conforming to stitch_prd_app_design & DESIGN.md
class BentoCard extends StatefulWidget {
  final Widget? child;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Border? border;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool isInteractive;

  const BentoCard({
    super.key,
    this.child,
    this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.trailing,
    this.onTap,
    this.backgroundColor,
    this.border,
    this.padding = const EdgeInsets.all(16.0),
    this.borderRadius = 20.0,
    this.isInteractive = false,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool canTap = widget.onTap != null;
    final bg = widget.backgroundColor ?? AppColors.surfaceContainerLowest;
    final effectiveBorder = widget.border ??
        Border.all(color: AppColors.outlineVariant.withOpacity(0.35), width: 1.0);

    Widget content = Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: effectiveBorder,
        boxShadow: [
          BoxShadow(
            color: AppColors.onSurface.withOpacity(0.05),
            offset: const Offset(0, 4),
            blurRadius: 16,
          ),
          BoxShadow(
            color: AppColors.primary.withOpacity(0.03),
            offset: const Offset(0, 1),
            blurRadius: 4,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.title != null || widget.icon != null || widget.trailing != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.iconBackgroundColor ?? AppColors.primaryFixed,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      size: 22,
                      color: widget.iconColor ?? AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (widget.title != null) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title!,
                          style: AppTypography.titleMd.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.subtitle!,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (widget.trailing != null) ...[
                  const SizedBox(width: 8),
                  widget.trailing!,
                ],
              ],
            ),
            if (widget.child != null) const SizedBox(height: 14),
          ],
          if (widget.child != null) widget.child!,
        ],
      ),
    );

    if (!canTap) return content;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutQuad,
        child: content,
      ),
    );
  }
}
