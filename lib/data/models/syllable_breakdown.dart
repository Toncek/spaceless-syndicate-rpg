class SyllableBreakdown {
  final String rawSyllable;
  final String initialConsonant;
  final String vowelPattern;
  final String finalConsonant;
  final String toneMark;
  final String transcribedSyllable;
  final String transcribedSyllableSk;

  const SyllableBreakdown({
    required this.rawSyllable,
    required this.initialConsonant,
    required this.vowelPattern,
    this.finalConsonant = '',
    this.toneMark = '',
    this.transcribedSyllable = '',
    this.transcribedSyllableSk = '',
  });

  factory SyllableBreakdown.fromJson(Map<String, dynamic> json) {
    return SyllableBreakdown(
      rawSyllable: (json['raw_syllable'] ?? json['rawSyllable'] ?? '').toString(),
      initialConsonant: (json['initial_consonant'] ?? json['initialConsonant'] ?? '').toString(),
      vowelPattern: (json['vowel_pattern'] ?? json['vowelPattern'] ?? '').toString(),
      finalConsonant: (json['final_consonant'] ?? json['finalConsonant'] ?? '').toString(),
      toneMark: (json['tone_mark'] ?? json['toneMark'] ?? '').toString(),
      transcribedSyllable: (json['transcribed_syllable'] ?? json['transcribedSyllable'] ?? '').toString(),
      transcribedSyllableSk: (json['transcribed_syllable_sk'] ?? json['transcribedSyllableSk'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'raw_syllable': rawSyllable,
      'initial_consonant': initialConsonant,
      'vowel_pattern': vowelPattern,
      'final_consonant': finalConsonant,
      'tone_mark': toneMark,
      'transcribed_syllable': transcribedSyllable,
      'transcribed_syllable_sk': transcribedSyllableSk,
    };
  }

  String transcriptionFor(String lang) {
    if (lang == 'sk' && transcribedSyllableSk.isNotEmpty) {
      return transcribedSyllableSk;
    }
    return transcribedSyllable;
  }

  /// Extracts the initial Thai consonant character from the descriptor.
  String get initialConsonantChar {
    for (final rune in initialConsonant.runes) {
      if (rune >= 0x0E01 && rune <= 0x0E2E) {
        return String.fromCharCode(rune);
      }
    }
    // Fallback to rawSyllable if initialConsonant descriptor is empty
    for (final rune in rawSyllable.runes) {
      if (rune >= 0x0E01 && rune <= 0x0E2E) {
        return String.fromCharCode(rune);
      }
    }
    return '';
  }

  /// Extracts the final Thai consonant character from the descriptor.
  String get finalConsonantChar {
    for (final rune in finalConsonant.runes) {
      if (rune >= 0x0E01 && rune <= 0x0E2E) {
        return String.fromCharCode(rune);
      }
    }
    return '';
  }

  /// Consonant tone class according to Traiyang rules:
  /// - 'mid': ก จ ด ต ฎ ฏ บ ป อ
  /// - 'high': ข ฃ ฉ ฐ ถ ผ ฝ ศ ษ ส ห
  /// - 'low': all other consonants
  String get consonantToneClass {
    final char = initialConsonantChar;
    if (char.isEmpty) return 'unknown';

    const midConsonants = {'ก', 'จ', 'ด', 'ต', 'ฎ', 'ฏ', 'บ', 'ป', 'อ'};
    const highConsonants = {'ข', 'ฃ', 'ฉ', 'ฐ', 'ถ', 'ผ', 'ฝ', 'ศ', 'ษ', 'ส', 'ห'};

    if (midConsonants.contains(char)) {
      return 'mid';
    }
    if (highConsonants.contains(char)) {
      return 'high';
    }
    return 'low';
  }

  /// Kham Pen (Live) vs Kham Taai (Dead):
  /// - Live: ends in a sonorant consonant (ม น ง ย ว ณ ญ ร ล ฬ) or long vowel.
  /// - Dead: ends in a stop consonant (k/p/t: ก ข ค ฆ บ ป พ ฟ ภ ด ต ถ ท ธ ...) or short open vowel.
  bool get isLiveSyllable {
    const liveFinals = {'ม', 'น', 'ง', 'ย', 'ว', 'ณ', 'ญ', 'ร', 'ล', 'ฬ'};
    const deadFinals = {
      'ก', 'ข', 'ค', 'ฆ',
      'บ', 'ป', 'พ', 'ฟ', 'ภ',
      'ด', 'ต', 'ถ', 'ท', 'ธ', 'ฎ', 'ฏ', 'ฐ', 'ฑ', 'ฒ', 'จ', 'ช', 'ซ', 'ฌ', 'ศ', 'ษ', 'ส'
    };

    final finalChar = finalConsonantChar;
    if (finalChar.isNotEmpty) {
      if (liveFinals.contains(finalChar)) return true;
      if (deadFinals.contains(finalChar)) return false;
      return true; // Default fallback
    }

    // Open syllable (no final consonant): short vowels are Dead, long are Live
    if (vowelPattern.toLowerCase().contains('short')) {
      return false;
    }

    const shortVowels = {'ะ', 'ิ', 'ึ', 'ุ', 'ั', '็'};
    for (final rune in vowelPattern.runes) {
      if (shortVowels.contains(String.fromCharCode(rune))) {
        return false;
      }
    }
    return true;
  }

  /// Spatial classification of the vowel pattern:
  /// - 'inherent': unwritten vowels in the core
  /// - 'left': เ- แ- โ- ใ- ไ-
  /// - 'right': -า -ะ -ำ
  /// - 'top': -ิ -ี -ึ -ื -ั -็
  /// - 'bottom': -ุ -ู
  /// - 'compound': combinations like เ-ือ, เ-ีย, เ-าะ, etc.
  String get vowelSpatialZone {
    final pattern = vowelPattern;
    if (pattern.toLowerCase().contains('inherent')) {
      return 'inherent';
    }

    final hasLeft = pattern.contains('เ') || pattern.contains('แ') || pattern.contains('โ') || pattern.contains('ใ') || pattern.contains('ไ');
    final hasTop = pattern.contains('ิ') || pattern.contains('ี') || pattern.contains('ึ') || pattern.contains('ื') || pattern.contains('ั') || pattern.contains('็') || pattern.contains('ํ');
    final hasBottom = pattern.contains('ุ') || pattern.contains('ู');
    final hasRight = pattern.contains('า') || pattern.contains('ะ') || pattern.contains('ำ') || pattern.contains('อ') || pattern.contains('ย') || pattern.contains('ว');

    int zonesCount = 0;
    if (hasLeft) zonesCount++;
    if (hasTop) zonesCount++;
    if (hasBottom) zonesCount++;
    if (hasRight && !pattern.contains('ำ')) zonesCount++;

    if (zonesCount > 1 || pattern.contains('ือ') || pattern.contains('ีย') || pattern.contains('ัว')) {
      return 'compound';
    }
    if (hasLeft) return 'left';
    if (hasTop) return 'top';
    if (hasBottom) return 'bottom';
    if (hasRight || pattern.contains('ำ')) return 'right';

    return 'compound';
  }
}
