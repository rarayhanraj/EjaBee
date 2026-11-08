import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../providers/game_providers.dart';
import '../widgets/bee_mascot.dart';
import '../widgets/bento_card.dart';
import 'play_selection_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

/// Home Screen conforming to Modern Clean Educational Bento & FigCraft home_screen.png
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _dismissedError = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeExt = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final readinessAsync = ref.watch(audioReadinessStatusProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 24.0
                      ? constraints.maxHeight - 24.0
                      : constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // System Audio Issue Banner (Dismissible, only if error occurs)
                      if (!_dismissedError && readinessAsync.hasError) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12.0),
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded, color: colorScheme.error, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Kendala sistem audio: ${readinessAsync.error}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: colorScheme.onErrorContainer,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => setState(() => _dismissedError = true),
                      ),
                    ],
                  ),
                ),
              ],

              const Spacer(flex: 2),

              // 1. Hero Mascot & Identity Section (Clean, without streak or subtext)
              Center(
                child: Column(
                  children: [
                    // Avatar Lebah Bulat 176dp di atas latar krem bundar
                    Container(
                      width: 176.0,
                      height: 176.0,
                      decoration: BoxDecoration(
                        color: themeExt.avatarCircleBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: BeeMascot(size: 112.0),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Judul: EjaBee (28sp bold)
                    Text(
                      'EjaBee',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontSize: 28.0,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              // 2. Main CTA: Bento Card Hero "Mulai"
              BentoCard(
                variant: BentoCardVariant.hero,
                borderRadius: 32.0,
                backgroundColor: themeExt.heroCtaBg,
                customShadows: themeExt.primaryCtaShadow,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      transitionDuration: const Duration(
                        milliseconds: AppConstants.screenTransitionDurationMs,
                      ),
                      pageBuilder: (_, animation, __) => FadeTransition(
                        opacity: animation,
                        child: const PlaySelectionScreen(),
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    // Play icon in circular container (48dp, high contrast)
                    Container(
                      width: 48.0,
                      height: 48.0,
                      decoration: BoxDecoration(
                        color: themeExt.heroCtaIconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 32.0,
                        color: themeExt.heroCtaIconFg,
                      ),
                    ),
                    const SizedBox(width: 16.0),

                    // Headline text "Mulai"
                    Expanded(
                      child: Text(
                        'Mulai',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 22.0,
                          fontWeight: FontWeight.w800,
                          color: themeExt.heroCtaFg,
                        ),
                      ),
                    ),

                    // Chevron circle container
                    Container(
                      width: 36.0,
                      height: 36.0,
                      decoration: BoxDecoration(
                        color: themeExt.heroCtaArrowBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 20.0,
                        color: themeExt.heroCtaFg,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14.0),

              // 3. 2-Column Bento Grid: Pengaturan (kiri) & Statistik (kanan)
              Row(
                children: [
                  // Kartu Pengaturan di sebelah kiri
                  Expanded(
                    child: BentoCard(
                      variant: BentoCardVariant.squareHalf,
                      height: 116.0,
                      borderRadius: 32.0,
                      padding: const EdgeInsets.all(16.0),
                      onTap: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            transitionDuration: const Duration(
                              milliseconds: AppConstants.screenTransitionDurationMs,
                            ),
                            pageBuilder: (_, animation, __) => FadeTransition(
                              opacity: animation,
                              child: const SettingsScreen(),
                            ),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44.0,
                              height: 44.0,
                              decoration: BoxDecoration(
                                color: themeExt.settingsOrbBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                size: 24.0,
                                color: themeExt.settingsOrbFg,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Text(
                              'Pengaturan',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),

                  // Kartu Statistik di sebelah kanan
                  Expanded(
                    child: BentoCard(
                      variant: BentoCardVariant.squareHalf,
                      height: 116.0,
                      borderRadius: 32.0,
                      padding: const EdgeInsets.all(16.0),
                      onTap: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            transitionDuration: const Duration(
                              milliseconds: AppConstants.screenTransitionDurationMs,
                            ),
                            pageBuilder: (_, animation, __) => FadeTransition(
                              opacity: animation,
                              child: const StatisticsScreen(),
                            ),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 44.0,
                              height: 44.0,
                              decoration: BoxDecoration(
                                color: themeExt.statOrbBg,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.bar_chart_rounded,
                                size: 24.0,
                                color: themeExt.statOrbFg,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Text(
                              'Statistik',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  },
),
),
);
  }
}
