import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/answer_log_repository.dart';
import '../providers/game_providers.dart';
import '../widgets/bento_card.dart';

enum TrendViewMode {
  daily7('7 Hari'),
  daily30('30 Hari'),
  weekly('Mingguan');

  final String label;
  const TrendViewMode(this.label);
}

/// Statistics Screen
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  TrendViewMode _trendViewMode = TrendViewMode.daily7;

  @override
  Widget build(BuildContext context) {
    final logRepo = ref.watch(answerLogRepositoryProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Statistik'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: logRepo.getOverallSummary(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final summary = snapshot.data ?? {};
            final total = summary['total_answered'] as int? ?? summary['total'] as int? ?? 0;
            final correct = summary['correct'] as int? ?? 0;
            final wrong = summary['wrong'] as int? ?? 0;
            final skipped = summary['skipped'] as int? ?? 0;
            final accuracyVal = (summary['accuracy'] as num?)?.toDouble();
            final accuracy = accuracyVal != null ? '${accuracyVal.toStringAsFixed(1)}%' : '—';

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Bento Summary Grid
                  Row(
                    children: [
                      // Accuracy Big Bento
                      Expanded(
                        flex: 5,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.tertiaryContainer,
                                AppColors.tertiary,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.tertiary.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.verified_rounded, color: Colors.white, size: 28),
                              const SizedBox(height: 12),
                              Text(
                                accuracy,
                                style: AppTypography.displayLgMobile.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Akurasi',
                                style: AppTypography.bodySm.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Counts Bento Column
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            _buildMiniSummaryRow('Total', '$total', Icons.format_list_numbered_rounded, AppColors.primary),
                            const SizedBox(height: 6),
                            _buildMiniSummaryRow('Benar', '$correct', Icons.check_circle_rounded, AppColors.tertiary),
                            const SizedBox(height: 6),
                            _buildMiniSummaryRow('Salah', '$wrong', Icons.cancel_rounded, AppColors.error),
                            const SizedBox(height: 6),
                            _buildMiniSummaryRow('Dilewati', '$skipped', Icons.fast_forward_rounded, AppColors.outline),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Performance Trend Section with 3 Filter Tabs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tren Performa',
                        style: AppTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: TrendViewMode.values.map((mode) {
                            final isSelected = _trendViewMode == mode;
                            return GestureDetector(
                              onTap: () => setState(() => _trendViewMode = mode),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.surfaceContainerLowest : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppColors.onSurface.withOpacity(0.06),
                                            blurRadius: 4,
                                            offset: const Offset(0, 1),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  mode.label,
                                  style: AppTypography.labelSm.copyWith(
                                    color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Dynamic Performance Trend Chart
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: _fetchTrendData(logRepo),
                    builder: (context, trendSnap) {
                      final trendData = trendSnap.data ?? [];
                      return _buildTrendChart(trendData);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Rincian per Mode & Level Section
                  Text(
                    'Rincian Mode & Tingkat',
                    style: AppTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: logRepo.getSummaryByModeAndLevel(),
                    builder: (context, breakdownSnap) {
                      final breakdownList = breakdownSnap.data ?? [];
                      return _buildModeLevelBreakdown(breakdownList);
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMiniSummaryRow(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ),
          Text(
            value,
            style: AppTypography.labelMd.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchTrendData(AnswerLogRepository logRepo) {
    switch (_trendViewMode) {
      case TrendViewMode.daily7:
        return logRepo.getDailyPerformanceTrend(days: 7);
      case TrendViewMode.daily30:
        return logRepo.getDailyPerformanceTrend(days: 30);
      case TrendViewMode.weekly:
        return logRepo.getWeeklyPerformanceTrend(weeks: 4);
    }
  }

  Widget _buildTrendChart(List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
        ),
        child: Center(
          child: Text(
            'Belum ada data tren.',
            style: AppTypography.bodySm.copyWith(color: AppColors.outline),
          ),
        ),
      );
    }

    double maxY = 5.0;
    for (final it in data) {
      final c = (it['correct'] as int? ?? 0).toDouble();
      final w = (it['wrong'] as int? ?? 0).toDouble();
      final maxVal = max(c, w);
      if (maxVal > maxY) maxY = maxVal;
    }
    maxY = (maxY * 1.2).ceilToDouble();

    return BentoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildLegendItem('Benar', AppColors.tertiary),
              const SizedBox(width: 12),
              _buildLegendItem('Salah', AppColors.error),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.surfaceContainerHigh,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: const FlTitlesData(
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(data.length, (i) {
                  final correct = (data[i]['correct'] as int? ?? 0).toDouble();
                  final wrong = (data[i]['wrong'] as int? ?? 0).toDouble();
                  final barWidth = _trendViewMode == TrendViewMode.daily30 ? 4.0 : 7.0;

                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: correct,
                        color: AppColors.tertiary,
                        width: barWidth,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      BarChartRodData(
                        toY: wrong,
                        color: AppColors.error,
                        width: barWidth,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.bodySm.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildModeLevelBreakdown(List<Map<String, dynamic>> items) {
    final Map<String, Map<String, dynamic>> map = {};
    for (final it in items) {
      final key = '${it['mode']}_${it['level']}';
      map[key] = it;
    }

    return BentoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildBreakdownRow('Ketik · Mudah', map['type_easy']),
          const Divider(height: 16),
          _buildBreakdownRow('Ketik · Sedang', map['type_medium']),
          const Divider(height: 16),
          _buildBreakdownRow('Ketik · Sulit', map['type_hard']),
          const Divider(height: 20, thickness: 1.5),
          _buildBreakdownRow('Pilihan Ganda · Mudah', map['choice_easy']),
          const Divider(height: 16),
          _buildBreakdownRow('Pilihan Ganda · Sedang', map['choice_medium']),
          const Divider(height: 16),
          _buildBreakdownRow('Pilihan Ganda · Sulit', map['choice_hard']),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(String title, Map<String, dynamic>? data) {
    final total = (data?['total_attempts'] as int? ?? 0);
    final correct = (data?['correct'] as int? ?? 0);
    final wrong = (data?['wrong'] as int? ?? 0);
    final answered = correct + wrong;
    final accuracyStr = answered > 0
        ? '${((correct / answered) * 100.0).toStringAsFixed(0)}%'
        : '—';

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.labelMd.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
        ),
        Text(
          total > 0 ? '$correct/$answered' : '—',
          style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(width: 14),
        Container(
          width: 50,
          alignment: Alignment.centerRight,
          child: Text(
            accuracyStr,
            style: AppTypography.labelMd.copyWith(
              color: accuracyStr == '—' ? AppColors.outline : AppColors.tertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
