import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../domain/entities/game_session.dart';
import '../providers/game_providers.dart';
import 'level_selection_screen.dart';

/// Step 1: Mode Selection Screen conforming to Modern Clean Educational Bento & FigCraft
class PlaySelectionScreen extends ConsumerWidget {
  const PlaySelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. App Bar Header (Back button + Centered Title)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Row(
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: themeExt.surfaceCard,
                      shape: BoxShape.circle,
                      border: Border.all(color: themeExt.borderHairline, width: 1.0),
                      boxShadow: themeExt.cardAmbientShadow,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, size: 20.0),
                      color: colorScheme.onSurface,
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Pilih Mode',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 20.0,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 44.0), // Symmetry placeholder
                ],
              ),
            ),

            // 2. Vertically Centered Mode Cards (Optically balanced)
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 56.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Bento Card: Mode Ketik
                      _ModeSelectionCard(
                        title: 'Mode Ketik',
                        subtitle: 'Susun huruf satu per satu',
                        icon: Icons.keyboard_rounded,
                        orbBg: themeExt.peachOrbBg,
                        orbFg: themeExt.peachOrbFg,
                        bubbleBg: themeExt.peachBubbleBg,
                        onTap: () {
                          ref.read(selectedModeProvider.notifier).state = GameMode.type;
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: const Duration(
                                milliseconds: AppConstants.screenTransitionDurationMs,
                              ),
                              pageBuilder: (_, animation, __) => FadeTransition(
                                opacity: animation,
                                child: const LevelSelectionScreen(mode: GameMode.type),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 18.0),

                      // Bento Card: Pilihan Ganda
                      _ModeSelectionCard(
                        title: 'Pilihan Ganda',
                        subtitle: 'Tebak ejaan yang paling tepat',
                        icon: Icons.grid_view_rounded,
                        orbBg: themeExt.mintOrbBg,
                        orbFg: themeExt.mintOrbFg,
                        bubbleBg: themeExt.mintBubbleBg,
                        onTap: () {
                          ref.read(selectedModeProvider.notifier).state = GameMode.choice;
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: const Duration(
                                milliseconds: AppConstants.screenTransitionDurationMs,
                              ),
                              pageBuilder: (_, animation, __) => FadeTransition(
                                opacity: animation,
                                child: const LevelSelectionScreen(mode: GameMode.choice),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive Mode Selection Bento Card with right-side circular decorative bubble
class _ModeSelectionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color orbBg;
  final Color orbFg;
  final Color bubbleBg;
  final VoidCallback onTap;

  const _ModeSelectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.orbBg,
    required this.orbFg,
    required this.bubbleBg,
    required this.onTap,
  });

  @override
  State<_ModeSelectionCard> createState() => _ModeSelectionCardState();
}

class _ModeSelectionCardState extends State<_ModeSelectionCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: themeExt.surfaceCard,
            borderRadius: BorderRadius.circular(32.0),
            border: Border.all(color: themeExt.borderHairline, width: 1.0),
            boxShadow: _isPressed ? const [] : themeExt.cardAmbientShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Decorative Circular Watermark Bubble on Right Edge
              Positioned(
                right: -25.0,
                top: -10.0,
                bottom: -10.0,
                child: Container(
                  width: 130.0,
                  decoration: BoxDecoration(
                    color: widget.bubbleBg,
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              // Main Row Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                child: Row(
                  children: [
                    // Large 64dp Circular Orb
                    Container(
                      width: 64.0,
                      height: 64.0,
                      decoration: BoxDecoration(
                        color: widget.orbBg,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          widget.icon,
                          size: 32.0,
                          color: widget.orbFg,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0),

                    // Title & Subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 20.0,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            widget.subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 14.0,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12.0),

                    // Circular 40dp Forward Arrow Button
                    Container(
                      width: 40.0,
                      height: 40.0,
                      decoration: BoxDecoration(
                        color: themeExt.forwardArrowBg,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 20.0,
                          color: themeExt.forwardArrowFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
