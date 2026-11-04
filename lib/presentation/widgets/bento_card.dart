import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

/// Variant definition for BentoCard conforming to docs/DESIGN.md §9.1
enum BentoCardVariant {
  /// Full width 350dp, radius 32dp, amber glow elevation Level 2
  hero,

  /// Half width 167dp, height 116dp, radius 32dp, ambient shadow Level 1
  squareHalf,

  /// Row tile width 350dp, height 64-88dp, radius 24dp, hairline border
  rowTile,

  /// Standard card with radius 24dp and ambient shadow Level 1
  standard,
}

/// Bento Grid Container Card conforming to Modern Clean Educational Bento
class BentoCard extends StatefulWidget {
  final Widget? child;
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final BentoCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool isInteractive;
  final bool isDisabled;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? borderRadius;
  final List<BoxShadow>? customShadows;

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
    this.variant = BentoCardVariant.standard,
    this.padding,
    this.width,
    this.height,
    this.isInteractive = false,
    this.isDisabled = false,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.customShadows,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;
    final bool canTap = widget.onTap != null && !widget.isDisabled;

    // Radius determination based on variant
    final double radius = widget.borderRadius ??
        switch (widget.variant) {
          BentoCardVariant.hero => 32.0,
          BentoCardVariant.squareHalf => 32.0,
          BentoCardVariant.rowTile => 24.0,
          BentoCardVariant.standard => 24.0,
        };

    // Shadow determination based on variant and state
    final List<BoxShadow> shadows = widget.customShadows ??
        switch (widget.variant) {
          BentoCardVariant.hero => _isPressed ? const [] : themeExt.heroCardShadow,
          BentoCardVariant.squareHalf => _isPressed ? const [] : themeExt.cardAmbientShadow,
          BentoCardVariant.rowTile => const [],
          BentoCardVariant.standard => _isPressed ? const [] : themeExt.cardAmbientShadow,
        };

    // Border determination
    final Border? border = switch (widget.variant) {
      BentoCardVariant.rowTile => Border.all(color: themeExt.borderHairline, width: 1.0),
      _ => colorScheme.brightness == Brightness.dark
          ? Border.all(color: themeExt.borderHairline, width: 1.0)
          : null,
    };

    // Background color
    final Color bgColor = widget.backgroundColor ?? themeExt.surfaceCard;

    // Padding
    final EdgeInsetsGeometry effectivePadding = widget.padding ??
        switch (widget.variant) {
          BentoCardVariant.hero => const EdgeInsets.all(24.0),
          BentoCardVariant.squareHalf => const EdgeInsets.all(16.0),
          BentoCardVariant.rowTile => const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          BentoCardVariant.standard => const EdgeInsets.all(16.0),
        };

    Widget content = Container(
      width: widget.width,
      height: widget.height,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: shadows,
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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.iconBackgroundColor ?? colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      widget.icon,
                      size: 24,
                      color: widget.iconColor ?? colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                if (widget.title != null) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title!,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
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
            if (widget.child != null) const SizedBox(height: 16),
          ],
          if (widget.child != null) widget.child!,
        ],
      ),
    );

    if (widget.isDisabled) {
      return Opacity(
        opacity: 0.4,
        child: content,
      );
    }

    if (!canTap) return content;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: content,
      ),
    );
  }
}
