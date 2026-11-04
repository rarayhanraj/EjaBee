import sqlite3
import json
import sys
import os

if sys.stdout.encoding != 'utf-8':
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')

def run_tests():
    print("========================================================")
    print("   SQLite Database & Schema Verification Suite          ")
    print("========================================================\n")

    db = sqlite3.connect(':memory:')
    cursor = db.cursor()

    # 1. Test PRAGMA foreign_keys = ON
    cursor.execute('PRAGMA foreign_keys = ON;')
    fk_enabled = cursor.execute('PRAGMA foreign_keys;').fetchone()[0]
    assert fk_enabled == 1, "Foreign keys must be enabled"
    print("✅ PRAGMA foreign_keys = ON verified successfully.")

    # 2. Test Table DDLs and Indices
    cursor.execute('''
        CREATE TABLE words (
            word TEXT PRIMARY KEY,
            level TEXT NOT NULL,
            pos TEXT NOT NULL,
            meaning_id TEXT NOT NULL,
            definition_id TEXT NOT NULL,
            example_en TEXT NOT NULL,
            example_id TEXT NOT NULL,
            fallback_distractors TEXT NOT NULL,
            is_active INTEGER NOT NULL DEFAULT 1
        );
    ''')

    cursor.execute('''
        CREATE TABLE answer_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            attempt_id TEXT UNIQUE NOT NULL,
            word_id TEXT NOT NULL,
            mode TEXT NOT NULL,
            level TEXT NOT NULL,
            result TEXT NOT NULL,
            hint_used INTEGER NOT NULL DEFAULT 0,
            duration_ms INTEGER NOT NULL,
            answered_at INTEGER NOT NULL,
            FOREIGN KEY (word_id) REFERENCES words (word) ON DELETE RESTRICT
        );
    ''')

    cursor.execute('CREATE INDEX idx_answer_log_answered_at ON answer_log (answered_at);')
    cursor.execute('CREATE INDEX idx_answer_log_word_id ON answer_log (word_id);')
    cursor.execute('CREATE INDEX idx_words_level_active ON words (level, is_active);')
    print("✅ Tables and Indices created successfully.")

    # 3. Test Foreign Key Enforcement
    # Inserting answer_log without parent word must fail
    try:
        cursor.execute('''
            INSERT INTO answer_log (attempt_id, word_id, mode, level, result, duration_ms, answered_at)
            VALUES ('att-1', 'nonexistent', 'type', 'easy', 'correct', 1000, 1000000);
        ''')
        assert False, "Should have thrown Foreign Key IntegrityError"
    except sqlite3.IntegrityError:
        print("✅ Foreign Key RESTRICT verified: cannot insert log for non-existent word.")

    # Insert valid words
    words_data = [
        ('apple', 'easy', 'noun', 'apel', 'buah apel', 'An apple.', 'Sebutir apel.', '["appel"]', 1),
        ('banana', 'easy', 'noun', 'pisang', 'buah pisang', 'A banana.', 'Sebutir pisang.', '["bannana"]', 1),
        ('cherry', 'medium', 'noun', 'ceri', 'buah ceri', 'A cherry.', 'Sebutir ceri.', '["chery"]', 1),
    ]
    cursor.executemany('''
        INSERT INTO words (word, level, pos, meaning_id, definition_id, example_en, example_id, fallback_distractors, is_active)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?);
    ''', words_data)
    db.commit()
    print("✅ Initial words inserted.")

    # Insert valid log
    cursor.execute('''
        INSERT INTO answer_log (attempt_id, word_id, mode, level, result, duration_ms, answered_at)
        VALUES ('att-1', 'apple', 'type', 'easy', 'correct', 1500, 1000000);
    ''')
    db.commit()

    # Try to DELETE parent word: must FAIL because of ON DELETE RESTRICT
    try:
        cursor.execute("DELETE FROM words WHERE word = 'apple';")
        assert False, "Should have thrown Foreign Key IntegrityError on DELETE"
    except sqlite3.IntegrityError:
        print("✅ Foreign Key ON DELETE RESTRICT verified: cannot delete word with existing logs.")

    # 4. Test Idempotency with INSERT OR IGNORE on duplicate attempt_id
    cursor.execute('''
        INSERT OR IGNORE INTO answer_log (attempt_id, word_id, mode, level, result, duration_ms, answered_at)
        VALUES ('att-1', 'apple', 'type', 'easy', 'wrong', 9999, 2000000);
    ''')
    db.commit()

    count = cursor.execute("SELECT COUNT(*) FROM answer_log WHERE attempt_id = 'att-1'").fetchone()[0]
    assert count == 1, "Duplicate attempt_id must be ignored and not added"
    original_result = cursor.execute("SELECT result FROM answer_log WHERE attempt_id = 'att-1'").fetchone()[0]
    assert original_result == 'correct', "Original result must be preserved on duplicate attempt"
    print("✅ Idempotency verified: duplicate attempt_id ignored gracefully (row count remains 1).")

    # 5. Test Single-Transaction Upsert and Soft Deactivation
    # New words dataset: apple (updated), date (new), banana (removed from new dataset)
    new_words = [
        ('apple', 'easy', 'noun', 'apel manis', 'buah apel segar', 'Fresh apple.', 'Apel segar.', '["appel"]', 1),
        ('date', 'easy', 'noun', 'kurma', 'buah kurma', 'Sweet date.', 'Kurma manis.', '["daet"]', 1),
    ]

    # Single transaction:
    db.isolation_level = None # manage manually
    cursor.execute('BEGIN TRANSACTION;')
    # Step a: soft deactivate all
    cursor.execute('UPDATE words SET is_active = 0;')
    # Step b: upsert new words with is_active = 1
    cursor.executemany('''
        INSERT INTO words (word, level, pos, meaning_id, definition_id, example_en, example_id, fallback_distractors, is_active)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(word) DO UPDATE SET
            level=excluded.level,
            pos=excluded.pos,
            meaning_id=excluded.meaning_id,
            definition_id=excluded.definition_id,
            example_en=excluded.example_en,
            example_id=excluded.example_id,
            fallback_distractors=excluded.fallback_distractors,
            is_active=1;
    ''', new_words)
    cursor.execute('COMMIT;')

    # Verify soft deactivation and active counts:
    active_words = [r[0] for r in cursor.execute("SELECT word FROM words WHERE is_active = 1 ORDER BY word").fetchall()]
    assert active_words == ['apple', 'date'], f"Active words should be ['apple', 'date'], got {active_words}"

    inactive_words = [r[0] for r in cursor.execute("SELECT word FROM words WHERE is_active = 0 ORDER BY word").fetchall()]
    assert 'banana' in inactive_words and 'cherry' in inactive_words, "Old words must be soft-deactivated, not deleted"

    # Verify apple history log is still intact!
    log_check = cursor.execute("SELECT word_id, result FROM answer_log WHERE attempt_id = 'att-1'").fetchone()
    assert log_check == ('apple', 'correct'), "Historical answer_log remains fully valid with foreign key"
    print("✅ Single transaction upsert & soft deactivation verified successfully.")

    # 6. Test Analytics Queries (Accuracy with null handling, Frequent wrong words)
    # Add some mock logs
    mock_logs = [
        ('att-2', 'apple', 'type', 'easy', 'wrong', 2000, 1730500000000),
        ('att-3', 'apple', 'type', 'easy', 'wrong', 1800, 1730500001000),
        ('att-4', 'date', 'choice', 'easy', 'skipped', 1000, 1730500002000),
        ('att-5', 'date', 'choice', 'easy', 'correct', 1200, 1730500003000),
        ('att-6', 'date', 'choice', 'easy', 'wrong', 1400, 1730500004000),
    ]
    cursor.executemany('''
        INSERT INTO answer_log (attempt_id, word_id, mode, level, result, duration_ms, answered_at)
        VALUES (?, ?, ?, ?, ?, ?, ?);
    ''', mock_logs)

    # Test Summary Query:
    row = cursor.execute('''
        SELECT 
            SUM(CASE WHEN result = 'correct' THEN 1 ELSE 0 END) as correct,
            SUM(CASE WHEN result = 'wrong' THEN 1 ELSE 0 END) as wrong,
            SUM(CASE WHEN result = 'skipped' THEN 1 ELSE 0 END) as skipped
        FROM answer_log;
    ''').fetchone()
    correct, wrong, skipped = row
    answered = correct + wrong
    accuracy = (correct / answered * 100.0) if answered > 0 else None
    assert correct == 2
    assert wrong == 3
    assert skipped == 1
    assert answered == 5
    assert abs(accuracy - 40.0) < 0.01
    print(f"✅ Overall Summary verified: Answered={answered}, Correct={correct}, Wrong={wrong}, Skipped={skipped}, Accuracy={accuracy}%.")

    # Test Frequent Wrong Words query (w.is_active = 1, non-skipped attempts >= 2)
    wrong_words = cursor.execute('''
        SELECT 
            w.word,
            w.level,
            SUM(CASE WHEN a.result = 'wrong' THEN 1 ELSE 0 END) as wrong_count,
            SUM(CASE WHEN a.result IN ('correct', 'wrong') THEN 1 ELSE 0 END) as total_attempts
        FROM answer_log a
        JOIN words w ON a.word_id = w.word
        WHERE w.is_active = 1
        GROUP BY w.word
        HAVING total_attempts >= 2 AND wrong_count > 0
        ORDER BY wrong_count DESC, total_attempts DESC, w.word ASC
        LIMIT 10;
    ''').fetchall()

    assert len(wrong_words) == 2, f"Expected 2 words (apple and date), got {len(wrong_words)}"
    assert wrong_words[0][0] == 'apple' and wrong_words[0][2] == 2 and wrong_words[0][3] == 3
    print("✅ Frequent Wrong Words query verified: correctly filters active words with >= 2 non-skipped attempts.")

    # 7. Test Rollback on transaction error
    try:
        cursor.execute('BEGIN TRANSACTION;')
        cursor.execute("UPDATE words SET meaning_id = 'corrupted' WHERE word = 'apple';")
        # trigger error
        cursor.execute("INSERT INTO words (word, level, pos, meaning_id, definition_id, example_en, example_id, fallback_distractors, is_active) VALUES ('fail', NULL, 'n', 'm', 'd', 'e', 'e', 'f', 1);")
        cursor.execute('COMMIT;')
    except sqlite3.IntegrityError:
        cursor.execute('ROLLBACK;')

    meaning_after = cursor.execute("SELECT meaning_id FROM words WHERE word = 'apple'").fetchone()[0]
    assert meaning_after == 'apel manis', "Rollback must restore previous state"
    print("✅ Transaction Rollback verified: state restored after error.")

    db.close()
    print("\n🎉 ALL SQLITE DATABASE & REPOSITORY TESTS PASSED WITH 100% SUCCESS!")

if __name__ == '__main__':
    run_tests()
