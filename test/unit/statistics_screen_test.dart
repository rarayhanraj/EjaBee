import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/statistics_screen.dart';
import 'package:fl_chart/fl_chart.dart';

class FakeStatsAnswerLogRepository implements AnswerLogRepository {
  @override
  Future<Map<String, dynamic>> getOverallSummary() async {
    return {
      'total': 342,
      'total_answered': 342,
      'correct': 288,
      'wrong': 54,
      'skipped': 12,
      'accuracy': 84.2,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> getDailyPerformanceTrend({int days = 7}) async {
    return [
      {'day': '2026-11-01', 'correct': 8, 'wrong': 2, 'skipped': 1},
      {'day': '2026-11-02', 'correct': 6, 'wrong': 1, 'skipped': 0},
      {'day': '2026-11-03', 'correct': 9, 'wrong': 1, 'skipped': 2},
      {'day': '2026-11-04', 'correct': 5, 'wrong': 3, 'skipped': 0},
      {'day': '2026-11-05', 'correct': 7, 'wrong': 1, 'skipped': 1},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> getFrequentWrongWords({int limit = 10}) async {
    return [
      {
        'word': 'Silaturahmi',
        'note': 'Baku: Silaturahim',
        'wrong_count': 7,
      },
      {
        'word': 'Apotik',
        'note': 'Baku: Apotek',
        'wrong_count': 5,
      },
      {
        'word': 'Kaidah',
        'note': 'Sering tertukar: Kaedah',
        'wrong_count': 4,
      },
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Widget buildStatisticsTestApp({
    ThemeMode themeMode = ThemeMode.light,
    AnswerLogRepository? logRepo,
  }) {
    return ProviderScope(
      overrides: [
        answerLogRepositoryProvider.overrideWithValue(logRepo ?? FakeStatsAnswerLogRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const StatisticsScreen(),
      ),
    );
  }

  group('StatisticsScreen Unit & Rendering Tests', () {
    testWidgets('renders all Bento components in Light Mode', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      // Top Bar
      expect(find.text('Statistik'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // Streak Header
      expect(find.text('RENTANG BELAJAR'), findsOneWidget);
      expect(find.text('5 Hari Beruntun'), findsOneWidget);
      expect(find.text('Bee Ready'), findsOneWidget);

      // 2x2 Bento Metric Grid
      expect(find.text('Akurasi'), findsOneWidget);
      expect(find.text('84%'), findsOneWidget);
      expect(find.text('Total Dijawab'), findsOneWidget);
      expect(find.text('342'), findsOneWidget);
      expect(find.text('Benar'), findsAtLeastNWidgets(1));
      expect(find.text('288'), findsOneWidget);
      expect(find.text('Salah'), findsAtLeastNWidgets(1));
      expect(find.text('54'), findsOneWidget);

      // Tren Aktivitas Bento
      expect(find.text('Tren Aktivitas'), findsOneWidget);
      expect(find.text('Rasio Benar vs Salah'), findsOneWidget);
      expect(find.text('7 Hari'), findsOneWidget);
      expect(find.text('30 Hari'), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);

      // Kata Sering Salah Section
      expect(find.text('Kata Sering Salah'), findsOneWidget);
      expect(find.text('Top 3'), findsOneWidget);
      expect(find.text('Silaturahmi'), findsOneWidget);
      expect(find.text('7x salah'), findsOneWidget);
    });

    testWidgets('renders all Bento components in Dark Mode', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.text('Statistik'), findsOneWidget);
      expect(find.text('5 Hari Beruntun'), findsOneWidget);
      expect(find.text('Tren Aktivitas'), findsOneWidget);
    });

    testWidgets('switching 7 Hari and 30 Hari toggle updates chart view', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      final toggle30 = find.text('30 Hari');
      expect(toggle30, findsOneWidget);
      await tester.tap(toggle30);
      await tester.pumpAndSettle();

      final toggle7 = find.text('7 Hari');
      expect(toggle7, findsOneWidget);
      await tester.tap(toggle7);
      await tester.pumpAndSettle();

      expect(find.byType(BarChart), findsOneWidget);
    });
  });
}
