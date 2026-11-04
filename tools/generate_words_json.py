import json
import re
import os
from words_easy import WORDS_EASY
from words_medium import WORDS_MEDIUM
from words_hard import WORDS_HARD

def load_scowl():
    scowl_path = os.path.join('assets', 'wordlist_scowl.txt')
    with open(scowl_path, 'r', encoding='utf-8') as f:
        return set(line.strip().lower() for line in f if line.strip())

def generate_mutations(word, scowl_set, all_words_set):
    """Generate candidate misspellings that satisfy all 6 PRD rules."""
    candidates = []
    
    # 1. Swap adjacent letters (not first/last unless necessary)
    for i in range(len(word) - 1):
        if word[i] != word[i+1]:
            cand = word[:i] + word[i+1] + word[i] + word[i+2:]
            candidates.append(cand)

    # 2. Double a consonant or vowel
    for i in range(len(word)):
        cand = word[:i] + word[i] + word[i:]
        candidates.append(cand)

    # 3. Omit a doubled letter or non-essential letter
    if len(word) > 3:
        for i in range(len(word)):
            cand = word[:i] + word[i+1:]
            candidates.append(cand)

    # 4. Common phonetic / vowel confusions
    vowels = {'a': 'e', 'e': 'a', 'i': 'e', 'o': 'u', 'u': 'o'}
    for i, ch in enumerate(word):
        if ch in vowels:
            cand = word[:i] + vowels[ch] + word[i+1:]
            candidates.append(cand)

    # 5. Ph / f, c / k, tion / shon
    if 'ph' in word:
        candidates.append(word.replace('ph', 'f', 1))
    if 'f' in word:
        candidates.append(word.replace('f', 'ph', 1))
    if 'tion' in word:
        candidates.append(word.replace('tion', 'shun', 1))
        candidates.append(word.replace('tion', 'sion', 1))
    if 'sion' in word:
        candidates.append(word.replace('sion', 'shun', 1))

    # Append terminal typos if needed
    candidates.append(word + 'e')
    candidates.append(word + 'y')

    valid = []
    for c in candidates:
        c = c.lower().strip()
        if (c != word and
            len(c) >= 3 and
            re.match(r'^[a-z]+$', c) and
            c not in all_words_set and
            c not in scowl_set and
            c not in valid):
            valid.append(c)
    return valid

def main():
    scowl_set = load_scowl()
    print(f"Loaded {len(scowl_set)} SCOWL words for validation.")

    datasets = [
        ("easy", WORDS_EASY),
        ("medium", WORDS_MEDIUM),
        ("hard", WORDS_HARD),
    ]

    all_target_words = set()
    for level, words in datasets:
        for item in words:
            w = item['word'].lower().strip()
            if w in all_target_words:
                raise ValueError(f"Duplicate word found across datasets: {w}")
            all_target_words.add(w)

    print(f"Total unique target words across all 3 levels: {len(all_target_words)}")

    final_word_list = []
    total_distractors_checked = 0
    total_distractors_fixed = 0

    for level, words in datasets:
        print(f"\nProcessing {level} ({len(words)} words)...")
        for item in words:
            w = item['word'].lower().strip()
            assert re.match(r'^[a-z]{3,}$', w), f"Invalid word format: {w}"

            # Check example word count
            ex_words = re.findall(r"[A-Za-z0-9']+", item['example_en'])
            if len(ex_words) > 15:
                print(f"  Warning: example_en for '{w}' has {len(ex_words)} words: {item['example_en']}")

            # Check presence of target word in example_en
            ex_lower = item['example_en'].lower()
            stem = w[:4] if len(w) >= 5 else w[:3]
            if stem not in ex_lower:
                print(f"  Warning: word '{w}' (stem '{stem}') may be missing in: {item['example_en']}")

            # Verify and fix distractors
            verified_distractors = []
            for d in item.get('distractors', []):
                d = d.lower().strip()
                total_distractors_checked += 1
                # Check all 6 criteria:
                # 1. diff from word
                # 2. unique
                # 3. a-z only
                # 4. len >= 3
                # 5. not in all_target_words
                # 6. not in scowl_set
                if (d != w and
                    re.match(r'^[a-z]{3,}$', d) and
                    d not in verified_distractors and
                    d not in all_target_words and
                    d not in scowl_set):
                    verified_distractors.append(d)
                else:
                    # In SCOWL or invalid
                    total_distractors_fixed += 1

            if len(verified_distractors) < 3:
                # Generate new valid distractors
                mutations = generate_mutations(w, scowl_set, all_target_words)
                for mut in mutations:
                    if mut not in verified_distractors:
                        verified_distractors.append(mut)
                        if len(verified_distractors) == 3:
                            break

            assert len(verified_distractors) == 3, f"Failed to get 3 valid distractors for '{w}': got {verified_distractors}"

            entry = {
                "word": w,
                "level": level,
                "pos": item['pos'].strip(),
                "meaning_id": item['meaning_id'].strip(),
                "definition_id": item['definition_id'].strip(),
                "example_en": item['example_en'].strip(),
                "example_id": item['example_id'].strip(),
                "fallback_distractors": verified_distractors,
                "is_active": True
            }
            final_word_list.append(entry)

    out_path = os.path.join('assets', 'words.json')
    with open(out_path, 'w', encoding='utf-8') as f:
        json.dump(final_word_list, f, ensure_ascii=False, indent=2)

    print(f"\n==========================================")
    print(f"Successfully generated {out_path}!")
    print(f"Total entries: {len(final_word_list)}")
    print(f"Total distractors checked: {total_distractors_checked}")
    print(f"Total distractors replaced/fixed via SCOWL: {total_distractors_fixed}")
    print(f"Easy count: {sum(1 for x in final_word_list if x['level'] == 'easy')}")
    print(f"Medium count: {sum(1 for x in final_word_list if x['level'] == 'medium')}")
    print(f"Hard count: {sum(1 for x in final_word_list if x['level'] == 'hard')}")
    print(f"==========================================")

if __name__ == '__main__':
    main()
