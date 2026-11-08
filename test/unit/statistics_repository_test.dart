import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ejabee/data/database/app_database.dart';
import 'package:ejabee/data/models/answer_log_model.dart';
import 'package:ejabee/data/models/stats_models.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Statistics Repository SQLite Real Tests (Tahap 2)', () {
    late Directory tempDir;
    late String testDbPath;
    late AppDatabase appDb;
    late SqliteAnswerLogRepository repository;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ejabee_stats_repo_test_');
      testDbPath = p.join(tempDir.path, 'stats_test.db');
      appDb = AppDatabase.withPath(testDbPath);
      repository = SqliteAnswerLogRepository(dbProvider: appDb);

      // Initialize database with words
      final db = await appDb.database;

      // Seed sample words across levels and active states
      final words = [
        {
          'word': 'advantage',
          'level': 'medium',
          'pos': 'noun',
          'meaning_id': 'keuntungan',
          'definition_id': 'keadaan menguntungkan',
          'example_en': 'It gives an advantage.',
          'example_id': 'Memberi keuntungan.',
          'fallback_distractors': '["advantaje", "advantege"]',
          'is_active': 1,
          'ipa': 'ædˈvæntɪdʒ',
        },
        {
          'word': 'library',
          'level': 'easy',
          'pos': 'noun',
          'meaning_id': 'perpustakaan',
          'definition_id': 'gedung buku',
          'example_en': 'Go to library.',
          'example_id': 'Pergi ke perpustakaan.',
          'fallback_distractors': '["libary", "librari"]',
          'is_active': 1,
          'ipa': 'ˈlaɪˌbrɛri',
        },
        {
          'word': 'initiative',
          'level': 'medium',
          'pos': 'noun',
          'meaning_id': 'inisiatif',
          'definition_id': 'tindakan mula-mula',
          'example_en': 'Take initiative.',
          'example_id': 'Ambil inisiatif.',
          'fallback_distractors': '["initiatif", "inisiatif"]',
          'is_active': 1,
          'ipa': 'ɪˈnɪʃətɪv',
        },
        {
          'word': 'curiosity',
          'level': 'medium',
          'pos': 'noun',
          'meaning_id': 'rasa ingin tahu',
          'definition_id': 'keinginan belajar',
          'example_en': 'Show curiosity.',
          'example_id': 'Tunjukkan rasa ingin tahu.',
          'fallback_distractors': '["curiositi", "curiosite"]',
          'is_active': 1,
          'ipa': 'ˌkjʊriˈɑsəti',
        },
        {
          'word': 'responsibility',
          'level': 'hard',
          'pos': 'noun',
          'meaning_id': 'tanggung jawab',
          'definition_id': 'kewajiban menanggung',
          'example_en': 'Take responsibility.',
          'example_id': 'Ambil tanggung jawab.',
          'fallback_distractors': '["responsibiliti", "responsibilite"]',
          'is_active': 1,
          'ipa': 'rɪˌspɑnsəˈbɪləti',
        },
        {
          'word': 'ancient_inactive',
          'level': 'hard',
          'pos': 'adj',
          'meaning_id': 'kuno non-aktif',
          'definition_id': 'sudah tidak dipakai',
          'example_en': 'Ancient ruins.',
          'example_id': 'Reruntuhan kuno.',
          'fallback_distractors': '["anciant", "ancint"]',
          'is_active': 0, // Inactive word
          'ipa': 'ˈeɪnʃənt',
        },
      ];

      for (final w in words) {
        await db.insert('words', w);
      }
    });

    tearDown(() async {
      await appDb.close();
      if (tempDir.existsSync()) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    });

    Future<void> logAttempt({
      required String id,
      required String word,
      required String mode,
      required String level,
      required String result,
      int durationMs = 2000,
      int? answeredAt,
    }) async {
      await repository.logAnswer(AnswerLogModel(
        attemptId: id,
        wordId: word,
        mode: mode,
        level: level,
        result: result,
        hintUsed: false,
        durationMs: durationMs,
        answeredAt: answeredAt ?? DateTime.now().millisecondsSinceEpoch,
      ));
    }

    test('Empty data returns empty accuracy summary (displays as —) and empty lists', () async {
      final summary = await repository.getAccuracySummary(mode: 'type', level: 'easy');
      expect(summary.correct, equals(0));
      expect(summary.wrong, equals(0));
      expect(summary.skipped, equals(0));
      expect(summary.answered, equals(0));
      expect(summary.accuracyPercentage, isNull);

      final mastered = await repository.getMasteredWords(mode: 'type', level: 'easy');
      expect(mastered, isEmpty);

      final mistakes = await repository.getFrequentMistakesExcludingMastered(mode: 'type', level: 'easy');
      expect(mistakes, isEmpty);
    });

    test('Accuracy formula: correct / (correct + wrong) * 100%, skipped strictly excluded from accuracy', () async {
      // 10 correct, 2 wrong, 5 skipped
      for (int i = 0; i < 10; i++) {
        await logAttempt(id: 'c_$i', word: 'library', mode: 'type', level: 'easy', result: 'correct');
      }
      for (int i = 0; i < 2; i++) {
        await logAttempt(id: 'w_$i', word: 'library', mode: 'type', level: 'easy', result: 'wrong');
      }
      for (int i = 0; i < 5; i++) {
        await logAttempt(id: 's_$i', word: 'library', mode: 'type', level: 'easy', result: 'skipped');
      }

      final summary = await repository.getAccuracySummary(mode: 'type', level: 'easy');
      expect(summary.correct, equals(10));
      expect(summary.wrong, equals(2));
      expect(summary.skipped, equals(5));
      expect(summary.answered, equals(12));
      expect(summary.accuracyPercentage, closeTo((10 / 12) * 100, 0.01));
    });

    test('Level filtering: accuracy uses answer_log.level, word lists use words.level', () async {
      // Session in 'easy' level for word 'advantage' (even though words.level is 'medium')
      await logAttempt(id: 'att_cross_1', word: 'advantage', mode: 'type', level: 'easy', result: 'correct');
      await logAttempt(id: 'att_cross_2', word: 'advantage', mode: 'type', level: 'easy', result: 'correct');
      await logAttempt(id: 'att_cross_3', word: 'advantage', mode: 'type', level: 'easy', result: 'correct');

      // Accuracy filter by session level 'easy'
      final summaryEasy = await repository.getAccuracySummary(mode: 'type', level: 'easy');
      expect(summaryEasy.answered, equals(3));
      expect(summaryEasy.accuracyPercentage, equals(100.0));

      final summaryMedium = await repository.getAccuracySummary(mode: 'type', level: 'medium');
      expect(summaryMedium.answered, equals(0));

      // Word lists filter by words.level ('medium')
      final masteredEasy = await repository.getMasteredWords(mode: 'type', level: 'easy');
      expect(masteredEasy, isEmpty, reason: 'advantage has words.level=medium, so level=easy returns empty');

      final masteredMedium = await repository.getMasteredWords(mode: 'type', level: 'medium');
      expect(masteredMedium.length, equals(1));
      expect(masteredMedium.first.word, equals('advantage'));

      // Level 'all' or null includes it
      final masteredAll = await repository.getMasteredWords(mode: 'type', level: 'all');
      expect(masteredAll.length, equals(1));
      expect(masteredAll.first.word, equals('advantage'));
    });

    test('Streak logic: exactly 3 consecutive correct required, broken by wrong, skipped is neutral', () async {
      // 1. Exactly 3 correct in a row -> Mastered
      await logAttempt(id: 'st_1', word: 'library', mode: 'type', level: 'easy', result: 'correct', answeredAt: 100);
      await logAttempt(id: 'st_2', word: 'library', mode: 'type', level: 'easy', result: 'correct', answeredAt: 200);
      expect((await repository.getMasteredWords(mode: 'type', level: 'easy')), isEmpty, reason: '2 correct is not enough');

      await logAttempt(id: 'st_3', word: 'library', mode: 'type', level: 'easy', result: 'correct', answeredAt: 300);
      final mastered1 = await repository.getMasteredWords(mode: 'type', level: 'easy');
      expect(mastered1.length, equals(1));
      expect(mastered1.first.word, equals('library'));

      // 2. Broken by a subsequent wrong answer -> No longer mastered
      await logAttempt(id: 'st_4', word: 'library', mode: 'type', level: 'easy', result: 'wrong', answeredAt: 400);
      expect((await repository.getMasteredWords(mode: 'type', level: 'easy')), isEmpty, reason: 'Streak broken by wrong');

      // 3. Skipped in between does NOT break streak
      await logAttempt(id: 'st_5', word: 'library', mode: 'type', level: 'easy', result: 'correct', answeredAt: 500);
      await logAttempt(id: 'st_6', word: 'library', mode: 'type', level: 'easy', result: 'skipped', answeredAt: 600); // Skipped ignored
      await logAttempt(id: 'st_7', word: 'library', mode: 'type', level: 'easy', result: 'correct', answeredAt: 700);
      expect((await repository.getMasteredWords(mode: 'type', level: 'easy')), isEmpty, reason: 'Only 2 correct so far (since wrong at 400)');

      // 4. Regains mastered status after 3rd consecutive correct
      await logAttempt(id: 'st_8', word: 'library', mode: 'type', level: 'easy', result: 'correct', answeredAt: 800);
      final mastered2 = await repository.getMasteredWords(mode: 'type', level: 'easy');
      expect(mastered2.length, equals(1));
      expect(mastered2.first.word, equals('library'));
      expect(mastered2.first.lastAnsweredAt, equals(800));
    });

    test('Mode separation: type mode and choice mode operate independently', () async {
      // 3 correct in choice mode
      await logAttempt(id: 'ch_1', word: 'initiative', mode: 'choice', level: 'medium', result: 'correct', answeredAt: 100);
      await logAttempt(id: 'ch_2', word: 'initiative', mode: 'choice', level: 'medium', result: 'correct', answeredAt: 200);
      await logAttempt(id: 'ch_3', word: 'initiative', mode: 'choice', level: 'medium', result: 'correct', answeredAt: 300);

      // 1 wrong in type mode
      await logAttempt(id: 'ty_1', word: 'initiative', mode: 'type', level: 'medium', result: 'wrong', answeredAt: 400);

      // Choice mode has mastered
      final masteredChoice = await repository.getMasteredWords(mode: 'choice', level: 'medium');
      expect(masteredChoice.map((m) => m.word), contains('initiative'));

      // Type mode does NOT have mastered
      final masteredType = await repository.getMasteredWords(mode: 'type', level: 'medium');
      expect(masteredType.map((m) => m.word), isNot(contains('initiative')));
    });

    test('Frequent mistakes: requires at least 2 attempts and wrong_count > 0', () async {
      // Only 1 attempt (wrong) -> Not in frequent mistakes
      await logAttempt(id: 'single_w', word: 'responsibility', mode: 'type', level: 'hard', result: 'wrong', answeredAt: 100);
      final list1 = await repository.getFrequentMistakeWords(mode: 'type', level: 'hard');
      expect(list1, isEmpty, reason: 'total_attempts < 2 is excluded');

      // Second attempt (wrong) -> Now has 2 attempts, wrong_count=2 -> included
      await logAttempt(id: 'second_w', word: 'responsibility', mode: 'type', level: 'hard', result: 'wrong', answeredAt: 200);
      final list2 = await repository.getFrequentMistakeWords(mode: 'type', level: 'hard');
      expect(list2.length, equals(1));
      expect(list2.first.word, equals('responsibility'));
      expect(list2.first.wrongCount, equals(2));
      expect(list2.first.totalAttempts, equals(2));
    });

    test('Mastered words are excluded from Frequent Mistakes in Dart, preserving full Top 3', () async {
      // Setup 4 words:
      // Word 1: initiative (salah 5x, tapi kemudian dijawab benar 3x berturut-turut -> Mastered)
      for (int i = 0; i < 5; i++) {
        await logAttempt(id: 'init_w_$i', word: 'initiative', mode: 'type', level: 'medium', result: 'wrong', answeredAt: 100 + i);
      }
      for (int i = 0; i < 3; i++) {
        await logAttempt(id: 'init_c_$i', word: 'initiative', mode: 'type', level: 'medium', result: 'correct', answeredAt: 200 + i);
      }

      // Word 2: curiosity (salah 4x, 1x benar -> Not mastered)
      for (int i = 0; i < 4; i++) {
        await logAttempt(id: 'cur_w_$i', word: 'curiosity', mode: 'type', level: 'medium', result: 'wrong', answeredAt: 300 + i);
      }
      await logAttempt(id: 'cur_c_0', word: 'curiosity', mode: 'type', level: 'medium', result: 'correct', answeredAt: 310);

      // Word 3: advantage (salah 3x, 1x benar -> Not mastered)
      for (int i = 0; i < 3; i++) {
        await logAttempt(id: 'adv_w_$i', word: 'advantage', mode: 'type', level: 'medium', result: 'wrong', answeredAt: 400 + i);
      }
      await logAttempt(id: 'adv_c_0', word: 'advantage', mode: 'type', level: 'medium', result: 'correct', answeredAt: 410);

      // Word 4: responsibility (salah 2x -> Not mastered)
      for (int i = 0; i < 2; i++) {
        await logAttempt(id: 'resp_w_$i', word: 'responsibility', mode: 'type', level: 'hard', result: 'wrong', answeredAt: 500 + i);
      }

      // Verify 'initiative' is indeed Mastered
      final mastered = await repository.getMasteredWords(mode: 'type', level: null);
      expect(mastered.map((m) => m.word), contains('initiative'));

      // If we query frequent mistakes with limit: 3 without exclusion, 'initiative' would be #1 (5 wrong)
      final rawMistakes = await repository.getFrequentMistakeWords(mode: 'type', level: null, limit: 3);
      expect(rawMistakes.first.word, equals('initiative'));

      // With getFrequentMistakesExcludingMastered, 'initiative' is excluded IN DART,
      // and Top 3 is still filled by curiosity, advantage, and responsibility!
      final filteredTop3 = await repository.getFrequentMistakesExcludingMastered(mode: 'type', level: null, limit: 3);
      expect(filteredTop3.length, equals(3), reason: 'Must remain full 3 items after Dart exclusion');
      expect(filteredTop3.map((m) => m.word), isNot(contains('initiative')));
      expect(filteredTop3[0].word, equals('curiosity'));
      expect(filteredTop3[0].wrongCount, equals(4));
      expect(filteredTop3[1].word, equals('advantage'));
      expect(filteredTop3[1].wrongCount, equals(3));
      expect(filteredTop3[2].word, equals('responsibility'));
      expect(filteredTop3[2].wrongCount, equals(2));
    });

    test('Inactive words (words.is_active = 0) are never included in mastered or mistakes', () async {
      // Word 'ancient_inactive' has is_active = 0
      for (int i = 0; i < 3; i++) {
        await logAttempt(id: 'inact_c_$i', word: 'ancient_inactive', mode: 'type', level: 'hard', result: 'correct');
      }
      for (int i = 0; i < 3; i++) {
        await logAttempt(id: 'inact_w_$i', word: 'ancient_inactive', mode: 'type', level: 'hard', result: 'wrong');
      }

      final mastered = await repository.getMasteredWords(mode: 'type', level: null);
      expect(mastered.map((m) => m.word), isNot(contains('ancient_inactive')));

      final mistakes = await repository.getFrequentMistakeWords(mode: 'type', level: null);
      expect(mistakes.map((m) => m.word), isNot(contains('ancient_inactive')));
    });

    test('Scalability: handles 1,000+ words without SQLite variable limit error', () async {
      final db = await appDb.database;

      // Batch insert 1,000 mastered words
      await db.transaction((txn) async {
        final batch = txn.batch();
        for (int i = 1; i <= 1000; i++) {
          final word = 'testword_$i';
          batch.insert('words', {
            'word': word,
            'level': 'easy',
            'pos': 'noun',
            'meaning_id': 'arti_$i',
            'definition_id': 'def_$i',
            'example_en': 'Example $i',
            'example_id': 'Contoh $i',
            'fallback_distractors': '[]',
            'is_active': 1,
            'ipa': 'test',
          });
          // 3 correct attempts each
          for (int att = 1; att <= 3; att++) {
            batch.insert('answer_log', {
              'attempt_id': 'batch_${i}_$att',
              'word_id': word,
              'mode': 'type',
              'level': 'easy',
              'result': 'correct',
              'hint_used': 0,
              'duration_ms': 1000,
              'answered_at': 1000000 + i * 10 + att,
            });
          }
        }
        await batch.commit(noResult: true);
      });

      // 1,000 words are mastered
      final allMastered = await repository.getMasteredWords(mode: 'type', level: 'easy');
      expect(allMastered.length, equals(1000));

      // Dart-level exclusion avoids SQLite variable limit on 1,000+ words
      final mistakes = await repository.getFrequentMistakesExcludingMastered(mode: 'type', level: 'easy', limit: 3);
      // No crash, and mastered words cleanly excluded
      expect(mistakes, isA<List<FrequentMistakeItem>>());
    });
  });
}
