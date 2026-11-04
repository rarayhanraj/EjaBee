import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';
import 'tactile_button.dart';

/// Exit confirmation modal dialog bound to PopScope
/// Conforming strictly to docs/DESIGN.md §9.5 & FigCraft
class ExitConfirmationDialog extends StatelessWidget {
  const ExitConfirmationDialog({super.key});

  static Future<bool> show(BuildContext context) async {
    final theme = Theme.of(context);
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: themeExt.modalBarrierColor,
      builder: (context) => const ExitConfirmationDialog(),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: 350,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: themeExt.surfaceElevated,
          borderRadius: BorderRadius.circular(32),
          border: colorScheme.brightness == Brightness.dark
              ? Border.all(color: themeExt.borderHairline, width: 1.0)
              : null,
          boxShadow: themeExt.modalDialogShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Emoji Orb (Diameter 64dp, background primaryContainer)
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sentiment_satisfied_alt_rounded,
                size: 34,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),

            // 2. Headline (H2 20sp bold)
            Text(
              'Keluar dari permainan?',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // 3. Body text (14sp)
            Text(
              'Progres jawaban Anda telah otomatis tersimpan.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // 4. Tombol Utama: TactileButton primer "Lanjut main", tinggi 48dp, radius 24dp
            TactileButton(
              onPressed: () => Navigator.of(context).pop(false),
              variant: TactileButtonVariant.primary,
              height: 48,
              borderRadius: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.play_arrow_rounded,
                    size: 22,
                    color: colorScheme.onPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Lanjut main',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 5. Tombol Sekunder: Text button "Keluar" dengan icon logout, tinggi 44dp
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48.0),
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.onSurfaceVariant,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Keluar',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
