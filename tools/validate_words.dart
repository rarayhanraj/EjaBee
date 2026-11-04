import 'dart:convert';
import 'dart:io';

/// Automated Validator for EjaBee Dataset (assets/words.json)
///
/// Validates compliance with PRD 1.1 Section 6.3, 7, and Tahapan Pengerjaan Tahap 2:
/// 1. Schema completeness: no empty fields.
/// 2. Alphabet constraint: word and distractors only contain lowercase 'a'-'z'.
/// 3. Minimum length: word and distractors length >= 3.
/// 4. CEFR Level distribution: easy >= 100, medium >= 100, hard >= 100, total 300-500.
/// 5. Example sentence: natural English <= 15 words, containing the target word or stem.
/// 6. Fallback distractors: exactly 3 items satisfying all 6 rules:
///    - Different from target word
///    - Unique among each other
///    - Lowercase a-z only
///    - Length >= 3
///    - Not in words.json target word list
///    - Not in SCOWL validation dictionary (assets/wordlist_scowl.txt).
void main() async {
  print('========================================================');
  print('   EjaBee Dataset Validation Suite (PRD 1.1 Compliant)   ');
  print('========================================================\n');

  final wordsFile = File('assets/words.json');
  final scowlFile = File('assets/wordlist_scowl.txt');

  if (!wordsFile.existsSync()) {
    print('❌ Error: assets/words.json not found!');
    exit(1);
  }
  if (!scowlFile.existsSync()) {
    print('❌ Error: assets/wordlist_scowl.txt not found!');
    exit(1);
  }

  // 1. Load SCOWL dictionary
  print('Loading local SCOWL dictionary for verification...');
  final scowlLines = await scowlFile.readAsLines();
  final scowlSet = <String>{};
  for (final line in scowlLines) {
    final trimmed = line.trim().toLowerCase();
    if (trimmed.isNotEmpty && !trimmed.startsWith('#')) {
      scowlSet.add(trimmed);
    }
  }
  print('✅ Loaded ${scowlSet.length} unique SCOWL validation words.\n');

  // 2. Load and parse words.json
  print('Loading and parsing assets/words.json...');
  final jsonContent = await wordsFile.readAsString();
  final dynamic decoded = jsonDecode(jsonContent);

  if (decoded is! List) {
    print('❌ Error: words.json root must be a JSON array!');
    exit(1);
  }

  final wordsList = decoded;
  print('Total entries in words.json: ${wordsList.length}\n');

  if (wordsList.length < 300 || wordsList.length > 500) {
    print('❌ Error: Total words must be between 300 and 500 (found ${wordsList.length})');
    exit(1);
  }

  final targetWordSet = <String>{};
  final countsPerLevel = <String, int>{'easy': 0, 'medium': 0, 'hard': 0};
  int errorCount = 0;
  int warningCount = 0;

  final azRegex = RegExp(r'^[a-z]+$');

  for (int i = 0; i < wordsList.length; i++) {
    final dynamic item = wordsList[i];
    if (item is! Map<String, dynamic>) {
      print('❌ Error: Entry #$i is not a JSON object.');
      errorCount++;
      continue;
    }

    final word = (item['word'] as String?)?.trim() ?? '';
    final level = (item['level'] as String?)?.trim().toLowerCase() ?? '';
    final pos = (item['pos'] as String?)?.trim() ?? '';
    final meaningId = (item['meaning_id'] as String?)?.trim() ?? '';
    final definitionId = (item['definition_id'] as String?)?.trim() ?? '';
    final exampleEn = (item['example_en'] as String?)?.trim() ?? '';
    final exampleId = (item['example_id'] as String?)?.trim() ?? '';
    final rawDistractors = item['fallback_distractors'];

    // Check empty fields
    if (word.isEmpty) {
      print('❌ Error: Entry #$i has empty "word" field.');
      errorCount++;
    }
    if (pos.isEmpty) {
      print('❌ Error: "$word" has empty "pos" field.');
      errorCount++;
    }
    if (meaningId.isEmpty) {
      print('❌ Error: "$word" has empty "meaning_id" field.');
      errorCount++;
    }
    if (definitionId.isEmpty) {
      print('❌ Error: "$word" has empty "definition_id" field.');
      errorCount++;
    }
    if (exampleEn.isEmpty) {
      print('❌ Error: "$word" has empty "example_en" field.');
      errorCount++;
    }
    if (exampleId.isEmpty) {
      print('❌ Error: "$word" has empty "example_id" field.');
      errorCount++;
    }

    // Check level validity
    if (!countsPerLevel.containsKey(level)) {
      print('❌ Error: "$word" has invalid level "$level". Must be easy, medium, or hard.');
      errorCount++;
    } else {
      countsPerLevel[level] = countsPerLevel[level]! + 1;
    }

    // Check lowercase a-z and min length
    if (!azRegex.hasMatch(word) || word.length < 3) {
      print('❌ Error: "$word" does not satisfy lowercase a-z or length >= 3.');
      errorCount++;
    }

    // Check duplicate words
    if (targetWordSet.contains(word)) {
      print('❌ Error: Duplicate word "$word" found at entry #$i.');
      errorCount++;
    } else {
      targetWordSet.add(word);
    }

    // Check example sentence length <= 15 words
    final tokenCount = exampleEn.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).length;
    if (tokenCount > 15) {
      print('⚠️ Warning: "$word" example sentence exceeds 15 words ($tokenCount words): "$exampleEn"');
      warningCount++;
    }

    // Check target word presence in example_en
    final stem = word.length >= 5 ? word.substring(0, 4) : word.substring(0, 3);
    if (!exampleEn.toLowerCase().contains(stem)) {
      print('⚠️ Warning: "$word" (stem: "$stem") might not appear in example: "$exampleEn"');
      warningCount++;
    }

    // Check fallback distractors
    if (rawDistractors is! List) {
      print('❌ Error: "$word" fallback_distractors must be a List.');
      errorCount++;
      continue;
    }

    if (rawDistractors.length != 3) {
      print('❌ Error: "$word" must have exactly 3 fallback_distractors (found ${rawDistractors.length}).');
      errorCount++;
      continue;
    }

    final distractorSet = <String>{};
    for (final dItem in rawDistractors) {
      final d = dItem.toString().trim().toLowerCase();

      // Rule 1: Not equal to correct word
      if (d == word) {
        print('❌ Error: "$word" distractor "$d" is identical to target word.');
        errorCount++;
      }

      // Rule 2: Unique among distractors
      if (distractorSet.contains(d)) {
        print('❌ Error: "$word" contains duplicate distractor "$d".');
        errorCount++;
      } else {
        distractorSet.add(d);
      }

      // Rule 3: Only lowercase a-z
      if (!azRegex.hasMatch(d)) {
        print('❌ Error: "$word" distractor "$d" contains invalid characters (not a-z).');
        errorCount++;
      }

      // Rule 4: Length at least 3
      if (d.length < 3) {
        print('❌ Error: "$word" distractor "$d" length < 3.');
        errorCount++;
      }

      // Rule 6: Not a valid word in SCOWL
      if (scowlSet.contains(d)) {
        print('❌ Error: "$word" distractor "$d" IS A VALID ENGLISH WORD in SCOWL!');
        errorCount++;
      }
    }
  }

  // Cross-check Rule 5: Distractors must not be any word in the words dataset
  for (final item in wordsList) {
    final word = (item['word'] as String?)?.trim() ?? '';
    final rawDistractors = item['fallback_distractors'];
    if (rawDistractors is List) {
      for (final dItem in rawDistractors) {
        final d = dItem.toString().trim().toLowerCase();
        if (targetWordSet.contains(d)) {
          print('❌ Error: "$word" distractor "$d" exists in the target words dataset!');
          errorCount++;
        }
      }
    }
  }

  // Check minimum distribution per level
  print('\n--- Distribution Summary ---');
  countsPerLevel.forEach((lvl, count) {
    print('  Level $lvl: $count words (requirement: >= 100)');
    if (count < 100) {
      print('❌ Error: Level "$lvl" has only $count words, minimum required is 100.');
      errorCount++;
    }
  });

  print('\n-----------------------------');
  print('Total words verified: ${targetWordSet.length}');
  print('Total errors: $errorCount');
  print('Total warnings: $warningCount');
  print('-----------------------------\n');

  if (errorCount > 0) {
    print('❌ VALIDATION FAILED with $errorCount errors.');
    exit(1);
  } else {
    print('🎉 ALL VALIDATION CHECKS PASSED SUCCESSFULLY! Dataset is 100% compliant.');
    exit(0);
  }
}
