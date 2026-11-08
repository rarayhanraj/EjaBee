import sqlite3
import sys

def test_replace_violates_foreign_key_restrict():
    """
    Membuktikan bahwa ConflictAlgorithm.replace (INSERT OR REPLACE) pada tabel `words`
    akan memicu IntegrityError (FOREIGN KEY constraint failed) ketika tabel anak
    `answer_log` berisi riwayat percobaan untuk kata tersebut dan PRAGMA foreign_keys = ON.
    """
    db = sqlite3.connect(':memory:')
    cursor = db.cursor()

    # 1. Aktifkan penegakan Foreign Key SQLite (sesuai AppDatabase.onConfigure & onOpen)
    cursor.execute('PRAGMA foreign_keys = ON;')
    assert cursor.execute('PRAGMA foreign_keys;').fetchone()[0] == 1

    # 2. Skema DDL resmi dari lib/data/database/app_database.dart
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

    # 3. Seed data kata awal
    cursor.execute('''
        INSERT INTO words (word, level, pos, meaning_id, definition_id, example_en, example_id, fallback_distractors, is_active)
        VALUES ('accommodate', 'medium', 'verb', 'menampung', 'menyediakan tempat', 'The hall can accommodate 500.', 'Gedung dapat menampung 500.', '[]', 1);
    ''')
    db.commit()

    # 4. User memainkan game dan mencatat hasil jawaban ke answer_log
    cursor.execute('''
        INSERT INTO answer_log (attempt_id, word_id, mode, level, result, duration_ms, answered_at)
        VALUES ('att-uuid-12345', 'accommodate', 'type', 'medium', 'correct', 2500, 1730000000);
    ''')
    db.commit()

    # 5. Jalankan sinkronisasi kata persis seperti di SqliteWordRepository.syncWordsSingleTransaction
    # Step A: Soft-deactivate existing words
    cursor.execute('UPDATE words SET is_active = 0;')

    # Step B: Batch insert dengan ConflictAlgorithm.replace (INSERT OR REPLACE)
    fk_error_triggered = False
    error_message = ""
    try:
        cursor.execute('''
            INSERT OR REPLACE INTO words (word, level, pos, meaning_id, definition_id, example_en, example_id, fallback_distractors, is_active)
            VALUES ('accommodate', 'medium', 'verb', 'menampung / memuat', 'menyediakan tempat yang memadai', 'The hall can accommodate 500 guests.', 'Gedung ini dapat menampung 500 tamu.', '[]', 1);
        ''')
        db.commit()
    except sqlite3.IntegrityError as e:
        fk_error_triggered = True
        error_message = str(e)

    db.close()
    return fk_error_triggered, error_message

if __name__ == '__main__':
    triggered, msg = test_replace_violates_foreign_key_restrict()
    print(f"FK Constraint Violation Triggered: {triggered}")
    print(f"Error Message: {msg}")
    if triggered:
        sys.exit(0)
    else:
        sys.exit(1)
