import 'package:flutter/material.dart';
import 'app_colors.dart';

/// ThemeExtension providing custom component tokens conforming to docs/DESIGN.md
/// Prevents hardcoded Color(0x...), TextStyle, and shadow values in presentation/.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  // Depth & Shadows
  final List<BoxShadow> cardAmbientShadow;
  final List<BoxShadow> heroCardShadow;
  final List<BoxShadow> primaryCtaShadow;
  final List<BoxShadow> modalDialogShadow;

  // Barrier
  final Color modalBarrierColor;

  // Surfaces & Outlines
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color surfaceHighest;
  final Color borderHairline;

  // Badge Tokens
  final Color streakBadgeBg;
  final Color streakBadgeFg;
  final Color readyBadgeBg;
  final Color readyBadgeFg;

  // LetterTile Tokens
  final Color letterTileStandardBg;
  final Color letterTileStandardBorder;
  final Color letterTileStandardFg;
  final Color letterTileMatchBg;
  final Color letterTileMatchFg;
  final Color letterTileSubstitutionBg;
  final Color letterTileSubstitutionFg;
  final Color letterTileInsertionBg;
  final Color letterTileInsertionFg;
  final Color letterTileDeletionBg;
  final Color letterTileDeletionFg;
  final Color letterTileHighlightBg;
  final Color letterTileHighlightFg;

  const AppThemeExtension({
    required this.cardAmbientShadow,
    required this.heroCardShadow,
    required this.primaryCtaShadow,
    required this.modalDialogShadow,
    required this.modalBarrierColor,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.surfaceHighest,
    required this.borderHairline,
    required this.streakBadgeBg,
    required this.streakBadgeFg,
    required this.readyBadgeBg,
    required this.readyBadgeFg,
    required this.letterTileStandardBg,
    required this.letterTileStandardBorder,
    required this.letterTileStandardFg,
    required this.letterTileMatchBg,
    required this.letterTileMatchFg,
    required this.letterTileSubstitutionBg,
    required this.letterTileSubstitutionFg,
    required this.letterTileInsertionBg,
    required this.letterTileInsertionFg,
    required this.letterTileDeletionBg,
    required this.letterTileDeletionFg,
    required this.letterTileHighlightBg,
    required this.letterTileHighlightFg,
  });

  static const AppThemeExtension light = AppThemeExtension(
    cardAmbientShadow: [
      BoxShadow(
        color: Color(0x0D111C2D), // 5% Slate
        offset: Offset(0, 4),
        blurRadius: 16,
        spreadRadius: 0,
      ),
    ],
    heroCardShadow: [
      BoxShadow(
        color: Color(0x1EF59E0B), // 12% Primary Amber Tint
        offset: Offset(0, 4),
        blurRadius: 20,
        spreadRadius: -2,
      ),
    ],
    primaryCtaShadow: [
      BoxShadow(
        color: Color(0x59F59E0B), // 35% Amber Glow Drop
        offset: Offset(0, 8),
        blurRadius: 20,
        spreadRadius: -4,
      ),
    ],
    modalDialogShadow: [
      BoxShadow(
        color: Color(0x26111C2D), // 15% Deep Slate
        offset: Offset(0, 12),
        blurRadius: 32,
        spreadRadius: 0,
      ),
    ],
    modalBarrierColor: AppColors.modalBackdrop,
    surfaceCard: AppColors.pureWhite,
    surfaceElevated: AppColors.lightSurfaceContainerLow,
    surfaceHighest: AppColors.lightSurfaceContainerHigh,
    borderHairline: AppColors.lightOutlineVariant,
    streakBadgeBg: Color(0xFFFFF4E5),
    streakBadgeFg: AppColors.amber800,
    readyBadgeBg: AppColors.mint400,
    readyBadgeFg: AppColors.emerald950,
    letterTileStandardBg: AppColors.pureWhite,
    letterTileStandardBorder: AppColors.lightSurfaceContainerHigh,
    letterTileStandardFg: AppColors.lightTextPrimary,
    letterTileMatchBg: AppColors.mint400,
    letterTileMatchFg: AppColors.emerald700,
    letterTileSubstitutionBg: AppColors.coral100,
    letterTileSubstitutionFg: AppColors.red600,
    letterTileInsertionBg: AppColors.coral100,
    letterTileInsertionFg: AppColors.red600,
    letterTileDeletionBg: AppColors.coral100,
    letterTileDeletionFg: AppColors.red600,
    letterTileHighlightBg: AppColors.amber100,
    letterTileHighlightFg: AppColors.amber800,
  );

  static const AppThemeExtension dark = AppThemeExtension(
    cardAmbientShadow: [],
    heroCardShadow: [],
    primaryCtaShadow: [
      BoxShadow(
        color: Color(0x40FFB95F),
        offset: Offset(0, 4),
        blurRadius: 16,
        spreadRadius: -2,
      ),
    ],
    modalDialogShadow: [],
    modalBarrierColor: AppColors.modalBackdrop,
    surfaceCard: AppColors.darkSurfaceContainerLow,
    surfaceElevated: AppColors.darkSurfaceElevated,
    surfaceHighest: AppColors.darkSurfaceHighest,
    borderHairline: AppColors.darkBorderHairline,
    streakBadgeBg: Color(0xFF2A1700),
    streakBadgeFg: AppColors.amber300,
    readyBadgeBg: Color(0xFF003824),
    readyBadgeFg: AppColors.mint400Alt,
    letterTileStandardBg: AppColors.darkSurfaceHighest,
    letterTileStandardBorder: AppColors.darkBorderHairline,
    letterTileStandardFg: AppColors.darkTextPrimary,
    letterTileMatchBg: Color(0xFF005236),
    letterTileMatchFg: AppColors.mint400Alt,
    letterTileSubstitutionBg: Color(0xFF93000A),
    letterTileSubstitutionFg: AppColors.coral100Alt,
    letterTileInsertionBg: Color(0xFF93000A),
    letterTileInsertionFg: AppColors.coral100Alt,
    letterTileDeletionBg: Color(0xFF93000A),
    letterTileDeletionFg: AppColors.coral100Alt,
    letterTileHighlightBg: Color(0xFF613B00),
    letterTileHighlightFg: AppColors.amber100,
  );

  @override
  AppThemeExtension copyWith({
    List<BoxShadow>? cardAmbientShadow,
    List<BoxShadow>? heroCardShadow,
    List<BoxShadow>? primaryCtaShadow,
    List<BoxShadow>? modalDialogShadow,
    Color? modalBarrierColor,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? surfaceHighest,
    Color? borderHairline,
    Color? streakBadgeBg,
    Color? streakBadgeFg,
    Color? readyBadgeBg,
    Color? readyBadgeFg,
    Color? letterTileStandardBg,
    Color? letterTileStandardBorder,
    Color? letterTileStandardFg,
    Color? letterTileMatchBg,
    Color? letterTileMatchFg,
    Color? letterTileSubstitutionBg,
    Color? letterTileSubstitutionFg,
    Color? letterTileInsertionBg,
    Color? letterTileInsertionFg,
    Color? letterTileDeletionBg,
    Color? letterTileDeletionFg,
    Color? letterTileHighlightBg,
    Color? letterTileHighlightFg,
  }) {
    return AppThemeExtension(
      cardAmbientShadow: cardAmbientShadow ?? this.cardAmbientShadow,
      heroCardShadow: heroCardShadow ?? this.heroCardShadow,
      primaryCtaShadow: primaryCtaShadow ?? this.primaryCtaShadow,
      modalDialogShadow: modalDialogShadow ?? this.modalDialogShadow,
      modalBarrierColor: modalBarrierColor ?? this.modalBarrierColor,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      borderHairline: borderHairline ?? this.borderHairline,
      streakBadgeBg: streakBadgeBg ?? this.streakBadgeBg,
      streakBadgeFg: streakBadgeFg ?? this.streakBadgeFg,
      readyBadgeBg: readyBadgeBg ?? this.readyBadgeBg,
      readyBadgeFg: readyBadgeFg ?? this.readyBadgeFg,
      letterTileStandardBg: letterTileStandardBg ?? this.letterTileStandardBg,
      letterTileStandardBorder: letterTileStandardBorder ?? this.letterTileStandardBorder,
      letterTileStandardFg: letterTileStandardFg ?? this.letterTileStandardFg,
      letterTileMatchBg: letterTileMatchBg ?? this.letterTileMatchBg,
      letterTileMatchFg: letterTileMatchFg ?? this.letterTileMatchFg,
      letterTileSubstitutionBg: letterTileSubstitutionBg ?? this.letterTileSubstitutionBg,
      letterTileSubstitutionFg: letterTileSubstitutionFg ?? this.letterTileSubstitutionFg,
      letterTileInsertionBg: letterTileInsertionBg ?? this.letterTileInsertionBg,
      letterTileInsertionFg: letterTileInsertionFg ?? this.letterTileInsertionFg,
      letterTileDeletionBg: letterTileDeletionBg ?? this.letterTileDeletionBg,
      letterTileDeletionFg: letterTileDeletionFg ?? this.letterTileDeletionFg,
      letterTileHighlightBg: letterTileHighlightBg ?? this.letterTileHighlightBg,
      letterTileHighlightFg: letterTileHighlightFg ?? this.letterTileHighlightFg,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardAmbientShadow: cardAmbientShadow,
      heroCardShadow: heroCardShadow,
      primaryCtaShadow: primaryCtaShadow,
      modalDialogShadow: modalDialogShadow,
      modalBarrierColor: Color.lerp(modalBarrierColor, other.modalBarrierColor, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHighest: Color.lerp(surfaceHighest, other.surfaceHighest, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      streakBadgeBg: Color.lerp(streakBadgeBg, other.streakBadgeBg, t)!,
      streakBadgeFg: Color.lerp(streakBadgeFg, other.streakBadgeFg, t)!,
      readyBadgeBg: Color.lerp(readyBadgeBg, other.readyBadgeBg, t)!,
      readyBadgeFg: Color.lerp(readyBadgeFg, other.readyBadgeFg, t)!,
      letterTileStandardBg: Color.lerp(letterTileStandardBg, other.letterTileStandardBg, t)!,
      letterTileStandardBorder: Color.lerp(letterTileStandardBorder, other.letterTileStandardBorder, t)!,
      letterTileStandardFg: Color.lerp(letterTileStandardFg, other.letterTileStandardFg, t)!,
      letterTileMatchBg: Color.lerp(letterTileMatchBg, other.letterTileMatchBg, t)!,
      letterTileMatchFg: Color.lerp(letterTileMatchFg, other.letterTileMatchFg, t)!,
      letterTileSubstitutionBg: Color.lerp(letterTileSubstitutionBg, other.letterTileSubstitutionBg, t)!,
      letterTileSubstitutionFg: Color.lerp(letterTileSubstitutionFg, other.letterTileSubstitutionFg, t)!,
      letterTileInsertionBg: Color.lerp(letterTileInsertionBg, other.letterTileInsertionBg, t)!,
      letterTileInsertionFg: Color.lerp(letterTileInsertionFg, other.letterTileInsertionFg, t)!,
      letterTileDeletionBg: Color.lerp(letterTileDeletionBg, other.letterTileDeletionBg, t)!,
      letterTileDeletionFg: Color.lerp(letterTileDeletionFg, other.letterTileDeletionFg, t)!,
      letterTileHighlightBg: Color.lerp(letterTileHighlightBg, other.letterTileHighlightBg, t)!,
      letterTileHighlightFg: Color.lerp(letterTileHighlightFg, other.letterTileHighlightFg, t)!,
    );
  }
}
