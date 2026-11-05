import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../domain/entities/game_session.dart';
import '../providers/game_providers.dart';
import 'choice_game_screen.dart';
import 'type_game_screen.dart';

/// Step 2: Level Selection Screen (Pilih Tingkat Kesulitan)
class LevelSelectionScreen extends ConsumerStatefulWidget {
  final GameMode mode;

  const LevelSelectionScreen({super.key, required this.mode});

  @override
  ConsumerState<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends ConsumerState<LevelSelectionScreen> {
  late GameLevel _selectedLevel;

  @override
  void initState() {
    super.initState();
    _selectedLevel = ref.read(selectedLevelProvider);
  }

  void _startGame(BuildContext context, WidgetRef ref, GameLevel level) {
    ref.read(selectedLevelProvider.notifier).state = level;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(AppConstants.prefKeyLastSelectedMode, widget.mode.id);
    prefs.setString(AppConstants.prefKeyLastSelectedLevel, level.id);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(
          milliseconds: AppConstants.screenTransitionDurationMs,
        ),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: widget.mode == GameMode.type
              ? const TypeGameScreen()
              : const ChoiceGameScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme =
        theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context, colorScheme, textTheme, appTheme),
            const SizedBox(height: 8),
            _buildSubBar(colorScheme, textTheme, appTheme),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDifficultyCard(
                        level: GameLevel.easy,
                        title: 'Mudah',
                        badgeText: 'A1–A2',
                        subtitle: 'Kata dasar & ritme santai',
                        icon: Icons.eco_rounded,
                        orbBg: appTheme.mintOrbBg,
                        orbFg: appTheme.mintOrbFg,
                        badgeBg: appTheme.easyBadgeBg,
                        badgeFg: appTheme.easyBadgeFg,
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        appTheme: appTheme,
                      ),
                      const SizedBox(height: 14),
                      _buildDifficultyCard(
                        level: GameLevel.medium,
                        title: 'Sedang',
                        badgeText: 'B1–B2',
                        subtitle: 'Variasi pola & ejaan umum',
                        icon: Icons.bolt_rounded,
                        orbBg: appTheme.peachOrbBg,
                        orbFg: appTheme.peachOrbFg,
                        badgeBg: appTheme.mediumBadgeBg,
                        badgeFg: appTheme.mediumBadgeFg,
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        appTheme: appTheme,
                      ),
                      const SizedBox(height: 14),
                      _buildDifficultyCard(
                        level: GameLevel.hard,
                        title: 'Sulit',
                        badgeText: 'C1–C2',
                        subtitle: 'Kosakata rumit & jebakan vokal',
                        icon: Icons.local_fire_department_rounded,
                        orbBg: appTheme.coralOrbBg,
                        orbFg: appTheme.coralOrbFg,
                        badgeBg: appTheme.hardBadgeBg,
                        badgeFg: appTheme.hardBadgeFg,
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        appTheme: appTheme,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: _buildStartButton(colorScheme, textTheme, appTheme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: appTheme.surfaceElevated,
              shape: const CircleBorder(),
              elevation: 0,
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: appTheme.borderHairline.withValues(alpha: 0.08),
                    ),
                    boxShadow: appTheme.cardAmbientShadow,
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: colorScheme.onSurface,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              'Pilih Tingkat Kesulitan',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubBar(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    final isTypeMode = widget.mode == GameMode.type;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: appTheme.stepperPillBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTypeMode ? Icons.keyboard_rounded : Icons.grid_view_rounded,
                  size: 16,
                  color: appTheme.stepperPillFg,
                ),
                const SizedBox(width: 8),
                Text(
                  isTypeMode ? 'MODE: KETIK' : 'MODE: PILIHAN GANDA',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: appTheme.stepperPillFg,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          _buildDifficultyDots(colorScheme, appTheme),
        ],
      ),
    );
  }

  Widget _buildDifficultyDots(
    ColorScheme colorScheme,
    AppThemeExtension appTheme,
  ) {
    final activeColor = colorScheme.primary;
    final inactiveColor = appTheme.unselectedRadioBg;

    const dot1IsActive = true;
    final dot2IsActive = _selectedLevel == GameLevel.medium ||
        _selectedLevel == GameLevel.hard;
    final dot3IsActive = _selectedLevel == GameLevel.hard;

    final isDot1Selected = _selectedLevel == GameLevel.easy;
    final isDot2Selected = _selectedLevel == GameLevel.medium;
    final isDot3Selected = _selectedLevel == GameLevel.hard;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSingleDot(
          isActive: dot1IsActive,
          isSelected: isDot1Selected,
          activeColor: activeColor,
          inactiveColor: inactiveColor,
        ),
        const SizedBox(width: 6),
        _buildSingleDot(
          isActive: dot2IsActive,
          isSelected: isDot2Selected,
          activeColor: activeColor,
          inactiveColor: inactiveColor,
        ),
        const SizedBox(width: 6),
        _buildSingleDot(
          isActive: dot3IsActive,
          isSelected: isDot3Selected,
          activeColor: activeColor,
          inactiveColor: inactiveColor,
        ),
      ],
    );
  }

  Widget _buildSingleDot({
    required bool isActive,
    required bool isSelected,
    required Color activeColor,
    required Color inactiveColor,
  }) {
    if (isSelected) {
      return Container(
        width: 22,
        height: 8,
        decoration: BoxDecoration(
          color: activeColor,
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? activeColor : inactiveColor,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildDifficultyCard({
    required GameLevel level,
    required String title,
    required String badgeText,
    required String subtitle,
    required IconData icon,
    required Color orbBg,
    required Color orbFg,
    required Color badgeBg,
    required Color badgeFg,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppThemeExtension appTheme,
  }) {
    final isSelected = _selectedLevel == level;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedLevel = level;
          });
        },
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? appTheme.selectedCardBg : appTheme.surfaceCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected
                  ? appTheme.selectedCardBorder.withValues(alpha: 0.4)
                  : appTheme.borderHairline.withValues(alpha: 0.08),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? appTheme.heroCardShadow
                : appTheme.cardAmbientShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: orbBg,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    icon,
                    color: orbFg,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badgeText,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary
                      : appTheme.unselectedRadioBg,
                  shape: BoxShape.circle,
                ),
                child: isSelected
                    ? Icon(
                        Icons.check_rounded,
                        color: appTheme.heroCtaFg,
                        size: 20,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStartButton(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: appTheme.primaryCtaShadow,
      ),
      child: Material(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => _startGame(context, ref, _selectedLevel),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.play_arrow_rounded,
                  color: appTheme.heroCtaFg,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mulai Main',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: appTheme.heroCtaFg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
