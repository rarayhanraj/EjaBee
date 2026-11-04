import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../services/audio_readiness_service.dart';
import '../providers/game_providers.dart';
import '../widgets/bee_mascot.dart';
import '../widgets/bento_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/tts_offline_guidance_dialog.dart';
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

    final statsAsync = ref.watch(overallStatsProvider);
    final readinessAsync = ref.watch(audioReadinessStatusProvider);
    final selectedLevel = ref.watch(selectedLevelProvider);
    final datasetAsync = ref.watch(learningDatasetProvider);

    final int wordCount = datasetAsync.maybeWhen(
      data: (words) => words.isNotEmpty ? words.length : 120,
      orElse: () => 120,
    );

    final String levelDisplay = switch (selectedLevel.name) {
      'easy' => 'Tingkat Mudah',
      'medium' => 'Tingkat Menengah',
      'hard' => 'Tingkat Sulit',
      _ => 'Tingkat Menengah',
    };

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // System Audio Issue Banner (Dismissible)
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

              // 1. Top Header Bar: Streak Badge & Status Pill
              statsAsync.maybeWhen(
                data: (stats) {
                  final streak = stats['streak_days'] as int? ?? 5;
                  return _buildHeaderBar(context, themeExt, streak, readinessAsync);
                },
                orElse: () => _buildHeaderBar(context, themeExt, 5, readinessAsync),
              ),

              const SizedBox(height: 24.0),

              // 2. Hero Mascot & Identity Section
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
                    const SizedBox(height: 6.0),

                    // Subjudul: Tingkat Menengah • 120 Kata
                    Text.rich(
                      TextSpan(
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                        children: [
                          TextSpan(text: levelDisplay),
                          const TextSpan(text: ' • '),
                          TextSpan(
                            text: '$wordCount Kata',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28.0),

              // 3. Main CTA: Bento Card Hero "Mulai"
              BentoCard(
                variant: BentoCardVariant.hero,
                borderRadius: 32.0,
                backgroundColor: themeExt.heroCtaBg,
                customShadows: themeExt.primaryCtaShadow,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
                onTap: () {
                  HapticFeedback.lightImpact();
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
                    // Play icon in circular cream container (48dp)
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
                        color: themeExt.heroCtaFg,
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

              const SizedBox(height: 12.0),

              // 4. 2-Column Bento Grid: Statistik & Pengaturan
              Row(
                children: [
                  // Kartu Statistik (167dp x 116dp, radius 32dp)
                  Expanded(
                    child: BentoCard(
                      variant: BentoCardVariant.squareHalf,
                      height: 116.0,
                      borderRadius: 32.0,
                      padding: const EdgeInsets.all(16.0),
                      onTap: () {
                        HapticFeedback.lightImpact();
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),

                  // Kartu Pengaturan (167dp x 116dp, radius 32dp)
                  Expanded(
                    child: BentoCard(
                      variant: BentoCardVariant.squareHalf,
                      height: 116.0,
                      borderRadius: 32.0,
                      padding: const EdgeInsets.all(16.0),
                      onTap: () {
                        HapticFeedback.lightImpact();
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12.0),

              // 5. Bottom Audio Test Row Pill
              Container(
                height: 56.0,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: themeExt.surfaceCard,
                  borderRadius: BorderRadius.circular(28.0),
                  border: Border.all(color: themeExt.borderHairline, width: 1.0),
                  boxShadow: themeExt.cardAmbientShadow,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.volume_up_rounded,
                      color: colorScheme.onSurface,
                      size: 22.0,
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: Text(
                        'Uji Suara Pelafalan',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.0),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          ref.read(ttsServiceProvider).speak('apple');
                        },
                        child: Container(
                          height: 34.0,
                          padding: const EdgeInsets.symmetric(horizontal: 14.0),
                          decoration: BoxDecoration(
                            color: themeExt.audioTestPillBg,
                            borderRadius: BorderRadius.circular(17.0),
                          ),
                          child: Center(
                            child: Text(
                              'Dengarkan',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: themeExt.audioTestPillFg,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar(
    BuildContext context,
    AppThemeExtension themeExt,
    int streakDays,
    AsyncValue<AudioReadinessStatus> readinessAsync,
  ) {
    final status = readinessAsync.asData?.value ?? AudioReadinessStatus.ready;
    final hasIssue = readinessAsync.hasError || status != AudioReadinessStatus.ready;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        StreakBadge(
          label: '$streakDays Hari',
          icon: Icons.local_fire_department_rounded,
        ),
        StatusPill(
          label: hasIssue ? 'Cek Audio' : 'Siap Bermain',
          icon: hasIssue ? Icons.error_rounded : Icons.circle,
          isSuccess: !hasIssue,
          onTap: () {
            final service = ref.read(audioReadinessServiceProvider);
            TtsOfflineGuidanceDialog.show(
              context,
              initialStatus: status,
              readinessService: service,
            );
          },
        ),
      ],
    );
  }
}
