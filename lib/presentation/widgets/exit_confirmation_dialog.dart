import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';
import 'tactile_button.dart';

/// Exit confirmation modal dialog bound to PopScope & destructive actions
/// Conforming strictly to docs/DESIGN.md §9.5 & FigCraft
class ExitConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData? icon;
  final bool isDestructive;

  const ExitConfirmationDialog({
    super.key,
    this.title = 'Keluar dari permainan?',
    this.message = 'Progres jawaban Anda telah otomatis tersimpan.',
    this.confirmLabel = 'Lanjut main',
    this.cancelLabel = 'Keluar',
    this.icon,
    this.isDestructive = false,
  });

  static Future<bool> show(
    BuildContext context, {
    String title = 'Keluar dari permainan?',
    String message = 'Progres jawaban Anda telah otomatis tersimpan.',
    String confirmLabel = 'Lanjut main',
    String cancelLabel = 'Keluar',
    IconData? icon,
    bool isDestructive = false,
  }) async {
    final theme = Theme.of(context);
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: themeExt.modalBarrierColor,
      builder: (context) => ExitConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        icon: icon,
        isDestructive: isDestructive,
      ),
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
            // 1. Emoji / Icon Orb (Diameter 64dp)
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDestructive
                    ? themeExt.coralOrbBg
                    : colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ??
                    (isDestructive
                        ? Icons.delete_outline_rounded
                        : Icons.sentiment_satisfied_alt_rounded),
                size: 34,
                color: isDestructive
                    ? themeExt.coralOrbFg
                    : colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),

            // 2. Headline (H2 20sp bold)
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // 3. Body text (14sp)
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            if (isDestructive) ...[
              // Destructive modal layout: Primary CTA is Cancel ("Batal"), Secondary action is Destructive ("Hapus")
              TactileButton(
                onPressed: () => Navigator.of(context).pop(false),
                variant: TactileButtonVariant.secondaryTonal,
                height: 48,
                borderRadius: 24,
                child: Center(
                  child: Text(
                    cancelLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48.0),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.delete_forever_rounded,
                        size: 20,
                        color: colorScheme.error,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        confirmLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              // Standard modal layout: Primary CTA is Continue ("Lanjut main"), Secondary is Exit ("Keluar")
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
                      confirmLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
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
                        cancelLabel,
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
          ],
        ),
      ),
    );
  }
}
