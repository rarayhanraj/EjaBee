import 'dart:convert';

/// Represents a vocabulary entry in EjaBee
class WordModel {
  final String word;
  final String level; // easy, medium, hard
  final String pos; // noun, verb, adjective, adverb, etc.
  final String meaningId;
  final String definitionId;
  final String exampleEn;
  final String exampleId;
  final List<String> fallbackDistractors;
  final bool isActive;
  final String? ipa;

  const WordModel({
    required this.word,
    required this.level,
    required this.pos,
    required this.meaningId,
    required this.definitionId,
    required this.exampleEn,
    required this.exampleId,
    required this.fallbackDistractors,
    this.isActive = true,
    this.ipa,
  });

  Map<String, dynamic> toMap() {
    return {
      'word': word.toLowerCase().trim(),
      'level': level.toLowerCase().trim(),
      'pos': pos.trim(),
      'meaning_id': meaningId.trim(),
      'definition_id': definitionId.trim(),
      'example_en': exampleEn.trim(),
      'example_id': exampleId.trim(),
      'fallback_distractors': jsonEncode(fallbackDistractors),
      'is_active': isActive ? 1 : 0,
      'ipa': ipa,
    };
  }

  factory WordModel.fromMap(Map<String, dynamic> map) {
    List<String> distractors = [];
    final rawDistractors = map['fallback_distractors'];
    if (rawDistractors is String) {
      try {
        final decoded = jsonDecode(rawDistractors);
        if (decoded is List) {
          distractors = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        distractors = [];
      }
    } else if (rawDistractors is List) {
      distractors = rawDistractors.map((e) => e.toString()).toList();
    }

    return WordModel(
      word: (map['word'] as String).toLowerCase().trim(),
      level: (map['level'] as String).toLowerCase().trim(),
      pos: (map['pos'] as String?)?.trim() ?? '',
      meaningId: (map['meaning_id'] as String?)?.trim() ?? '',
      definitionId: (map['definition_id'] as String?)?.trim() ?? '',
      exampleEn: (map['example_en'] as String?)?.trim() ?? '',
      exampleId: (map['example_id'] as String?)?.trim() ?? '',
      fallbackDistractors: distractors,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      ipa: map['ipa'] as String?,
    );
  }

  factory WordModel.fromJson(Map<String, dynamic> json) {
    List<String> distractors = [];
    if (json['fallback_distractors'] is List) {
      distractors = (json['fallback_distractors'] as List).map((e) => e.toString()).toList();
    }
    return WordModel(
      word: (json['word'] as String).toLowerCase().trim(),
      level: (json['level'] as String).toLowerCase().trim(),
      pos: (json['pos'] as String?) ?? '',
      meaningId: (json['meaning_id'] as String?) ?? '',
      definitionId: (json['definition_id'] as String?) ?? '',
      exampleEn: (json['example_en'] as String?) ?? '',
      exampleId: (json['example_id'] as String?) ?? '',
      fallbackDistractors: distractors,
      isActive: (json['is_active'] as bool?) ?? true,
      ipa: json['ipa'] as String?,
    );
  }

  WordModel copyWith({
    String? word,
    String? level,
    String? pos,
    String? meaningId,
    String? definitionId,
    String? exampleEn,
    String? exampleId,
    List<String>? fallbackDistractors,
    bool? isActive,
    String? ipa,
  }) {
    return WordModel(
      word: word != null ? word.toLowerCase().trim() : this.word,
      level: level != null ? level.toLowerCase().trim() : this.level,
      pos: pos ?? this.pos,
      meaningId: meaningId ?? this.meaningId,
      definitionId: definitionId ?? this.definitionId,
      exampleEn: exampleEn ?? this.exampleEn,
      exampleId: exampleId ?? this.exampleId,
      fallbackDistractors: fallbackDistractors ?? this.fallbackDistractors,
      isActive: isActive ?? this.isActive,
      ipa: ipa ?? this.ipa,
    );
  }
}
