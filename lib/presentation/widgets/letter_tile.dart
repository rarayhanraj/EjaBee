import 'package:flutter/material.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/logic/letter_diff_aligner.dart';

/// Visual style variant for LetterTile conforming to docs/DESIGN.md §9.3
enum LetterTileVariant {
  /// Standard neutral tile
  standard,

  /// Exact match between user input and target word (Mint)
  match,

  /// Wrong letter substituted by user (Coral)
  substitution,

  /// Extra unnecessary letter inserted by user (strikethrough)
  insertion,

  /// Missing letter gap in user row (rendered as '_')
  deletion,

  /// Correct letter in target row corresponding to user error (highlighted Amber)
  targetHighlight,
}

/// Tactile letter tile widget for spelling verification and dual-row diff alignment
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
    this.width = 36.0,
    this.height = 48.0,
    this.borderRadius = 12.0,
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
    // Adaptive width so long words fit cleanly within screen width
    double tileWidth = width ?? 36.0;
    if (width == null && totalLetters != null) {
      if (totalLetters <= 5) {
        tileWidth = 40.0;
      } else if (totalLetters <= 7) {
        tileWidth = 36.0;
      } else if (totalLetters <= 9) {
        tileWidth = 32.0;
      } else if (totalLetters <= 11) {
        tileWidth = 28.0;
      } else {
        tileWidth = 24.0;
      }
    }
    const tileHeight = 48.0; // Fixed 48dp height per DESIGN.md §9.3
    const radius = 12.0; // Fixed 12dp radius per DESIGN.md §9.3

    if (isTargetRow) {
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
    final theme = Theme.of(context);
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    Color bgColor;
    Color fgColor;
    Border? border;
    bool isStrikethrough = false;

    switch (variant) {
      case LetterTileVariant.standard:
        bgColor = themeExt.letterTileStandardBg;
        fgColor = themeExt.letterTileStandardFg;
        border = Border.all(color: themeExt.letterTileStandardBorder, width: 1.5);
        break;

      case LetterTileVariant.match:
        bgColor = themeExt.letterTileMatchBg;
        fgColor = themeExt.letterTileMatchFg;
        border = null;
        break;

      case LetterTileVariant.substitution:
        bgColor = themeExt.letterTileSubstitutionBg;
        fgColor = themeExt.letterTileSubstitutionFg;
        border = Border.all(color: themeExt.letterTileSubstitutionFg.withValues(alpha: 0.3), width: 1.0);
        break;

      case LetterTileVariant.insertion:
        bgColor = themeExt.letterTileInsertionBg;
        fgColor = themeExt.letterTileInsertionFg;
        isStrikethrough = true;
        border = Border.all(color: themeExt.letterTileInsertionFg.withValues(alpha: 0.4), width: 1.0);
        break;

      case LetterTileVariant.deletion:
        bgColor = themeExt.letterTileDeletionBg;
        fgColor = themeExt.letterTileDeletionFg;
        border = Border.all(color: themeExt.letterTileDeletionFg, width: 1.5);
        break;

      case LetterTileVariant.targetHighlight:
        bgColor = themeExt.letterTileHighlightBg;
        fgColor = themeExt.letterTileHighlightFg;
        border = Border.all(color: themeExt.letterTileHighlightFg.withValues(alpha: 0.4), width: 1.5);
        break;
    }

    final displayText = char.toUpperCase();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: [
          if (variant == LetterTileVariant.targetHighlight)
            BoxShadow(
              color: fgColor.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          else if (variant == LetterTileVariant.substitution || variant == LetterTileVariant.deletion)
            BoxShadow(
              color: fgColor.withValues(alpha: 0.12),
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
            fontSize: (height * 0.45).clamp(16.0, 22.0),
            decoration: isStrikethrough ? TextDecoration.lineThrough : null,
            decorationColor: fgColor,
            decorationThickness: 2.5,
          ),
        ),
      ),
    );
  }
}
