import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme_extension.dart';
import '../../data/models/stats_models.dart';
import '../providers/game_providers.dart';
import '../widgets/app_screen_header.dart';
import '../widgets/bento_card.dart';
import '../widgets/level_badge_pill.dart';

enum StatsListType {
  mastered,
  frequentMistakes,
}

/// Full screen view for "Kata Dikuasai" and "Kata Sering Salah" list
/// Conforming strictly to mockups (media_1794153763170_7aba70e3.png & media_1794152946737_28eb970a.jpg)
class StatsWordListScreen extends ConsumerStatefulWidget {
  final StatsListType type;
  final String mode; // 'type' or 'choice'
  final String? level; // null / 'all', 'easy', 'medium', 'hard'

  const StatsWordListScreen({
    super.key,
    required this.type,
    required this.mode,
    this.level,
  });

  @override
  ConsumerState<StatsWordListScreen> createState() => _StatsWordListScreenState();
}

class _StatsWordListScreenState extends ConsumerState<StatsWordListScreen> {
  late Future<List<dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant StatsWordListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type ||
        oldWidget.mode != widget.mode ||
        oldWidget.level != widget.level) {
      _loadData();
    }
  }

  void _loadData() {
    final repo = ref.read(answerLogRepositoryProvider);
    if (widget.type == StatsListType.mastered) {
      _dataFuture = repo.getMasteredWords(
        mode: widget.mode,
        level: widget.level,
      );
    } else {
      _dataFuture = repo.getFrequentMistakesExcludingMastered(
        mode: widget.mode,
        level: widget.level,
      );
    }
  }

  String _formatLevelLabel(String? level) {
    if (level == null || level == 'all') return 'SEMUA LEVEL';
    switch (level.toLowerCase()) {
      case 'easy':
        return 'LEVEL MUDAH';
      case 'medium':
        return 'LEVEL SEDANG';
      case 'hard':
        return 'LEVEL SULIT';
      default:
        return 'LEVEL ${level.toUpperCase()}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final appTheme = theme.extension<AppThemeExtension>() ?? AppThemeExtension.light;

    final isMastered = widget.type == StatsListType.mastered;
    final screenTitle = isMastered ? 'Kata Dikuasai' : 'Kata Sering Salah';
    final modeLabel = widget.mode == 'type' ? 'MODE: KETIK' : 'MODE: PILIHAN GANDA';
    final levelLabel = _formatLevelLabel(widget.level);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(
              title: screenTitle,
              onBackPressed: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: _dataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(color: colorScheme.primary),
                    );
                  }

                  final items = snapshot.data ?? [];
                  final countText = '${items.length} kata';

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      // Filter Badges Bar & Count
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: appTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: appTheme.borderHairline.withValues(alpha: 0.5),
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  widget.mode == 'type'
                                      ? Icons.keyboard_outlined
                                      : Icons.grid_view_rounded,
                                  size: 14,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  modeLabel,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    letterSpacing: 0.5,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: appTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: appTheme.borderHairline.withValues(alpha: 0.5),
                                width: 1.0,
                              ),
                            ),
                            child: Text(
                              levelLabel,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                                letterSpacing: 0.5,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            countText,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Word List Card
                      if (items.isEmpty)
                        BentoCard(
                          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isMastered
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.sentiment_satisfied_alt_rounded,
                                  size: 48,
                                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  isMastered
                                      ? 'Belum ada kata yang dikuasai pada filter ini.'
                                      : 'Tidak ada kata yang sering salah pada filter ini.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        BentoCard(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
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
                                  child: isMastered
                                      ? _buildMasteredRow(
                                          items[i] as MasteredWordItem,
                                          colorScheme,
                                          textTheme,
                                          appTheme,
                                        )
                                      : _buildFrequentMistakeRow(
                                          i + 1,
                                          items[i] as FrequentMistakeItem,
                                          colorScheme,
                                          textTheme,
                                          appTheme,
                                        ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasteredRow(
    MasteredWordItem item,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: appTheme.easyBadgeBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            color: appTheme.easyBadgeFg,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.word,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Arti: ${item.meaningId}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Center(
            child: LevelBadgePill(level: item.level),
          ),
        ),
        const SizedBox(width: 68), // Kolom 3 kosong agar sejajar dengan Kata Sering Salah
      ],
    );
  }

  Widget _buildFrequentMistakeRow(
    int rank,
    FrequentMistakeItem item,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppThemeExtension appTheme,
  ) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: appTheme.surfaceElevated,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.word,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Arti: ${item.meaningId}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Center(
            child: LevelBadgePill(level: item.level),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 60,
          child: Text(
            '${item.wrongCount}x salah',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: appTheme.statsWrongFg,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
