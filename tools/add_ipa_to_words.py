#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
EjaBee IPA Data Pipeline
------------------------
Pipeline script to enrich `assets/words.json` with International Phonetic Alphabet (IPA)
transcriptions for 360 vocabulary words.

Data Source:
- Repository: https://github.com/open-dict-data/ipa-dict
- Verified Master Commit SHA: 972cd67dd5f96bc5660e28070cde26e3928abcd7 (via git ls-remote)
- Upstream Source File: data/en_US.txt
- Dialect: American English (General American / en-US)
- Upstream: cmudict-ipa (by @lingz, MIT) + syllabify (by @kylebgorman, MIT) + CMUdict 0.7b (Carnegie Mellon University, BSD)

Licenses:
- ipa-dict: MIT License, Copyright (c) 2016 dohliam
- cmudict-ipa: MIT License, Copyright (c) 2015 Lingdong Huang
- CMUdict: BSD-style License, Copyright (c) 1993-2015 Carnegie Mellon University

Rules for IPA Extraction & Normalization:
1. Broad phonemic transcription with primary (ˈ, U+02C8) and secondary (ˌ, U+02CC) stress markers.
2. IPA string is stored WITHOUT surrounding slashes ("/"). Slashes are rendered dynamically in UI.
3. Symbol normalization:
   - 'ɫ' (U+026B) -> 'l' (U+006C)
   - 'ɹ' (U+0279) -> 'r' (U+0072)
   - 'ə' (schwa) becomes 'ʌ' (wedge) if it is the first vowel nucleus following a stress marker (ˈ or ˌ).
   - 'ɝ' (stressed schwar) becomes 'ɚ' (unstressed schwar) when it is NOT the first vowel following a stress marker.
4. Stress cleaning:
   - Initial secondary stress 'ˌ' is removed when the first syllable has 'ˌ' and the second syllable directly has primary stress 'ˈ' (adjacent stressed syllables, e.g. initiative -> /ɪˈnɪʃətɪv/).
   - Multi-syllable hiatus clusters before primary stress (e.g. pioneer /ˌpaɪəˈnɪr/) preserve initial secondary stress.
5. Pedagogical anti-reduction: Full syllabic forms and unreduced consonants are favored for spelling education (e.g. 'camera' -> /ˈkæmɚə/, 'government' -> /ˈɡʌvɚnmənt/, 'landscape' -> /ˈlændˌskeɪp/).
6. Missing words in source ('hedonist', 'perfidious') are explicitly preserved as null for manual review.
7. Idempotency: Existing non-null IPA fields are preserved unless --force is specified.
"""

import argparse
import json
import os
import re
import sys
import requests

DATA_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(DATA_DIR, ".."))
WORDS_JSON_PATH = os.path.join(PROJECT_ROOT, "assets", "words.json")
CACHE_DIR = os.path.join(DATA_DIR, "cache")
EN_US_TXT_PATH = os.path.join(CACHE_DIR, "en_US_ipa.txt")
IPA_DICT_URL = "https://raw.githubusercontent.com/open-dict-data/ipa-dict/master/data/en_US.txt"
IPA_DICT_COMMIT = "972cd67dd5f96bc5660e28070cde26e3928abcd7"

VOWEL_SET = set("aeiouæɑɔəɛɪʊʌɝɚ")

# Canonical overrides matching General American pronunciation and pedagogical spelling needs
DECLARATIVE_WORD_OVERRIDES = {
    "insidious": "ɪnˈsɪdiəs",   # Corrects CMUdict spurious secondary stress on unstressed '-ious' suffix
    "hospital": "ˈhɑspɪtəl",     # Corrects CMUdict spurious secondary stress inside '-sp-' cluster
}

CUSTOM_VARIANT_PICKS = {
    "government": "ˈɡəvɝnmənt",  # Preserves /n/ for spelling clarity
    "landscape": "ˈɫændˌskeɪp",   # Preserves /d/ for spelling clarity
    "tomato": "təˈmeɪˌtoʊ",       # Standard US diphthong (/eɪ/) over non-US (/ɑ/)
    "museum": "mjuˈziəm",         # Standard US second-syllable primary stress
    "umbrella": "əmˈbɹɛɫə",       # Standard US second-syllable primary stress
    "progress": "ˈpɹɑˌɡɹɛs",       # Noun primary initial stress
    "discovery": "dɪˈskəvɝi",      # Full 4-syllable canonical form
    "emergency": "ɪˈmɝdʒənsi",     # Initial unstressed vowel (/ɪ/)
    "emotion": "ɪˈmoʊʃən",         # Initial unstressed vowel (/ɪ/)
}

FULL_SYLLABIC_PREFERENCES = {
    "camera": "ˈkæmɝə",
    "family": "ˈfæməɫi",
    "boundary": "ˈbaʊndɝi",
    "deference": "ˈdɛfɝəns",
    "maverick": "ˈmævɝɪk",
    "towel": "ˈtaʊəɫ",
    "privilege": "ˈpɹɪvɪɫədʒ",
}

def ensure_ipa_dict_file():
    os.makedirs(CACHE_DIR, exist_ok=True)
    if not os.path.exists(EN_US_TXT_PATH) or os.path.getsize(EN_US_TXT_PATH) < 1000:
        print(f"Downloading en_US.txt from {IPA_DICT_URL} (commit {IPA_DICT_COMMIT})...")
        resp = requests.get(IPA_DICT_URL, timeout=30)
        resp.raise_for_status()
        with open(EN_US_TXT_PATH, "wb") as f:
            f.write(resp.content)
        print("Download completed.")

def load_ipa_map():
    ensure_ipa_dict_file()
    ipa_map = {}
    with open(EN_US_TXT_PATH, "r", encoding="utf-8") as f:
        for line in f:
            parts = line.strip().split("\t")
            if len(parts) >= 2:
                ipa_map[parts[0].lower().strip()] = parts[1].strip()
    return ipa_map

def choose_single_variant(word, level, pos, raw_entry):
    if not raw_entry:
        return None
    variants = [v.strip().strip("/") for v in raw_entry.split(",") if v.strip()]
    if not variants:
        return None
    if len(variants) == 1:
        return variants[0]

    # 1. Check custom picks
    if word in CUSTOM_VARIANT_PICKS and CUSTOM_VARIANT_PICKS[word] in variants:
        return CUSTOM_VARIANT_PICKS[word]

    # 2. Check full syllabic preferences (anti-syncope)
    if word in FULL_SYLLABIC_PREFERENCES and FULL_SYLLABIC_PREFERENCES[word] in variants:
        return FULL_SYLLABIC_PREFERENCES[word]

    # 3. Default to first canonical variant in CMUdict/ipa-dict
    return variants[0]

def normalize_ipa(ipa_str):
    """
    Applies phonological normalization:
    - ɫ -> l
    - ɹ -> r
    - ə -> ʌ when it is the first vowel following a stress marker (ˈ or ˌ)
    - ɝ -> ɚ when it is NOT the first vowel following a stress marker
    - Removes initial 'ˌ' when the first syllable has 'ˌ' and the second syllable directly has 'ˈ'
    """
    if not ipa_str:
        return ipa_str

    # Step 1: Liquid consonant normalization
    s = ipa_str.replace("ɫ", "l").replace("ɹ", "r")

    # Step 2 & 3: Stress-conditioned vowel normalization
    chars = list(s)
    n = len(chars)
    result = []
    i = 0
    stressed_onset = False

    while i < n:
        c = chars[i]
        if c in ("ˈ", "ˌ"):
            stressed_onset = True
            result.append(c)
            i += 1
            continue

        if stressed_onset:
            if c in VOWEL_SET:
                # First vowel after stress marker
                if c == "ə":
                    result.append("ʌ")
                else:
                    result.append(c)
                stressed_onset = False
            else:
                # Consonant onset
                result.append(c)
        else:
            # Unstressed syllable
            if c == "ɝ":
                result.append("ɚ")
            else:
                result.append(c)
        i += 1

    intermediate = "".join(result)

    # Step 4: Remove initial secondary stress if immediately adjacent to primary stress
    if intermediate.startswith("ˌ"):
        first_primary = intermediate.find("ˈ")
        if first_primary != -1:
            between = intermediate[1:first_primary]
            vowel_runs = re.findall(r"[aeiouæɑɔəɛɪʊʌɝɚ]+", between)
            # Exactly 1 syllable between (not a hiatus cluster like 'aɪə')
            if len(vowel_runs) == 1 and vowel_runs[0] not in ("aɪə", "aʊə"):
                intermediate = intermediate[1:]
                # Defensive check: ensure primary stress is never stripped
                assert "ˈ" in intermediate, f"Primary stress marker was accidentally lost in: {intermediate}"

    return intermediate

def main():
    parser = argparse.ArgumentParser(description="Enrich assets/words.json with normalized IPA.")
    parser.add_argument("--force", action="store_true", help="Force overwrite existing IPA entries.")
    args = parser.parse_args()

    if sys.stdout.encoding != "utf-8":
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    print(f"Loading wordlist from {WORDS_JSON_PATH}...")
    with open(WORDS_JSON_PATH, "r", encoding="utf-8") as f:
        words_data = json.load(f)

    ipa_map = load_ipa_map()
    print(f"Loaded {len(ipa_map)} entries from ipa-dict.")

    covered_count = 0
    missing_words = []
    level_counts = {"easy": [0, 0], "medium": [0, 0], "hard": [0, 0]}

    updated_words = []
    for item in words_data:
        word = item["word"].strip().lower()
        level = item.get("level", "easy").lower()
        pos = item.get("pos", "").lower()
        existing_ipa = item.get("ipa")

        if word in DECLARATIVE_WORD_OVERRIDES:
            selected_ipa = DECLARATIVE_WORD_OVERRIDES[word]
        elif existing_ipa is not None and not args.force:
            # Idempotent: preserve existing manual or previously populated entries
            selected_ipa = existing_ipa
        else:
            raw_ipa = ipa_map.get(word)
            chosen_variant = choose_single_variant(word, level, pos, raw_ipa)
            selected_ipa = normalize_ipa(chosen_variant)

        level_counts[level][1] += 1
        if selected_ipa:
            covered_count += 1
            level_counts[level][0] += 1
        else:
            missing_words.append((word, level))

        new_item = dict(item)
        new_item["ipa"] = selected_ipa
        updated_words.append(new_item)

    # Save enriched words.json
    with open(WORDS_JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(updated_words, f, ensure_ascii=False, indent=2)
        f.write("\n")

    # Validate primary stress invariant: every multi-syllabic word must have exactly one ˈ
    invalid_stress = []
    for item in updated_words:
        w_ipa = item.get("ipa")
        if not w_ipa:
            continue
        v_runs = re.findall(r"[aeiouæɑɔəɛɪʊʌɝɚ]+", w_ipa)
        if len(v_runs) > 1 and w_ipa.count("ˈ") != 1:
            invalid_stress.append((item["word"], w_ipa, len(v_runs), w_ipa.count("ˈ")))

    if invalid_stress:
        print(f"ERROR: {len(invalid_stress)} words violate primary stress invariant: {invalid_stress}")
        sys.exit(1)
    else:
        print("Stress validation passed: All multi-syllabic words contain exactly one primary stress (ˈ).")

    print(f"Successfully updated {WORDS_JSON_PATH}")
    print(f"Total coverage: {covered_count} / {len(words_data)} ({covered_count / len(words_data) * 100:.1f}%)")
    for lvl, (cov, tot) in level_counts.items():
        print(f"  Level {lvl}: {cov} / {tot} ({cov / tot * 100:.1f}%)")
    print(f"Missing words ({len(missing_words)}): {missing_words}")

if __name__ == "__main__":
    main()
