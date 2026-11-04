import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

/// Top Status Pill / Ready Indicator conforming to docs/DESIGN.md
class StatusPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSuccess;
  final VoidCallback? onTap;

  const StatusPill({
    super.key,
    this.label = 'Siap Bermain',
    this.icon = Icons.check_circle_rounded,
    this.isSuccess = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final Color bgColor = isSuccess ? themeExt.readyBadgeBg : theme.colorScheme.errorContainer;
    final Color fgColor = isSuccess ? themeExt.readyBadgeFg : theme.colorScheme.onErrorContainer;

    Widget pill = Container(
      height: 28.0,
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.0), // r_pill 14dp
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;

    return GestureDetector(
      onTap: onTap,
      child: pill,
    );
  }
}

/// Streak Badge conforming to docs/DESIGN.md ("5 Hari Beruntun")
class StreakBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const StreakBadge({
    super.key,
    this.label = '5 Hari Beruntun',
    this.icon = Icons.local_fire_department_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Container(
      height: 28.0,
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        color: themeExt.streakBadgeBg,
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: themeExt.streakBadgeFg),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: themeExt.streakBadgeFg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
