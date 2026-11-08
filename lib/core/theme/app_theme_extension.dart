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

  // Home Screen Mascot & Bento Tokens
  final Color avatarCircleBg;
  final Color mascotStripeColor;
  final Color mascotWingColor;
  final Color mascotBadgeBg;
  final Color mascotBadgeFg;
  final Color heroCtaBg;
  final Color heroCtaFg;
  final Color heroCtaIconBg;
  final Color heroCtaIconFg;
  final Color heroCtaArrowBg;
  final Color statOrbBg;
  final Color statOrbFg;
  final Color settingsOrbBg;
  final Color settingsOrbFg;
  final Color audioTestPillBg;
  final Color audioTestPillFg;

  // Mode & Level Selection Tokens
  final Color stepperPillBg;
  final Color stepperPillFg;
  final Color peachOrbBg;
  final Color peachOrbFg;
  final Color mintOrbBg;
  final Color mintOrbFg;
  final Color peachBubbleBg;
  final Color mintBubbleBg;
  final Color forwardArrowBg;
  final Color forwardArrowFg;

  // Level Selection Tokens
  final Color coralOrbBg;
  final Color coralOrbFg;
  final Color easyBadgeBg;
  final Color easyBadgeFg;
  final Color mediumBadgeBg;
  final Color mediumBadgeFg;
  final Color hardBadgeBg;
  final Color hardBadgeFg;
  final Color selectedCardBg;
  final Color selectedCardBorder;
  final Color unselectedRadioBg;

  // Stats Screen Tokens
  final Color statsWrongBar;
  final Color statsWrongFg;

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
    required this.avatarCircleBg,
    required this.mascotStripeColor,
    required this.mascotWingColor,
    required this.mascotBadgeBg,
    required this.mascotBadgeFg,
    required this.heroCtaBg,
    required this.heroCtaFg,
    required this.heroCtaIconBg,
    required this.heroCtaIconFg,
    required this.heroCtaArrowBg,
    required this.statOrbBg,
    required this.statOrbFg,
    required this.settingsOrbBg,
    required this.settingsOrbFg,
    required this.audioTestPillBg,
    required this.audioTestPillFg,
    required this.stepperPillBg,
    required this.stepperPillFg,
    required this.peachOrbBg,
    required this.peachOrbFg,
    required this.mintOrbBg,
    required this.mintOrbFg,
    required this.peachBubbleBg,
    required this.mintBubbleBg,
    required this.forwardArrowBg,
    required this.forwardArrowFg,
    required this.coralOrbBg,
    required this.coralOrbFg,
    required this.easyBadgeBg,
    required this.easyBadgeFg,
    required this.mediumBadgeBg,
    required this.mediumBadgeFg,
    required this.hardBadgeBg,
    required this.hardBadgeFg,
    required this.selectedCardBg,
    required this.selectedCardBorder,
    required this.unselectedRadioBg,
    required this.statsWrongBar,
    required this.statsWrongFg,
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
    avatarCircleBg: Color(0xFFF5E6D3),
    mascotStripeColor: AppColors.lightTextPrimary,
    mascotWingColor: Color(0x80D8E3FB),
    mascotBadgeBg: AppColors.mint400,
    mascotBadgeFg: AppColors.emerald950,
    heroCtaBg: AppColors.primary,
    heroCtaFg: Color(0xFF613B00),
    heroCtaIconBg: Color(0xFFFFF4E5),
    heroCtaIconFg: Color(0xFF613B00),
    heroCtaArrowBg: Color(0x1F000000),
    statOrbBg: AppColors.purple100,
    statOrbFg: AppColors.purple600,
    settingsOrbBg: AppColors.lightSurfaceContainerHigh,
    settingsOrbFg: Color(0xFF435E91),
    audioTestPillBg: AppColors.lightSurfaceContainer,
    audioTestPillFg: AppColors.lightTextPrimary,
    stepperPillBg: AppColors.lightSurfaceContainer,
    stepperPillFg: AppColors.lightTextPrimary,
    peachOrbBg: AppColors.amber100,
    peachOrbFg: AppColors.amber900,
    mintOrbBg: AppColors.mint400,
    mintOrbFg: AppColors.emerald950,
    peachBubbleBg: Color(0x33FFDDB8),
    mintBubbleBg: Color(0x406CF8BB),
    forwardArrowBg: AppColors.lightSurfaceContainerLow,
    forwardArrowFg: AppColors.lightTextPrimary,
    coralOrbBg: AppColors.coral100,
    coralOrbFg: AppColors.red600,
    easyBadgeBg: Color(0xFFD4FBE8),
    easyBadgeFg: AppColors.emerald700,
    mediumBadgeBg: Color(0xFFFFE8D1),
    mediumBadgeFg: AppColors.amber800,
    hardBadgeBg: Color(0xFFFFE2E2),
    hardBadgeFg: AppColors.red600,
    selectedCardBg: Color(0xFFF0F4FF),
    selectedCardBorder: AppColors.primary,
    unselectedRadioBg: AppColors.lightSurfaceContainer,
    statsWrongBar: Color(0xFFEF4444),
    statsWrongFg: Color(0xFFDC2626),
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
    avatarCircleBg: AppColors.darkSurfaceElevated,
    mascotStripeColor: AppColors.darkCanvas,
    mascotWingColor: Color(0x66CFBCFF),
    mascotBadgeBg: Color(0xFF005236),
    mascotBadgeFg: AppColors.mint400Alt,
    heroCtaBg: AppColors.amber300,
    heroCtaFg: Color(0xFF452B00),
    heroCtaIconBg: Color(0xFF2A1700),
    heroCtaIconFg: AppColors.amber300,
    heroCtaArrowBg: Color(0x33000000),
    statOrbBg: Color(0xFF332059),
    statOrbFg: AppColors.purple200,
    settingsOrbBg: Color(0xFF1D2D44),
    settingsOrbFg: Color(0xFFA3C2F7),
    audioTestPillBg: AppColors.darkSurfaceElevated,
    audioTestPillFg: AppColors.darkTextPrimary,
    stepperPillBg: AppColors.darkSurfaceElevated,
    stepperPillFg: AppColors.darkTextPrimary,
    peachOrbBg: Color(0xFF452B00),
    peachOrbFg: AppColors.amber300,
    mintOrbBg: Color(0xFF005236),
    mintOrbFg: AppColors.mint400Alt,
    peachBubbleBg: Color(0x1AFFB95F),
    mintBubbleBg: Color(0x1A6FFBBE),
    forwardArrowBg: AppColors.darkSurfaceHighest,
    forwardArrowFg: AppColors.darkTextPrimary,
    coralOrbBg: Color(0xFF4D0005),
    coralOrbFg: AppColors.coral100Alt,
    easyBadgeBg: Color(0xFF003824),
    easyBadgeFg: AppColors.mint400Alt,
    mediumBadgeBg: Color(0xFF332415),
    mediumBadgeFg: AppColors.amber300,
    hardBadgeBg: Color(0xFF4D0005),
    hardBadgeFg: AppColors.coral100Alt,
    selectedCardBg: Color(0xFF242D3D),
    selectedCardBorder: AppColors.amber300,
    unselectedRadioBg: AppColors.darkSurfaceHighest,
    statsWrongBar: Color(0xFFFF7A7A),
    statsWrongFg: Color(0xFFFF7A7A),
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
    Color? avatarCircleBg,
    Color? mascotStripeColor,
    Color? mascotWingColor,
    Color? mascotBadgeBg,
    Color? mascotBadgeFg,
    Color? heroCtaBg,
    Color? heroCtaFg,
    Color? heroCtaIconBg,
    Color? heroCtaIconFg,
    Color? heroCtaArrowBg,
    Color? statOrbBg,
    Color? statOrbFg,
    Color? settingsOrbBg,
    Color? settingsOrbFg,
    Color? audioTestPillBg,
    Color? audioTestPillFg,
    Color? stepperPillBg,
    Color? stepperPillFg,
    Color? peachOrbBg,
    Color? peachOrbFg,
    Color? mintOrbBg,
    Color? mintOrbFg,
    Color? peachBubbleBg,
    Color? mintBubbleBg,
    Color? forwardArrowBg,
    Color? forwardArrowFg,
    Color? coralOrbBg,
    Color? coralOrbFg,
    Color? easyBadgeBg,
    Color? easyBadgeFg,
    Color? mediumBadgeBg,
    Color? mediumBadgeFg,
    Color? hardBadgeBg,
    Color? hardBadgeFg,
    Color? selectedCardBg,
    Color? selectedCardBorder,
    Color? unselectedRadioBg,
    Color? statsWrongBar,
    Color? statsWrongFg,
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
      avatarCircleBg: avatarCircleBg ?? this.avatarCircleBg,
      mascotStripeColor: mascotStripeColor ?? this.mascotStripeColor,
      mascotWingColor: mascotWingColor ?? this.mascotWingColor,
      mascotBadgeBg: mascotBadgeBg ?? this.mascotBadgeBg,
      mascotBadgeFg: mascotBadgeFg ?? this.mascotBadgeFg,
      heroCtaBg: heroCtaBg ?? this.heroCtaBg,
      heroCtaFg: heroCtaFg ?? this.heroCtaFg,
      heroCtaIconBg: heroCtaIconBg ?? this.heroCtaIconBg,
      heroCtaIconFg: heroCtaIconFg ?? this.heroCtaIconFg,
      heroCtaArrowBg: heroCtaArrowBg ?? this.heroCtaArrowBg,
      statOrbBg: statOrbBg ?? this.statOrbBg,
      statOrbFg: statOrbFg ?? this.statOrbFg,
      settingsOrbBg: settingsOrbBg ?? this.settingsOrbBg,
      settingsOrbFg: settingsOrbFg ?? this.settingsOrbFg,
      audioTestPillBg: audioTestPillBg ?? this.audioTestPillBg,
      audioTestPillFg: audioTestPillFg ?? this.audioTestPillFg,
      stepperPillBg: stepperPillBg ?? this.stepperPillBg,
      stepperPillFg: stepperPillFg ?? this.stepperPillFg,
      peachOrbBg: peachOrbBg ?? this.peachOrbBg,
      peachOrbFg: peachOrbFg ?? this.peachOrbFg,
      mintOrbBg: mintOrbBg ?? this.mintOrbBg,
      mintOrbFg: mintOrbFg ?? this.mintOrbFg,
      peachBubbleBg: peachBubbleBg ?? this.peachBubbleBg,
      mintBubbleBg: mintBubbleBg ?? this.mintBubbleBg,
      forwardArrowBg: forwardArrowBg ?? this.forwardArrowBg,
      forwardArrowFg: forwardArrowFg ?? this.forwardArrowFg,
      coralOrbBg: coralOrbBg ?? this.coralOrbBg,
      coralOrbFg: coralOrbFg ?? this.coralOrbFg,
      easyBadgeBg: easyBadgeBg ?? this.easyBadgeBg,
      easyBadgeFg: easyBadgeFg ?? this.easyBadgeFg,
      mediumBadgeBg: mediumBadgeBg ?? this.mediumBadgeBg,
      mediumBadgeFg: mediumBadgeFg ?? this.mediumBadgeFg,
      hardBadgeBg: hardBadgeBg ?? this.hardBadgeBg,
      hardBadgeFg: hardBadgeFg ?? this.hardBadgeFg,
      selectedCardBg: selectedCardBg ?? this.selectedCardBg,
      selectedCardBorder: selectedCardBorder ?? this.selectedCardBorder,
      unselectedRadioBg: unselectedRadioBg ?? this.unselectedRadioBg,
      statsWrongBar: statsWrongBar ?? this.statsWrongBar,
      statsWrongFg: statsWrongFg ?? this.statsWrongFg,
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
      avatarCircleBg: Color.lerp(avatarCircleBg, other.avatarCircleBg, t)!,
      mascotStripeColor: Color.lerp(mascotStripeColor, other.mascotStripeColor, t)!,
      mascotWingColor: Color.lerp(mascotWingColor, other.mascotWingColor, t)!,
      mascotBadgeBg: Color.lerp(mascotBadgeBg, other.mascotBadgeBg, t)!,
      mascotBadgeFg: Color.lerp(mascotBadgeFg, other.mascotBadgeFg, t)!,
      heroCtaBg: Color.lerp(heroCtaBg, other.heroCtaBg, t)!,
      heroCtaFg: Color.lerp(heroCtaFg, other.heroCtaFg, t)!,
      heroCtaIconBg: Color.lerp(heroCtaIconBg, other.heroCtaIconBg, t)!,
      heroCtaIconFg: Color.lerp(heroCtaIconFg, other.heroCtaIconFg, t)!,
      heroCtaArrowBg: Color.lerp(heroCtaArrowBg, other.heroCtaArrowBg, t)!,
      statOrbBg: Color.lerp(statOrbBg, other.statOrbBg, t)!,
      statOrbFg: Color.lerp(statOrbFg, other.statOrbFg, t)!,
      settingsOrbBg: Color.lerp(settingsOrbBg, other.settingsOrbBg, t)!,
      settingsOrbFg: Color.lerp(settingsOrbFg, other.settingsOrbFg, t)!,
      audioTestPillBg: Color.lerp(audioTestPillBg, other.audioTestPillBg, t)!,
      audioTestPillFg: Color.lerp(audioTestPillFg, other.audioTestPillFg, t)!,
      stepperPillBg: Color.lerp(stepperPillBg, other.stepperPillBg, t)!,
      stepperPillFg: Color.lerp(stepperPillFg, other.stepperPillFg, t)!,
      peachOrbBg: Color.lerp(peachOrbBg, other.peachOrbBg, t)!,
      peachOrbFg: Color.lerp(peachOrbFg, other.peachOrbFg, t)!,
      mintOrbBg: Color.lerp(mintOrbBg, other.mintOrbBg, t)!,
      mintOrbFg: Color.lerp(mintOrbFg, other.mintOrbFg, t)!,
      peachBubbleBg: Color.lerp(peachBubbleBg, other.peachBubbleBg, t)!,
      mintBubbleBg: Color.lerp(mintBubbleBg, other.mintBubbleBg, t)!,
      forwardArrowBg: Color.lerp(forwardArrowBg, other.forwardArrowBg, t)!,
      forwardArrowFg: Color.lerp(forwardArrowFg, other.forwardArrowFg, t)!,
      coralOrbBg: Color.lerp(coralOrbBg, other.coralOrbBg, t)!,
      coralOrbFg: Color.lerp(coralOrbFg, other.coralOrbFg, t)!,
      easyBadgeBg: Color.lerp(easyBadgeBg, other.easyBadgeBg, t)!,
      easyBadgeFg: Color.lerp(easyBadgeFg, other.easyBadgeFg, t)!,
      mediumBadgeBg: Color.lerp(mediumBadgeBg, other.mediumBadgeBg, t)!,
      mediumBadgeFg: Color.lerp(mediumBadgeFg, other.mediumBadgeFg, t)!,
      hardBadgeBg: Color.lerp(hardBadgeBg, other.hardBadgeBg, t)!,
      hardBadgeFg: Color.lerp(hardBadgeFg, other.hardBadgeFg, t)!,
      selectedCardBg: Color.lerp(selectedCardBg, other.selectedCardBg, t)!,
      selectedCardBorder: Color.lerp(selectedCardBorder, other.selectedCardBorder, t)!,
      unselectedRadioBg: Color.lerp(unselectedRadioBg, other.unselectedRadioBg, t)!,
      statsWrongBar: Color.lerp(statsWrongBar, other.statsWrongBar, t)!,
      statsWrongFg: Color.lerp(statsWrongFg, other.statsWrongFg, t)!,
    );
  }
}
