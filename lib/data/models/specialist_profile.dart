// ignore_for_file: constant_identifier_names

enum SpecialistType {
  STREET_FIXER,
  PHONETIC_ANALYST,
  CRYPTOGRAPHER;

  String get displayName {
    switch (this) {
      case SpecialistType.STREET_FIXER:
        return 'Street Fixer';
      case SpecialistType.PHONETIC_ANALYST:
        return 'Phonetic Analyst';
      case SpecialistType.CRYPTOGRAPHER:
        return 'Cryptographer';
    }
  }

  String get codename {
    switch (this) {
      case SpecialistType.STREET_FIXER:
        return 'Chai "The Crowbar"';
      case SpecialistType.PHONETIC_ANALYST:
        return 'Noi "Echo"';
      case SpecialistType.CRYPTOGRAPHER:
        return 'Dr. Vanya';
    }
  }

  String get primaryToolName {
    switch (this) {
      case SpecialistType.STREET_FIXER:
        return 'Font Inspector Loupe';
      case SpecialistType.PHONETIC_ANALYST:
        return 'Kham Phuan Oscilloscope';
      case SpecialistType.CRYPTOGRAPHER:
        return 'Syntactic Laser & Syllable X-Ray';
    }
  }

  String get specialtyDescription {
    switch (this) {
      case SpecialistType.STREET_FIXER:
        return 'Specializes in corrupted modern neon fonts, bribery, and deciphering underworld LINE messages.';
      case SpecialistType.PHONETIC_ANALYST:
        return 'Decodes rhyming slang, spoonerisms (Kham Phuan), and vocal stress via acoustic waveforms.';
      case SpecialistType.CRYPTOGRAPHER:
        return 'Slices continuous spaceless Thai sentences and reveals underlying vowel-consonant matrices.';
    }
  }

  static SpecialistType fromString(String val) {
    switch (val.toUpperCase().trim()) {
      case 'STREET_FIXER':
        return SpecialistType.STREET_FIXER;
      case 'PHONETIC_ANALYST':
        return SpecialistType.PHONETIC_ANALYST;
      case 'CRYPTOGRAPHER':
      default:
        return SpecialistType.CRYPTOGRAPHER;
    }
  }
}

class SpecialistProfile {
  final SpecialistType type;
  final String name;
  final String role;
  final String avatarAsset;
  final int level;

  const SpecialistProfile({
    required this.type,
    required this.name,
    required this.role,
    this.avatarAsset = '',
    this.level = 1,
  });

  factory SpecialistProfile.fromType(SpecialistType type) {
    return SpecialistProfile(
      type: type,
      name: type.codename,
      role: type.displayName,
      avatarAsset: 'assets/portraits/${type.name.toLowerCase()}.webp',
    );
  }
}
