import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';
import 'tactile_button.dart';

/// Modal dialog providing explanations for 'Kata Dikuasai' and 'Kata Sering Salah'.
/// Conforming strictly to EjaBee design system and dialog mockups.
class StatsInfoDialog extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color orbBg;
  final Color orbFg;

  const StatsInfoDialog({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    required this.orbBg,
    required this.orbFg,
  });

  static Future<void> showMasteredInfo(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.colorScheme.brightness == Brightness.dark;
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatsInfoDialog(
        title: 'Kata Dikuasai',
        message: 'Kata yang sudah kamu jawab benar 3 kali berturut-turut.',
        icon: Icons.check_rounded,
        orbBg: isDark ? const Color(0xFF003824) : const Color(0xFFD4FBE8),
        orbFg: isDark ? const Color(0xFF6FFBBE) : const Color(0xFF00714D),
      ),
    );
  }

  static Future<void> showFrequentMistakesInfo(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.colorScheme.brightness == Brightness.dark;
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => StatsInfoDialog(
        title: 'Kata Sering Salah',
        message: 'Kata yang paling sering kamu jawab salah, diurutkan dari yang terbanyak.',
        icon: Icons.close_rounded,
        orbBg: isDark ? const Color(0xFF4D0005) : const Color(0xFFFFE2E2),
        orbFg: isDark ? const Color(0xFFFF7A7A) : const Color(0xFFDC2626),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: 340,
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        decoration: BoxDecoration(
          color: appTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: appTheme.borderHairline.withValues(alpha: 0.5),
            width: 1.0,
          ),
          boxShadow: appTheme.modalDialogShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Orb (Diameter 72dp)
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: orbBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: orbFg,
                size: 38,
              ),
            ),
            const SizedBox(height: 20),

            // Dialog Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),

            // Dialog Explanation Text
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),

            // "Mengerti" CTA Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: TactileButton(
                text: 'Mengerti',
                variant: TactileButtonVariant.primary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
