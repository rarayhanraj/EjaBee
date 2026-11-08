import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';

/// Reusable circular Back Button conforming to EjaBee design system (44x44dp).
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String semanticsLabel;

  const AppBackButton({
    super.key,
    this.onPressed,
    this.semanticsLabel = 'Kembali',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appTheme =
        theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: appTheme.surfaceElevated,
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          onTap: onPressed ?? () => Navigator.of(context).pop(),
          customBorder: const CircleBorder(),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: appTheme.borderHairline.withValues(alpha: 0.5),
                width: 1.0,
              ),
              boxShadow: appTheme.cardAmbientShadow,
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: colorScheme.onSurface,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}
