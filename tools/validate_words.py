import json
import re
import sys
import os

if sys.stdout.encoding != 'utf-8':
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')


def validate():
    print("========================================================")
    print("   EjaBee Dataset Validation Suite (Python Runner)      ")
    print("========================================================\n")

    words_path = os.path.join('assets', 'words.json')
    scowl_path = os.path.join('assets', 'wordlist_scowl.txt')

    if not os.path.exists(words_path):
        print("❌ Error: assets/words.json not found!")
        sys.exit(1)
    if not os.path.exists(scowl_path):
        print("❌ Error: assets/wordlist_scowl.txt not found!")
        sys.exit(1)

    print("Loading local SCOWL dictionary for verification...")
    with open(scowl_path, 'r', encoding='utf-8') as f:
        scowl_set = set(line.strip().lower() for line in f if line.strip() and not line.startswith('#'))
    print(f"✅ Loaded {len(scowl_set)} unique SCOWL validation words.\n")

    print("Loading and parsing assets/words.json...")
    with open(words_path, 'r', encoding='utf-8') as f:
        words_list = json.load(f)

    print(f"Total entries in words.json: {len(words_list)}\n")

    if len(words_list) < 300 or len(words_list) > 500:
        print(f"❌ Error: Total words must be between 300 and 500 (found {len(words_list)})")
        sys.exit(1)

    target_word_set = set()
    counts_per_level = {'easy': 0, 'medium': 0, 'hard': 0}
    error_count = 0
    warning_count = 0

    az_regex = re.compile(r'^[a-z]+$')

    for i, item in enumerate(words_list):
        word = item.get('word', '').strip()
        level = item.get('level', '').strip().lower()
        pos = item.get('pos', '').strip()
        meaning_id = item.get('meaning_id', '').strip()
        definition_id = item.get('definition_id', '').strip()
        example_en = item.get('example_en', '').strip()
        example_id = item.get('example_id', '').strip()
        raw_distractors = item.get('fallback_distractors', [])

        if not word:
            print(f"❌ Error: Entry #{i} has empty 'word' field.")
            error_count += 1
        if not pos:
            print(f"❌ Error: '{word}' has empty 'pos' field.")
            error_count += 1
        if not meaning_id:
            print(f"❌ Error: '{word}' has empty 'meaning_id' field.")
            error_count += 1
        if not definition_id:
            print(f"❌ Error: '{word}' has empty 'definition_id' field.")
            error_count += 1
        if not example_en:
            print(f"❌ Error: '{word}' has empty 'example_en' field.")
            error_count += 1
        if not example_id:
            print(f"❌ Error: '{word}' has empty 'example_id' field.")
            error_count += 1

        if level not in counts_per_level:
            print(f"❌ Error: '{word}' has invalid level '{level}'. Must be easy, medium, or hard.")
            error_count += 1
        else:
            counts_per_level[level] += 1

        if not az_regex.match(word) or len(word) < 3:
            print(f"❌ Error: '{word}' does not satisfy lowercase a-z or length >= 3.")
            error_count += 1

        if word in target_word_set:
            print(f"❌ Error: Duplicate word '{word}' found at entry #{i}.")
            error_count += 1
        else:
            target_word_set.add(word)

        tokens = [t for t in re.findall(r"[A-Za-z0-9']+", example_en) if t]
        if len(tokens) > 15:
            print(f"⚠️ Warning: '{word}' example sentence exceeds 15 words ({len(tokens)} words): '{example_en}'")
            warning_count += 1

        stem = word[:4] if len(word) >= 5 else word[:3]
        if stem not in example_en.lower():
            print(f"⚠️ Warning: '{word}' (stem: '{stem}') might not appear in example: '{example_en}'")
            warning_count += 1

        if not isinstance(raw_distractors, list):
            print(f"❌ Error: '{word}' fallback_distractors must be a List.")
            error_count += 1
            continue

        if len(raw_distractors) != 3:
            print(f"❌ Error: '{word}' must have exactly 3 fallback_distractors (found {len(raw_distractors)}).")
            error_count += 1
            continue

        distractor_set = set()
        for d in raw_distractors:
            d = str(d).strip().lower()
            if d == word:
                print(f"❌ Error: '{word}' distractor '{d}' is identical to target word.")
                error_count += 1
            if d in distractor_set:
                print(f"❌ Error: '{word}' contains duplicate distractor '{d}'.")
                error_count += 1
            else:
                distractor_set.add(d)

            if not az_regex.match(d):
                print(f"❌ Error: '{word}' distractor '{d}' contains invalid characters (not a-z).")
                error_count += 1
            if len(d) < 3:
                print(f"❌ Error: '{word}' distractor '{d}' length < 3.")
                error_count += 1
            if d in scowl_set:
                print(f"❌ Error: '{word}' distractor '{d}' IS A VALID ENGLISH WORD in SCOWL!")
                error_count += 1

    for item in words_list:
        word = item.get('word', '').strip()
        for d in item.get('fallback_distractors', []):
            d = str(d).strip().lower()
            if d in target_word_set:
                print(f"❌ Error: '{word}' distractor '{d}' exists in the target words dataset!")
                error_count += 1

    print("\n--- Distribution Summary ---")
    for lvl, count in counts_per_level.items():
        print(f"  Level {lvl}: {count} words (requirement: >= 100)")
        if count < 100:
            print(f"❌ Error: Level '{lvl}' has only {count} words, minimum required is 100.")
            error_count += 1

    print("\n-----------------------------")
    print(f"Total words verified: {len(target_word_set)}")
    print(f"Total errors: {error_count}")
    print(f"Total warnings: {warning_count}")
    print("-----------------------------\n")

    if error_count > 0:
        print(f"❌ VALIDATION FAILED with {error_count} errors.")
        sys.exit(1)
    else:
        print("🎉 ALL VALIDATION CHECKS PASSED SUCCESSFULLY! Dataset is 100% compliant.")
        sys.exit(0)

if __name__ == '__main__':
    validate()
