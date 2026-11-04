import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme_extension.dart';

/// Standalone tactile on-screen QWERTY virtual keyboard
/// Conforming to docs/DESIGN.md §4, §5, §7, §9
class VirtualKeyboard extends StatelessWidget {
  final ValueChanged<String> onKeyTap;
  final VoidCallback onBackspace;
  final bool isEnabled;
  final bool uppercase;

  const VirtualKeyboard({
    super.key,
    required this.onKeyTap,
    required this.onBackspace,
    this.isEnabled = true,
    this.uppercase = true,
  });

  static const List<String> _row1 = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
  static const List<String> _row2 = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
  static const List<String> _row3 = ['z', 'x', 'c', 'v', 'b', 'n', 'm'];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row 1 (10 keys)
        _buildKeyRow(context, _row1),
        const SizedBox(height: 6),

        // Row 2 (9 keys)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0),
          child: _buildKeyRow(context, _row2),
        ),
        const SizedBox(height: 6),

        // Row 3 (7 letter keys + 1 backspace key)
        _buildRow3(context),
      ],
    );
  }

  Widget _buildKeyRow(BuildContext context, List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((key) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: _VirtualKey(
              label: uppercase ? key.toUpperCase() : key.toLowerCase(),
              onTap: isEnabled ? () => onKeyTap(key) : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRow3(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Spacer on left to center the 7 keys optical balance
        const SizedBox(width: 8),

        // 7 letter keys
        ..._row3.map((key) {
          return Expanded(
            flex: 10,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: _VirtualKey(
                label: uppercase ? key.toUpperCase() : key.toLowerCase(),
                onTap: isEnabled ? () => onKeyTap(key) : null,
              ),
            ),
          );
        }),

        // Backspace key
        Expanded(
          flex: 14,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: _VirtualKey(
              icon: Icons.backspace_outlined,
              iconColor: colorScheme.secondary,
              backgroundColor: colorScheme.secondaryContainer,
              onTap: isEnabled ? onBackspace : null,
              isBackspace: true,
            ),
          ),
        ),

        const SizedBox(width: 8),
      ],
    );
  }
}

class _VirtualKey extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isBackspace;

  const _VirtualKey({
    this.label,
    this.icon,
    this.iconColor,
    this.backgroundColor,
    this.onTap,
    this.isBackspace = false,
  });

  @override
  State<_VirtualKey> createState() => _VirtualKeyState();
}

class _VirtualKeyState extends State<_VirtualKey> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.onTap == null) return;
    HapticFeedback.lightImpact();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final Color defaultBg = themeExt.surfaceCard;
    final Color effectiveBg = widget.backgroundColor ?? defaultBg;
    final Color defaultFg = colorScheme.onSurface;
    final Color effectiveFg = widget.iconColor ?? defaultFg;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48.0, minWidth: 28.0),
      child: GestureDetector(
        onTapDown: widget.onTap != null ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: widget.onTap != null ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeOutQuad,
          height: 48.0,
          decoration: BoxDecoration(
            color: _isPressed
                ? colorScheme.primaryContainer
                : effectiveBg,
            borderRadius: BorderRadius.circular(12.0), // r_tile 12dp
            border: Border.all(
              color: _isPressed
                  ? colorScheme.primary
                  : themeExt.borderHairline,
              width: 1.0,
            ),
            boxShadow: _isPressed
                ? const []
                : [
                    BoxShadow(
                      color: colorScheme.onSurface.withValues(alpha: 0.05),
                      offset: const Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
          ),
          child: Center(
            child: widget.icon != null
                ? Icon(
                    widget.icon,
                    size: 20,
                    color: _isPressed ? colorScheme.onPrimaryContainer : effectiveFg,
                  )
                : Text(
                    widget.label ?? '',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _isPressed ? colorScheme.onPrimaryContainer : effectiveFg,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
