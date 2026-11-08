import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

enum GameActionChipType {
  hint,
  skip,
}

/// Unified interactive chip for gameplay action pills (Petunjuk & Lewati).
/// Enforces consistent touch target, padding, typography, border, and icon style.
class GameActionChip extends StatelessWidget {
  final GameActionChipType type;
  final String label;
  final VoidCallback? onTap;
  final bool isUsed;

  const GameActionChip({
    super.key,
    required this.type,
    required this.label,
    required this.onTap,
    this.isUsed = false,
  });

  const GameActionChip.hint({
    super.key,
    this.label = 'Petunjuk',
    required this.onTap,
    this.isUsed = false,
  }) : type = GameActionChipType.hint;

  const GameActionChip.skip({
    super.key,
    this.label = 'Lewati',
    required this.onTap,
  })  : type = GameActionChipType.skip,
        isUsed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme =
        theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final isDisabled = isUsed || onTap == null;

    final Color bgColor = isUsed
        ? appTheme.surfaceElevated.withValues(alpha: 0.5)
        : appTheme.surfaceCard;

    final Color borderColor = isUsed
        ? Colors.transparent
        : appTheme.borderHairline.withValues(alpha: 0.5);

    final Color fgColor = isUsed
        ? colorScheme.outline
        : colorScheme.onSurface;

    final Color hintIconColor = isUsed
        ? colorScheme.outline
        : colorScheme.primary;

    return Semantics(
      button: true,
      label: label,
      enabled: !isDisabled,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        elevation: 0,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: borderColor,
                width: 1.0,
              ),
              boxShadow: isDisabled ? [] : appTheme.cardAmbientShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (type == GameActionChipType.hint) ...[
                  Icon(
                    Icons.lightbulb_rounded,
                    size: 18,
                    color: hintIconColor,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                ),
                if (type == GameActionChipType.skip) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.fast_forward_rounded,
                    size: 16,
                    color: fgColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
