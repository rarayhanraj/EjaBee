import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/models/stats_models.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/statistics_screen.dart';
import 'package:ejabee/presentation/screens/stats_word_list_screen.dart';
import 'package:ejabee/presentation/widgets/stats_info_dialog.dart';

class FakeStatsAnswerLogRepository implements AnswerLogRepository {
  String? lastQueriedMode;
  String? lastQueriedLevel;

  AccuracySummary accuracyToReturn = const AccuracySummary(
    correct: 118,
    wrong: 42,
    skipped: 4,
    answered: 160,
    accuracyPercentage: 73.75, // 74% rounded
  );

  List<MasteredWordItem> masteredToReturn = [
    const MasteredWordItem(
      word: 'advantage',
      level: 'medium',
      meaningId: 'keuntungan',
      lastAnsweredAt: 1700000000000,
    ),
    const MasteredWordItem(
      word: 'library',
      level: 'easy',
      meaningId: 'perpustakaan',
      lastAnsweredAt: 1699999900000,
    ),
    const MasteredWordItem(
      word: 'opportunity',
      level: 'medium',
      meaningId: 'kesempatan',
      lastAnsweredAt: 1699999800000,
    ),
  ];

  List<FrequentMistakeItem> frequentMistakesToReturn = [
    const FrequentMistakeItem(
      word: 'initiative',
      level: 'medium',
      meaningId: 'inisiatif',
      wrongCount: 5,
      totalAttempts: 7,
    ),
    const FrequentMistakeItem(
      word: 'curiosity',
      level: 'medium',
      meaningId: 'rasa ingin tahu',
      wrongCount: 5,
      totalAttempts: 6,
    ),
    const FrequentMistakeItem(
      word: 'community',
      level: 'medium',
      meaningId: 'komunitas',
      wrongCount: 3,
      totalAttempts: 5,
    ),
  ];

  @override
  Future<AccuracySummary> getAccuracySummary({required String mode, String? level}) async {
    lastQueriedMode = mode;
    lastQueriedLevel = level;
    return accuracyToReturn;
  }

  @override
  Future<List<MasteredWordItem>> getMasteredWords({
    required String mode,
    String? level,
    int? limit,
  }) async {
    lastQueriedMode = mode;
    lastQueriedLevel = level;
    if (limit != null) {
      return masteredToReturn.take(limit).toList();
    }
    return masteredToReturn;
  }

  @override
  Future<List<FrequentMistakeItem>> getFrequentMistakeWords({
    required String mode,
    String? level,
    int? limit,
    Set<String>? excludedWords,
  }) async {
    lastQueriedMode = mode;
    lastQueriedLevel = level;
    if (limit != null) {
      return frequentMistakesToReturn.take(limit).toList();
    }
    return frequentMistakesToReturn;
  }

  @override
  Future<List<FrequentMistakeItem>> getFrequentMistakesExcludingMastered({
    required String mode,
    String? level,
    int? limit,
  }) async {
    lastQueriedMode = mode;
    lastQueriedLevel = level;
    if (limit != null) {
      return frequentMistakesToReturn.take(limit).toList();
    }
    return frequentMistakesToReturn;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeStatsAnswerLogRepository fakeRepo;

  setUp(() {
    fakeRepo = FakeStatsAnswerLogRepository();
  });

  Widget buildStatisticsTestApp({
    ThemeMode themeMode = ThemeMode.light,
    AnswerLogRepository? logRepo,
    SharedPreferences? prefs,
  }) {
    return ProviderScope(
      overrides: [
        answerLogRepositoryProvider.overrideWithValue(logRepo ?? fakeRepo),
        if (prefs != null)
          sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const StatisticsScreen(),
      ),
    );
  }

  group('StatisticsScreen Redesign v3 Unit & Interaction Tests', () {
    testWidgets('renders all Bento components, hero card, and word lists in Light Mode', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      // 1. Top Bar
      expect(find.text('Statistik'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // 2. Mode Selector
      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Pilihan Ganda'), findsOneWidget);

      // 3. Level Filter Chips
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Mudah'), findsWidgets); // chip + badge
      expect(find.text('Sedang'), findsWidgets);
      expect(find.text('Sulit'), findsOneWidget);

      // 4. Hero Accuracy Card
      expect(find.text('Akurasi Ketik'), findsOneWidget);
      expect(find.text('74%'), findsOneWidget);
      expect(find.text('Benar'), findsOneWidget);
      expect(find.text('118'), findsOneWidget);
      expect(find.text('Salah'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('4 soal dilewati'), findsOneWidget);

      // 5. Kata Dikuasai Section
      expect(find.text('Kata Dikuasai'), findsOneWidget);
      expect(find.text('advantage'), findsOneWidget);
      expect(find.text('Arti: keuntungan'), findsOneWidget);
      expect(find.text('library'), findsOneWidget);
      expect(find.text('opportunity'), findsOneWidget);

      // 6. Kata Sering Salah Section
      expect(find.text('Kata Sering Salah'), findsOneWidget);
      expect(find.text('initiative'), findsOneWidget);
      expect(find.text('5x salah'), findsWidgets);
      expect(find.text('curiosity'), findsOneWidget);
      expect(find.text('community'), findsOneWidget);
      expect(find.text('3x salah'), findsOneWidget);
    });

    testWidgets('renders correctly in Dark Mode', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.text('Statistik'), findsOneWidget);
      expect(find.text('Akurasi Ketik'), findsOneWidget);
      expect(find.text('Kata Dikuasai'), findsOneWidget);
      expect(find.text('Kata Sering Salah'), findsOneWidget);
    });

    testWidgets('switching mode tab updates active selection and re-queries repository', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      expect(fakeRepo.lastQueriedMode, equals('type'));
      expect(find.text('Akurasi Ketik'), findsOneWidget);

      // Tap "Pilihan Ganda"
      await tester.tap(find.text('Pilihan Ganda'));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastQueriedMode, equals('choice'));
      expect(find.text('Akurasi Pilihan Ganda'), findsOneWidget);

      // Switch back to "Mode Ketik"
      await tester.tap(find.text('Mode Ketik'));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastQueriedMode, equals('type'));
      expect(find.text('Akurasi Ketik'), findsOneWidget);
    });

    testWidgets('switching level filter chip updates active level and re-queries repository', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      // Initial level is null ('Semua')
      expect(fakeRepo.lastQueriedLevel, isNull);

      // Tap 'Mudah' chip
      await tester.tap(find.byKey(const Key('chip_filter_easy')));
      await tester.pumpAndSettle();
      expect(fakeRepo.lastQueriedLevel, equals('easy'));

      // Tap 'Sedang' chip
      await tester.tap(find.byKey(const Key('chip_filter_medium')));
      await tester.pumpAndSettle();
      expect(fakeRepo.lastQueriedLevel, equals('medium'));

      // Tap 'Sulit' chip
      await tester.tap(find.byKey(const Key('chip_filter_hard')));
      await tester.pumpAndSettle();
      expect(fakeRepo.lastQueriedLevel, equals('hard'));

      // Tap 'Semua' chip
      await tester.tap(find.byKey(const Key('chip_filter_all')));
      await tester.pumpAndSettle();
      expect(fakeRepo.lastQueriedLevel, isNull);
    });

    testWidgets('tapping (?) icon opens explanation dialog and closes with Mengerti', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      // 1. Open Kata Dikuasai Info Dialog
      final infoDikuasai = find.byKey(const Key('info_mastered'));
      expect(infoDikuasai, findsOneWidget);
      await tester.ensureVisible(infoDikuasai);
      await tester.pumpAndSettle();
      await tester.tap(infoDikuasai);
      await tester.pumpAndSettle();

      expect(find.byType(StatsInfoDialog), findsOneWidget);
      expect(find.text('Kata yang sudah kamu jawab benar 3 kali berturut-turut.'), findsOneWidget);

      // Tap "Mengerti"
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsInfoDialog), findsNothing);

      // 2. Open Kata Sering Salah Info Dialog
      final infoSalah = find.byKey(const Key('info_frequent_mistakes'));
      expect(infoSalah, findsOneWidget);
      await tester.ensureVisible(infoSalah);
      await tester.pumpAndSettle();
      await tester.tap(infoSalah);
      await tester.pumpAndSettle();

      expect(find.byType(StatsInfoDialog), findsOneWidget);
      expect(find.text('Kata yang paling sering kamu jawab salah, diurutkan dari yang terbanyak.'), findsOneWidget);

      // Tap "Mengerti"
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();
      expect(find.byType(StatsInfoDialog), findsNothing);
    });

    testWidgets('tapping "Lihat semua" navigates to StatsWordListScreen with active mode and level', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      // Set to choice mode and medium level
      await tester.tap(find.byKey(const Key('tab_mode_choice')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('chip_filter_medium')));
      await tester.pumpAndSettle();

      // Tap "Lihat semua" on Kata Dikuasai
      final seeAllDikuasai = find.byKey(const Key('see_all_mastered'));
      expect(seeAllDikuasai, findsOneWidget);
      await tester.ensureVisible(seeAllDikuasai);
      await tester.pumpAndSettle();
      await tester.tap(seeAllDikuasai);
      await tester.pumpAndSettle();

      // Full screen list is opened
      expect(find.byType(StatsWordListScreen), findsOneWidget);
      expect(find.text('MODE: PILIHAN GANDA'), findsOneWidget);
      expect(find.text('LEVEL SEDANG'), findsOneWidget);
      expect(find.text('3 kata'), findsOneWidget); // Matches count of items

      // Pop back
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(StatsWordListScreen), findsNothing);
      expect(find.byType(StatisticsScreen), findsOneWidget);
    });

    testWidgets('empty state displays "—" for accuracy and friendly placeholders', (tester) async {
      fakeRepo.accuracyToReturn = AccuracySummary.empty();
      fakeRepo.masteredToReturn = [];
      fakeRepo.frequentMistakesToReturn = [];

      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      // Accuracy is dash "—"
      expect(find.text('—'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2)); // Benar 0, Salah 0
      expect(find.text('0 soal dilewati'), findsOneWidget);

      // Placeholders
      expect(find.text('Belum ada kata yang dikuasai pada filter ini.\nJawab benar 3 kali berturut-turut untuk menguasai kata!'), findsOneWidget);
      expect(find.text('Bagus! Belum ada kata yang sering salah.'), findsOneWidget);
    });

    testWidgets('partial state with fewer than 3 words renders safely without overflow', (tester) async {
      fakeRepo.masteredToReturn = [
        const MasteredWordItem(
          word: 'solo',
          level: 'easy',
          meaningId: 'tunggal',
          lastAnsweredAt: 1000,
        ),
      ];
      fakeRepo.frequentMistakesToReturn = [
        const FrequentMistakeItem(
          word: 'trio',
          level: 'medium',
          meaningId: 'tigaan',
          wrongCount: 2,
          totalAttempts: 3,
        ),
      ];

      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      expect(find.text('solo'), findsOneWidget);
      expect(find.text('Arti: tunggal'), findsOneWidget);
      expect(find.text('trio'), findsOneWidget);
      expect(find.text('2x salah'), findsOneWidget);
    });

    group('last_selected_mode resolution tests', () {
      testWidgets('defaults to Mode Ketik when last_selected_mode is not set (empty)', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(buildStatisticsTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        expect(fakeRepo.lastQueriedMode, equals('type'));
        expect(find.text('Akurasi Ketik'), findsOneWidget);
      });

      testWidgets('defaults to Mode Ketik when last_selected_mode has unknown value', (tester) async {
        SharedPreferences.setMockInitialValues({
          AppConstants.prefKeyLastSelectedMode: 'invalid_mode_xyz',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(buildStatisticsTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        expect(fakeRepo.lastQueriedMode, equals('type'));
        expect(find.text('Akurasi Ketik'), findsOneWidget);
      });

      testWidgets('initializes to Pilihan Ganda when last_selected_mode is "choice"', (tester) async {
        SharedPreferences.setMockInitialValues({
          AppConstants.prefKeyLastSelectedMode: 'choice',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(buildStatisticsTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        expect(fakeRepo.lastQueriedMode, equals('choice'));
        expect(find.text('Akurasi Pilihan Ganda'), findsOneWidget);
      });

      testWidgets('initializes to Mode Ketik when last_selected_mode is "type"', (tester) async {
        SharedPreferences.setMockInitialValues({
          AppConstants.prefKeyLastSelectedMode: 'type',
        });
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(buildStatisticsTestApp(prefs: prefs));
        await tester.pumpAndSettle();

        expect(fakeRepo.lastQueriedMode, equals('type'));
        expect(find.text('Akurasi Ketik'), findsOneWidget);
      });
    });

    testWidgets('level filter chip selection is preserved when switching mode tab', (tester) async {
      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      // Initially null level ('Semua') in 'type' mode
      expect(fakeRepo.lastQueriedMode, equals('type'));
      expect(fakeRepo.lastQueriedLevel, isNull);

      // Select 'Sedang' (medium)
      await tester.tap(find.byKey(const Key('chip_filter_medium')));
      await tester.pumpAndSettle();
      expect(fakeRepo.lastQueriedLevel, equals('medium'));

      // Switch to 'Pilihan Ganda'
      await tester.tap(find.byKey(const Key('tab_mode_choice')));
      await tester.pumpAndSettle();

      // Level must stay 'medium', mode becomes 'choice'
      expect(fakeRepo.lastQueriedMode, equals('choice'));
      expect(fakeRepo.lastQueriedLevel, equals('medium'));

      // Switch back to 'Mode Ketik'
      await tester.tap(find.byKey(const Key('tab_mode_type')));
      await tester.pumpAndSettle();

      // Level must still remain 'medium'
      expect(fakeRepo.lastQueriedMode, equals('type'));
      expect(fakeRepo.lastQueriedLevel, equals('medium'));
    });

    testWidgets('"Lihat semua" displays matching "N kata" count and scrolls long list (120 words) smoothly', (tester) async {
      // Generate 120 words
      final longMasteredList = List.generate(
        120,
        (i) => MasteredWordItem(
          word: 'word_${i + 1}',
          level: (i % 3 == 0) ? 'easy' : (i % 3 == 1 ? 'medium' : 'hard'),
          meaningId: 'arti_${i + 1}',
          lastAnsweredAt: 1700000000000 - i * 1000,
        ),
      );
      fakeRepo.masteredToReturn = longMasteredList;

      await tester.pumpWidget(buildStatisticsTestApp());
      await tester.pumpAndSettle();

      // Tap "Lihat semua" on Kata Dikuasai
      final seeAllDikuasai = find.byKey(const Key('see_all_mastered'));
      await tester.ensureVisible(seeAllDikuasai);
      await tester.pumpAndSettle();
      await tester.tap(seeAllDikuasai);
      await tester.pumpAndSettle();

      expect(find.byType(StatsWordListScreen), findsOneWidget);

      // Verify exact count matching number of rows (120 kata)
      expect(find.text('120 kata'), findsOneWidget);

      // First word is visible
      expect(find.text('word_1'), findsOneWidget);

      // Scroll to the last item (word_120) to confirm smooth virtualized scrolling
      await tester.scrollUntilVisible(
        find.text('word_120'),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('word_120'), findsOneWidget);
      expect(find.text('Arti: arti_120'), findsOneWidget);
    });
  });
}
