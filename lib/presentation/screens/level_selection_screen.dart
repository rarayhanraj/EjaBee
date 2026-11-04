import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/entities/game_session.dart';
import '../providers/game_providers.dart';
import 'choice_game_screen.dart';
import 'type_game_screen.dart';

/// Step 2: Level Selection Screen (Mudah, Sedang, Sulit)
class LevelSelectionScreen extends ConsumerWidget {
  final GameMode mode;

  const LevelSelectionScreen({super.key, required this.mode});

  void _startGame(BuildContext context, WidgetRef ref, GameLevel level) {
    ref.read(selectedLevelProvider.notifier).state = level;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString(AppConstants.prefKeyLastSelectedMode, mode.id);
    prefs.setString(AppConstants.prefKeyLastSelectedLevel, level.id);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(
          milliseconds: AppConstants.screenTransitionDurationMs,
        ),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: mode == GameMode.type
              ? const TypeGameScreen()
              : const ChoiceGameScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Pilih Tingkat'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              _buildLevelCard(
                context: context,
                ref: ref,
                level: GameLevel.easy,
                title: 'Mudah',
                color: AppColors.tertiary,
              ),
              const SizedBox(height: 14),
              _buildLevelCard(
                context: context,
                ref: ref,
                level: GameLevel.medium,
                title: 'Sedang',
                color: AppColors.secondary,
              ),
              const SizedBox(height: 14),
              _buildLevelCard(
                context: context,
                ref: ref,
                level: GameLevel.hard,
                title: 'Sulit',
                color: AppColors.primary,
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard({
    required BuildContext context,
    required WidgetRef ref,
    required GameLevel level,
    required String title,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _startGame(context, ref, level),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.outlineVariant.withOpacity(0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.headlineSm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: color,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
