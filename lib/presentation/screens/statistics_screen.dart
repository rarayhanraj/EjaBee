import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../data/models/stats_models.dart';
import '../providers/game_providers.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/bento_card.dart';
import '../widgets/level_badge_pill.dart';
import '../widgets/stats_info_dialog.dart';
import 'stats_word_list_screen.dart';

/// Statistics Screen conforming to Redesign v3 Mockups
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  late String _selectedMode; // 'type' or 'choice'
  String? _selectedLevel; // null ('all'), 'easy', 'medium', 'hard'

  @override
  void initState() {
    super.initState();
    _selectedMode = _resolveDefaultMode();
    _selectedLevel = null; // Default: 'Semua'
  }

  String _resolveDefaultMode() {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final saved = prefs.getString(AppConstants.prefKeyLastSelectedMode);
      if (saved == 'choice') return 'choice';
    } catch (_) {}
    return 'type';
  }

  void _onModeChanged(String mode) {
    if (_selectedMode != mode) {
      setState(() {
        _selectedMode = mode;
      });
    }
  }

  void _onLevelChanged(String? level) {
    if (_selectedLevel != level) {
      setState(() {
        _selectedLevel = level;
      });
    }
  }

  void _navigateToListScreen(StatsListType type) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(
          milliseconds: AppConstants.screenTransitionDurationMs,
        ),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: StatsWordListScreen(
            type: type,
            mode: _selectedMode,
            level: _selectedLevel,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;
    final isDark = colorScheme.brightness == Brightness.dark;

    final repo = ref.watch(answerLogRepositoryProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(
              title: 'Statistik',
              onBackPressed: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Mode Tab Selector (Mode Ketik / Pilihan Ganda)
                    _buildModeSelector(isDark, appTheme, colorScheme, textTheme),
                    const SizedBox(height: 14),

                    // 2. Level Filter Chips (Semua, Mudah, Sedang, Sulit)
                    _buildLevelFilterChips(isDark, appTheme, colorScheme, textTheme),
                    const SizedBox(height: 18),

                    // 3. Accuracy Hero Bento Card
                    FutureBuilder<AccuracySummary>(
                      future: repo.getAccuracySummary(
                        mode: _selectedMode,
                        level: _selectedLevel,
                      ),
                      builder: (context, snapshot) {
                        final summary = snapshot.data ?? AccuracySummary.empty();
                        return _buildAccuracyCard(
                          summary,
                          isDark,
                          appTheme,
                          colorScheme,
                          textTheme,
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // 4. Section: Kata Dikuasai
                    _buildSectionHeader(
                      keyPrefix: 'mastered',
                      title: 'Kata Dikuasai',
                      onInfoTap: () => StatsInfoDialog.showMasteredInfo(context),
                      onSeeAllTap: () => _navigateToListScreen(StatsListType.mastered),
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      appTheme: appTheme,
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<MasteredWordItem>>(
                      future: repo.getMasteredWords(
                        mode: _selectedMode,
                        level: _selectedLevel,
                        limit: 3,
                      ),
                      builder: (context, snapshot) {
                        final items = snapshot.data ?? [];
                        return _buildMasteredCard(
                          items,
                          isDark,
                          appTheme,
                          colorScheme,
                          textTheme,
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // 5. Section: Kata Sering Salah
                    _buildSectionHeader(
                      keyPrefix: 'frequent_mistakes',
                      title: 'Kata Sering Salah',
                      onInfoTap: () => StatsInfoDialog.showFrequentMistakesInfo(context),
                      onSeeAllTap: () => _navigateToListScreen(StatsListType.frequentMistakes),
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      appTheme: appTheme,
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<FrequentMistakeItem>>(
                      future: repo.getFrequentMistakesExcludingMastered(
                        mode: _selectedMode,
                        level: _selectedLevel,
                        limit: 3,
                      ),
                      builder: (context, snapshot) {
                        final items = snapshot.data ?? [];
                        return _buildFrequentMistakesCard(
                          items,
                          isDark,
                          appTheme,
                          colorScheme,
                          textTheme,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Component Builders
  // ---------------------------------------------------------------------------

  Widget _buildModeSelector(
    bool isDark,
    AppThemeExtension appTheme,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final isType = _selectedMode == 'type';
    final isChoice = _selectedMode == 'choice';

    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: appTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: appTheme.borderHairline.withValues(alpha: 0.4),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          // Mode Ketik Tab
          Expanded(
            child: Semantics(
              button: true,
              selected: isType,
              label: 'Mode Ketik',
              child: GestureDetector(
                key: const Key('tab_mode_type'),
                onTap: () => _onModeChanged('type'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: isType
                        ? (isDark ? AppColors.amber300 : AppColors.amber500)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.keyboard_outlined,
                        size: 18,
                        color: isType
                            ? (isDark ? appTheme.heroCtaFg : AppColors.pureWhite)
                            : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Mode Ketik',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: isType
                              ? (isDark ? appTheme.heroCtaFg : AppColors.pureWhite)
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Pilihan Ganda Tab
          Expanded(
            child: Semantics(
              button: true,
              selected: isChoice,
              label: 'Pilihan Ganda',
              child: GestureDetector(
                key: const Key('tab_mode_choice'),
                onTap: () => _onModeChanged('choice'),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: isChoice
                        ? (isDark ? AppColors.mint400Alt : AppColors.mint400)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.grid_view_rounded,
                        size: 18,
                        color: isChoice
                            ? (isDark ? appTheme.readyBadgeBg : appTheme.readyBadgeFg)
                            : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pilihan Ganda',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: isChoice
                              ? (isDark ? appTheme.readyBadgeBg : appTheme.readyBadgeFg)
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelFilterChips(
    bool isDark,
    AppThemeExtension appTheme,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final chips = [
      {'label': 'Semua', 'level': null},
      {'label': 'Mudah', 'level': 'easy'},
      {'label': 'Sedang', 'level': 'medium'},
      {'label': 'Sulit', 'level': 'hard'},
    ];

    return Row(
      children: chips.map((chip) {
        final label = chip['label']!;
        final levelVal = chip['level'];
        final isSelected = _selectedLevel == levelVal;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: 'Filter $label',
              child: InkWell(
                key: Key('chip_filter_${levelVal ?? 'all'}'),
                onTap: () => _onLevelChanged(levelVal),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 38,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? appTheme.peachBubbleBg : appTheme.streakBadgeBg)
                        : appTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: isSelected
                          ? (isDark ? AppColors.amber300 : AppColors.primary)
                          : appTheme.borderHairline.withValues(alpha: 0.5),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 13,
                      color: isSelected
                          ? (isDark ? AppColors.amber300 : AppColors.amber800)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAccuracyCard(
    AccuracySummary summary,
    bool isDark,
    AppThemeExtension appTheme,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final modeLabel = _selectedMode == 'type' ? 'Akurasi Ketik' : 'Akurasi Pilihan Ganda';
    final accuracyStr = summary.accuracyPercentage != null
        ? '${summary.accuracyPercentage!.toStringAsFixed(0)}%'
        : '—';

    final hasData = summary.answered > 0;
    final greenFraction = hasData
        ? (summary.accuracyPercentage! / 100.0).clamp(0.0, 1.0)
        : 0.0;
    final coralFraction = hasData ? (1.0 - greenFraction).clamp(0.0, 1.0) : 0.0;

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        children: [
          // Label Header
          Text(
            modeLabel,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),

          // Big Hero Percentage
          Text(
            accuracyStr,
            style: textTheme.displayLarge?.copyWith(
              fontSize: 54,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.0,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),

          // Dual-bar (Green & Coral)
          SizedBox(
            height: 12,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: hasData
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final totalWidth = constraints.maxWidth;
                        final hasBoth = greenFraction > 0 && coralFraction > 0;
                        final gap = hasBoth ? 3.0 : 0.0;
                        final availableWidth = totalWidth - gap;

                        return Row(
                          children: [
                            if (greenFraction > 0)
                              Container(
                                width: availableWidth * greenFraction,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.mint400Alt : AppColors.emerald500,
                                  borderRadius: BorderRadius.horizontal(
                                    left: const Radius.circular(6),
                                    right: Radius.circular(coralFraction > 0 ? 0 : 6),
                                  ),
                                ),
                              ),
                            if (hasBoth) SizedBox(width: gap),
                            if (coralFraction > 0)
                              Container(
                                width: availableWidth * coralFraction,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: appTheme.statsWrongBar,
                                  borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(greenFraction > 0 ? 0 : 6),
                                    right: const Radius.circular(6),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    )
                  : Container(
                      color: appTheme.surfaceHighest.withValues(alpha: 0.4),
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // Benar & Salah Counts
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Benar Column
              Column(
                children: [
                  Text(
                    'Benar',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${summary.correct}',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                      color: isDark ? AppColors.mint400Alt : AppColors.emerald700,
                    ),
                  ),
                ],
              ),

              // Salah Column
              Column(
                children: [
                  Text(
                    'Salah',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${summary.wrong}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                      color: appTheme.statsWrongFg,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Divider and Skipped Info
          Divider(
            height: 1,
            thickness: 1,
            color: appTheme.borderHairline.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 10),
          Text(
            '${summary.skipped} soal dilewati',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String keyPrefix,
    required String title,
    required VoidCallback onInfoTap,
    required VoidCallback onSeeAllTap,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppThemeExtension appTheme,
  }) {
    return Row(
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: 6),
        Semantics(
          button: true,
          label: 'Informasi $title',
          child: GestureDetector(
            key: Key('info_$keyPrefix'),
            onTap: onInfoTap,
            child: Icon(
              Icons.help_outline_rounded,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Spacer(),
        Semantics(
          button: true,
          label: 'Lihat semua $title',
          child: GestureDetector(
            key: Key('see_all_$keyPrefix'),
            onTap: onSeeAllTap,
            child: Text(
              'Lihat semua',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colorScheme.brightness == Brightness.dark
                    ? AppColors.amber300
                    : AppColors.amber800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMasteredCard(
    List<MasteredWordItem> items,
    bool isDark,
    AppThemeExtension appTheme,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    if (items.isEmpty) {
      return BentoCard(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        child: Center(
          child: Text(
            'Belum ada kata yang dikuasai pada filter ini.\nJawab benar 3 kali berturut-turut untuk menguasai kata!',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      );
    }

    return BentoCard(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: appTheme.borderHairline.withValues(alpha: 0.2),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: appTheme.easyBadgeBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: appTheme.easyBadgeFg,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].word,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Arti: ${items[i].meaningId}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 72,
                    child: Center(
                      child: LevelBadgePill(level: items[i].level),
                    ),
                  ),
                  const SizedBox(width: 68), // Kolom 3 kosong agar sejajar dengan Kata Sering Salah
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFrequentMistakesCard(
    List<FrequentMistakeItem> items,
    bool isDark,
    AppThemeExtension appTheme,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    if (items.isEmpty) {
      return BentoCard(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        child: Center(
          child: Text(
            'Bagus! Belum ada kata yang sering salah.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return BentoCard(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: appTheme.borderHairline.withValues(alpha: 0.2),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: appTheme.surfaceElevated,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].word,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Arti: ${items[i].meaningId}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 72,
                    child: Center(
                      child: LevelBadgePill(level: items[i].level),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 60,
                    child: Text(
                      '${items[i].wrongCount}x salah',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: appTheme.statsWrongFg,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
