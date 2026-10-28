import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SyndicateColors {
  SyndicateColors._();

  // Cyber-Noir Backgrounds & Surfaces
  static const Color background = Color(0xFF0A0E17);
  static const Color surface = Color(0xFF121A29);
  static const Color surfaceVariant = Color(0xFF1E293B);
  static const Color surfaceBorder = Color(0xFF334155);

  // Neon & Terminal Accents
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonAmber = Color(0xFFFFB300);
  static const Color alertCrimson = Color(0xFFEF4444);
  static const Color successEmerald = Color(0xFF10B981);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Traiyang Class Consonant Colors (Mandatory Rule)
  static const Color aksonKlaang = Color(0xFF2E8B57); // Mid Class (Emerald Green)
  static const Color aksonSuung = Color(0xFF0288D1);  // High Class (Cerulean Blue)
  static const Color aksonTam = Color(0xFFF57C00);    // Low Class (Warm Amber)

  // Forensic Syllable Component Colors
  static const Color syllableInitial = Color(0xFF0288D1); // Blue
  static const Color syllableVowel = Color(0xFFF57C00);   // Orange
  static const Color syllableFinal = Color(0xFF2E8B57);   // Green
  static const Color syllableTone = Color(0xFF9333EA);    // Purple

  // Syntactic Laser Roles
  static const Color roleSubject = Color(0xFF38BDF8);       // Sky Blue
  static const Color roleVerb = Color(0xFFEC4899);          // Neon Pink
  static const Color roleObject = Color(0xFF34D399);        // Mint Green
  static const Color roleTimeParticle = Color(0xFFA78BFA);  // Purple
}

class SyndicateTheme {
  SyndicateTheme._();

  /// Standard Sarabun TextStyle with height 1.8 to prevent upper vowels/tone marks from clipping.
  static TextStyle thaiStyle({
    double fontSize = 18.0,
    FontWeight fontWeight = FontWeight.normal,
    Color color = SyndicateColors.textPrimary,
    double letterSpacing = 0.5,
  }) {
    return GoogleFonts.sarabun(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.8,
      letterSpacing: letterSpacing,
    );
  }

  /// Dark cyber-noir detective ThemeData.
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: SyndicateColors.background,
      colorScheme: const ColorScheme.dark(
        primary: SyndicateColors.neonCyan,
        secondary: SyndicateColors.neonAmber,
        surface: SyndicateColors.surface,
        error: SyndicateColors.alertCrimson,
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: SyndicateColors.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: SyndicateColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: SyndicateColors.surfaceBorder, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: SyndicateColors.surface,
        foregroundColor: SyndicateColors.neonCyan,
        elevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SyndicateColors.surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: SyndicateColors.neonCyan, width: 1.2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: GoogleFonts.sarabun(color: SyndicateColors.textPrimary, height: 1.8),
        bodyMedium: GoogleFonts.sarabun(color: SyndicateColors.textSecondary, height: 1.8),
        titleLarge: GoogleFonts.orbitron(
          color: SyndicateColors.neonCyan,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        titleMedium: GoogleFonts.orbitron(
          color: SyndicateColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
