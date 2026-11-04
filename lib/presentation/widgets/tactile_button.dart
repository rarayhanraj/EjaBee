import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

/// Variant for TactileButton conforming to docs/DESIGN.md §9.2
enum TactileButtonVariant {
  /// Background Solid Amber 500 (Dark: Amber 300), text bold White (Dark: #452B00),
  /// drop shadow Level 3, height 56dp, radius pill 28dp
  primary,

  /// Background #E7EEFF (Dark: #242D3D), text #111C2D (Dark: #E6EDF8),
  /// height 48dp, radius 24dp
  secondaryTonal,

  /// Border 1.5dp, transparent background, amber text
  outlined,

  /// No border, no shadow, text only, vertical padding
  text,
}

/// Tactile Button with 3D press micro-animation and warm tactile aesthetics
class TactileButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget? child;
  final String? text;
  final IconData? icon;
  final TactileButtonVariant variant;
  final double? height;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Gradient? gradient;

  const TactileButton({
    super.key,
    required this.onPressed,
    this.child,
    this.text,
    this.icon,
    this.variant = TactileButtonVariant.primary,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
  });

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;
    final bool isEnabled = widget.onPressed != null;

    // Height determination (minimum 48dp tap target floor)
    final double effectiveHeight = widget.height ??
        switch (widget.variant) {
          TactileButtonVariant.primary => 56.0,
          TactileButtonVariant.secondaryTonal => 48.0,
          TactileButtonVariant.outlined => 48.0,
          TactileButtonVariant.text => 48.0,
        };

    // Pill radius: height / 2 unless overridden
    final double effectiveRadius = widget.borderRadius ?? (effectiveHeight / 2);

    // Color resolution
    Color bg;
    Color fg;
    Border? border;
    List<BoxShadow> shadows = const [];

    if (!isEnabled) {
      bg = colorScheme.brightness == Brightness.dark
          ? themeExt.surfaceElevated
          : colorScheme.outlineVariant;
      fg = colorScheme.outline;
    } else {
      switch (widget.variant) {
        case TactileButtonVariant.primary:
          bg = widget.backgroundColor ?? colorScheme.primary;
          fg = widget.foregroundColor ?? colorScheme.onPrimary;
          shadows = _isPressed ? const [] : themeExt.primaryCtaShadow;
          break;

        case TactileButtonVariant.secondaryTonal:
          bg = widget.backgroundColor ?? colorScheme.surfaceContainer;
          fg = widget.foregroundColor ?? colorScheme.onSurface;
          shadows = _isPressed ? const [] : themeExt.cardAmbientShadow;
          break;

        case TactileButtonVariant.outlined:
          bg = widget.backgroundColor ?? Colors.transparent;
          fg = widget.foregroundColor ?? colorScheme.primary;
          border = Border.all(color: themeExt.borderHairline, width: 1.5);
          break;

        case TactileButtonVariant.text:
          bg = widget.backgroundColor ?? Colors.transparent;
          fg = widget.foregroundColor ?? colorScheme.onSurfaceVariant;
          break;
      }
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48.0, minWidth: 48.0),
      child: GestureDetector(
        onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isPressed ? 2.0 : 0.0, 0),
          child: AnimatedScale(
            scale: _isPressed ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: Container(
              height: effectiveHeight,
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              decoration: BoxDecoration(
                color: widget.gradient == null ? bg : null,
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(effectiveRadius),
                border: border,
                boxShadow: shadows,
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
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
