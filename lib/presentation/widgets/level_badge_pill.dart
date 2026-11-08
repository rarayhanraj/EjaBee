import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

/// Reusable level badge pill ('Mudah', 'Sedang', 'Sulit') conforming to EjaBee Bento design.
class LevelBadgePill extends StatelessWidget {
  final String level; // 'easy', 'medium', 'hard', or Indonesian localized

  const LevelBadgePill({
    super.key,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appTheme = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final normalized = level.toLowerCase().trim();
    final Color bg;
    final Color fg;
    final String label;

    switch (normalized) {
      case 'easy':
      case 'mudah':
        bg = appTheme.easyBadgeBg;
        fg = appTheme.easyBadgeFg;
        label = 'Mudah';
        break;
      case 'hard':
      case 'sulit':
        bg = appTheme.hardBadgeBg;
        fg = appTheme.hardBadgeFg;
        label = 'Sulit';
        break;
      case 'medium':
      case 'sedang':
      default:
        bg = appTheme.mediumBadgeBg;
        fg = appTheme.mediumBadgeFg;
        label = 'Sedang';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}
