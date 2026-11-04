import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/logic/letter_diff_aligner.dart';

/// Visual style variant for LetterTile
enum LetterTileVariant {
  /// Standard neutral tile (e.g. typing slot or spelled letter display)
  standard,

  /// Exact match between user input and target word
  match,

  /// Wrong letter substituted by user
  substitution,

  /// Extra unnecessary letter inserted by user (strikethrough)
  insertion,

  /// Missing letter gap in user row (rendered as '_')
  deletion,

  /// Correct letter in target row corresponding to user error (highlighted)
  targetHighlight,
}

/// Tactile letter tile widget for spelling verification and dual-row diff alignment
/// Conforming to stitch_prd_app_design (game_mode_ketik_feedback_salah & DESIGN.md)
class LetterTile extends StatelessWidget {
  final String char;
  final LetterTileVariant variant;
  final double width;
  final double height;
  final double borderRadius;
  final TextStyle? textStyle;
  final bool animatePulse;

  const LetterTile({
    super.key,
    required this.char,
    this.variant = LetterTileVariant.standard,
    this.width = 26.0,
    this.height = 34.0,
    this.borderRadius = 8.0,
    this.textStyle,
    this.animatePulse = false,
  });

  /// Factory helper to build LetterTile directly from domain DiffSegment with adaptive sizing
  factory LetterTile.fromDiffSegment(
    DiffSegment segment, {
    bool isTargetRow = false,
    double? width,
    double? height,
    int? totalLetters,
  }) {
    // Dynamically calculate compact dimensions so long words fit cleanly
    double tileWidth = width ?? 26.0;
    if (width == null && totalLetters != null) {
      if (totalLetters <= 5) {
        tileWidth = 32.0;
      } else if (totalLetters <= 7) {
        tileWidth = 28.0;
      } else if (totalLetters <= 9) {
        tileWidth = 24.0;
      } else if (totalLetters <= 12) {
        tileWidth = 21.0;
      } else {
        tileWidth = 18.0;
      }
    }
    final tileHeight = height ?? (tileWidth * 1.28);
    final radius = (tileWidth * 0.25).clamp(4.0, 8.0);

    if (isTargetRow) {
      // In target row, letters that are not clean matches are highlighted
      final isMistake = segment.type != DiffType.match;
      return LetterTile(
        char: segment.char,
        variant: isMistake ? LetterTileVariant.targetHighlight : LetterTileVariant.match,
        width: tileWidth,
        height: tileHeight,
        borderRadius: radius,
        animatePulse: isMistake,
      );
    }

    // User row
    switch (segment.type) {
      case DiffType.match:
        return LetterTile(
          char: segment.char,
          variant: LetterTileVariant.match,
          width: tileWidth,
          height: tileHeight,
          borderRadius: radius,
        );
      case DiffType.substitution:
        return LetterTile(
          char: segment.char,
          variant: LetterTileVariant.substitution,
          width: tileWidth,
          height: tileHeight,
          borderRadius: radius,
        );
      case DiffType.insertion:
        return LetterTile(
          char: segment.char,
          variant: LetterTileVariant.insertion,
          width: tileWidth,
          height: tileHeight,
          borderRadius: radius,
        );
      case DiffType.deletion:
        return LetterTile(
          char: '_',
          variant: LetterTileVariant.deletion,
          width: tileWidth,
          height: tileHeight,
          borderRadius: radius,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;
    Border? border;
    bool isStrikethrough = false;

    switch (variant) {
      case LetterTileVariant.standard:
        bgColor = AppColors.surfaceContainerLowest;
        fgColor = AppColors.onSurface;
        border = Border.all(color: AppColors.outlineVariant.withOpacity(0.5), width: 1.5);
        break;

      case LetterTileVariant.match:
        // Matching stitch_prd_app_design bg-surface-container text-on-surface
        bgColor = AppColors.surfaceContainer;
        fgColor = AppColors.onSurface;
        border = null;
        break;

      case LetterTileVariant.substitution:
        // Matching bg-error-container text-on-error-container
        bgColor = AppColors.errorContainer;
        fgColor = AppColors.onErrorContainer;
        border = Border.all(color: AppColors.error.withOpacity(0.3), width: 1.0);
        break;

      case LetterTileVariant.insertion:
        // Extra letter typed, displayed with line-through
        bgColor = AppColors.errorContainer;
        fgColor = AppColors.onErrorContainer;
        isStrikethrough = true;
        border = Border.all(color: AppColors.error.withOpacity(0.4), width: 1.0);
        break;

      case LetterTileVariant.deletion:
        // Missing letter gap in user row, red dashed/solid accent
        bgColor = AppColors.surfaceContainerHigh;
        fgColor = AppColors.error;
        border = Border.all(color: AppColors.error, width: 1.5);
        break;

      case LetterTileVariant.targetHighlight:
        // Target row correct letter highlight matching bg-primary-fixed text-primary
        bgColor = AppColors.primaryFixed;
        fgColor = AppColors.primary;
        border = Border.all(color: AppColors.primary.withOpacity(0.4), width: 1.5);
        break;
    }

    final displayText = char.toUpperCase();

    Widget tile = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: [
          if (variant == LetterTileVariant.targetHighlight)
            BoxShadow(
              color: AppColors.primary.withOpacity(0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          else if (variant == LetterTileVariant.substitution || variant == LetterTileVariant.deletion)
            BoxShadow(
              color: AppColors.error.withOpacity(0.12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Center(
        child: Text(
          displayText,
          style: (textStyle ?? AppTypography.letterTile).copyWith(
            color: fgColor,
            fontSize: height * 0.45,
            decoration: isStrikethrough ? TextDecoration.lineThrough : null,
            decorationColor: fgColor,
            decorationThickness: 2.5,
          ),
        ),
      ),
    );

    return tile;
  }
}
