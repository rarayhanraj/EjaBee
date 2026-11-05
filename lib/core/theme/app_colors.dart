import 'package:flutter/material.dart';

/// Design tokens for Modern Clean Educational Bento from docs/DESIGN.md
/// Tier 1 Primitive & Tier 2 Semantic Hex codes verbatim.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Tier 1: Primitive Palette
  // ---------------------------------------------------------------------------

  // Amber / Gold
  static const Color amber500 = Color(0xFFF59E0B); // Brand Hero
  static const Color amber300 = Color(0xFFFFB95F); // Light Accent / Dark Primary
  static const Color amber100 = Color(0xFFFFDDB8); // Soft Tint / Container
  static const Color amber800 = Color(0xFF855300); // Deep Warm Gold
  static const Color amber900 = Color(0xFF613B00); // Dark Amber Contrast
  static const Color amber950 = Color(0xFF2A1700); // Deepest Brown

  // Purple / Lilac (Audio & Phonetics)
  static const Color purple600 = Color(0xFF6D3BD7); // Audio Accent
  static const Color purple100 = Color(0xFFE9DDFF); // Audio Chip Background
  static const Color purple50 = Color(0xFFF0E8FF); // Audio Surface Soft
  static const Color purple200 = Color(0xFFCFBCFF); // Dark Audio Primary
  static const Color purple950 = Color(0xFF23005C); // Deep Purple Text

  // Emerald / Mint (Success & Accuracy)
  static const Color mint400 = Color(0xFF6CF8BB); // Success & Ready Badge
  static const Color mint400Alt = Color(0xFF6FFBBE); // Dark Tertiary
  static const Color emerald500 = Color(0xFF00A572); // Active Green
  static const Color emerald700 = Color(0xFF00714D); // On-Success Text Light
  static const Color emerald950 = Color(0xFF002113); // Deep Green Contrast
  static const Color emeraldDarkOnTertiary = Color(0xFF003824);
  static const Color emeraldDarkContainer = Color(0xFF005236);

  // Coral / Red (Error & Correction)
  static const Color coral100 = Color(0xFFFFD8D8); // Error Container / Gap
  static const Color coral100Alt = Color(0xFFFFDAD6);
  static const Color red600 = Color(0xFFBA1A1A); // Error Icon & Boundary
  static const Color red600Alt = Color(0xFFDC2626);
  static const Color red950 = Color(0xFF410002); // On-Error Text
  static const Color red950Alt = Color(0xFF690005);
  static const Color darkRedPrimary = Color(0xFFFFB4AB);
  static const Color darkRedContainer = Color(0xFF93000A);

  // Neutrals (Light Canvas & Text)
  static const Color lightCanvas = Color(0xFFF9F9FF); // Soft Canvas
  static const Color pureWhite = Color(0xFFFFFFFF); // Elevated Surface Card
  static const Color lightSurfaceContainerLow = Color(0xFFF0F3FF); // Tonal Chip Container
  static const Color lightSurfaceContainer = Color(0xFFE7EEFF); // Tonal Button Fill
  static const Color lightSurfaceContainerHigh = Color(0xFFD8E3FB); // Track Background / Border
  static const Color lightTextPrimary = Color(0xFF111C2D); // Deep Slate
  static const Color lightTextSecondary = Color(0xFF534434); // Warm Charcoal
  static const Color lightOutline = Color(0xFF79747E); // Muted Outline
  static const Color lightOutlineVariant = Color(0xFFE2E8F0); // Subtle Border
  static const Color modalBackdrop = Color(0x99263143); // Deep Slate Backdrop (60% Opacity)

  // Neutrals (Dark Canvas & Surfaces)
  static const Color darkCanvas = Color(0xFF0F141C); // Dark Canvas
  static const Color darkSurfaceLowest = Color(0xFF141A24);
  static const Color darkSurfaceContainerLow = Color(0xFF1F293D); // Card Base (Enhanced Contrast)
  static const Color darkSurfaceElevated = Color(0xFF2A364E); // Modals, Buttons & Dialogs
  static const Color darkSurfaceHighest = Color(0xFF354461); // Letter Tiles & Inputs
  static const Color darkBorderHairline = Color(0xFF45556F); // Clear Dark Border
  static const Color darkOutline = Color(0xFF8192A8);
  static const Color darkTextPrimary = Color(0xFFE6EDF8); // Dark Text Primary
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Dark Text Secondary

  // ---------------------------------------------------------------------------
  // Tier 2: Semantic Roles (Defaulting to Light Palette for Backward Compatibility)
  // ---------------------------------------------------------------------------
  static const Color primary = amber500;
  static const Color onPrimary = pureWhite;
  static const Color primaryContainer = amber100;
  static const Color onPrimaryContainer = amber900;

  static const Color secondary = purple600;
  static const Color onSecondary = pureWhite;
  static const Color secondaryContainer = purple100;
  static const Color onSecondaryContainer = purple950;

  static const Color tertiary = emerald700;
  static const Color onTertiary = pureWhite;
  static const Color tertiaryContainer = mint400;
  static const Color onTertiaryContainer = emerald950;

  static const Color error = red600;
  static const Color onError = pureWhite;
  static const Color errorContainer = coral100;
  static const Color onErrorContainer = red950;

  static const Color surface = lightCanvas;
  static const Color onSurface = lightTextPrimary;
  static const Color onSurfaceVariant = lightTextSecondary;
  static const Color surfaceContainerLowest = pureWhite;
  static const Color surfaceContainerLow = lightSurfaceContainerLow;
  static const Color surfaceContainer = lightSurfaceContainer;
  static const Color surfaceContainerHigh = lightSurfaceContainerHigh;
  static const Color surfaceContainerHighest = lightSurfaceContainerHigh;
  static const Color outline = lightOutline;
  static const Color outlineVariant = lightOutlineVariant;

  // Additional Tonal Aliases used by widgets
  static const Color primaryFixed = amber100;
  static const Color primaryFixedDim = amber300;
  static const Color onPrimaryFixed = amber900;
  static const Color onPrimaryFixedVariant = amber800;

  static const Color secondaryFixed = purple100;
  static const Color secondaryFixedDim = purple200;
  static const Color onSecondaryFixed = purple950;
  static const Color onSecondaryFixedVariant = purple950;

  static const Color tertiaryFixed = mint400;
  static const Color tertiaryFixedDim = mint400Alt;
  static const Color onTertiaryFixed = emerald950;
  static const Color onTertiaryFixedVariant = emeraldDarkContainer;

  static const Color inverseSurface = Color(0xFF263143);
  static const Color inverseOnSurface = darkTextPrimary;
}
