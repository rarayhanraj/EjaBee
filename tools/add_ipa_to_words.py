#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
EjaBee IPA Data Pipeline
------------------------
Pipeline script to enrich `assets/words.json` with International Phonetic Alphabet (IPA)
transcriptions for 360 vocabulary words.

Data Source:
- Repository: https://github.com/open-dict-data/ipa-dict
- File: data/en_US.txt
- Dialect: American English (General American / en-US)
- Upstream: cmudict-ipa (by @lingz) + syllabify (by @kylebgorman) + CMUdict 0.7b (Carnegie Mellon University)

Licenses:
- ipa-dict: MIT License, Copyright (c) 2016 dohliam
- cmudict-ipa: MIT License, Copyright (c) 2015 Lingdong Huang
- CMUdict: BSD-style License, Copyright (c) 1993-2015 Carnegie Mellon University

Rules for IPA Extraction:
1. Broad phonemic transcription with primary (ˈ, U+02C8) and secondary (ˌ, U+02CC) stress markers.
2. IPA string is stored WITHOUT surrounding slashes ("/"). Slashes are rendered dynamically in UI.
3. Unstressed vowel reduction in American English defaults to schwa (ə).
4. Full syllabic representation is favored over fast-speech syncope to aid spelling pedagogy (e.g. ˈkæmɝə over ˈkæmɹə).
5. Part-of-speech context and standard US lexical stress are respected (e.g. noun progress -> ˈpɹɑˌɡɹɛs, museum -> mjuˈziəm).
6. Missing words in source ('hedonist', 'perfidious') are explicitly set to null for manual review.
"""

import json
import os
import sys
import requests

DATA_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(DATA_DIR, ".."))
WORDS_JSON_PATH = os.path.join(PROJECT_ROOT, "assets", "words.json")
CACHE_DIR = os.path.join(DATA_DIR, "cache")
EN_US_TXT_PATH = os.path.join(CACHE_DIR, "en_US_ipa.txt")
IPA_DICT_URL = "https://raw.githubusercontent.com/open-dict-data/ipa-dict/master/data/en_US.txt"

CUSTOM_VARIANT_PICKS = {
    # Dialect / Stress canonical overrides matching US audio (en-US-AriaNeural)
    "tomato": "təˈmeɪˌtoʊ",
    "museum": "mjuˈziəm",
    "umbrella": "əmˈbɹɛɫə",
    "progress": "ˈpɹɑˌɡɹɛs",
    "landscape": "ˈɫændˌskeɪp",
    "discovery": "dɪˈskəvɝi",
    "emergency": "ɪˈmɝdʒənsi",
    "emotion": "ɪˈmoʊʃən",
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
        print(f"Downloading en_US.txt from {IPA_DICT_URL}...")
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

    # Check custom picks
    if word in CUSTOM_VARIANT_PICKS and CUSTOM_VARIANT_PICKS[word] in variants:
        return CUSTOM_VARIANT_PICKS[word]

    # Check full syllabic preferences
    if word in FULL_SYLLABIC_PREFERENCES and FULL_SYLLABIC_PREFERENCES[word] in variants:
        return FULL_SYLLABIC_PREFERENCES[word]

    # Default to first canonical variant in CMUdict/ipa-dict
    return variants[0]

def main():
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

        raw_ipa = ipa_map.get(word)
        selected_ipa = choose_single_variant(word, level, pos, raw_ipa)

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

    print(f"Successfully updated {WORDS_JSON_PATH}")
    print(f"Total coverage: {covered_count} / {len(words_data)} ({covered_count / len(words_data) * 100:.1f}%)")
    for lvl, (cov, tot) in level_counts.items():
        print(f"  Level {lvl}: {cov} / {tot} ({cov / tot * 100:.1f}%)")
    print(f"Missing words ({len(missing_words)}): {missing_words}")

if __name__ == "__main__":
    main()
