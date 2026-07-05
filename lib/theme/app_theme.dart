import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens for the "Midnight Archive" visual identity.
///
/// Same card-catalog concept as before — index cards, alphabet tabs, a
/// typewriter mono face for factual data — but set at night: a deep
/// charcoal-navy backdrop with warm gold/brass accents, like a library
/// reading room after hours, lit by a single lamp.
class AppColors {
  AppColors._();

  // The scaffold background — deep charcoal-navy instead of cream paper.
  static const paper = Color(0xFF12141C);

  // The index card itself, a shade lighter than the backdrop so it still
  // reads as a distinct surface floating above the background.
  static const card = Color(0xFF1B1F2B);

  // Warm parchment white — primary text and structural lines. Kept warm
  // (not pure white) so it still feels like aged paper, just lit at night.
  static const ink = Color(0xFFF1EAD9);

  // Muted warm gray for secondary text.
  static const inkMuted = Color(0xFFA9A497);

  // Warm gold/brass — the alphabet tab / accent color, now the main pop
  // of color against the dark backdrop.
  static const brass = Color(0xFFD4AF37);
  static const brassDark = Color(0xFFB08D2B);

  // Warm red — used sparingly for errors, like a due-date stamp under lamplight.
  static const stamp = Color(0xFFE0555A);

  static const divider = Color(0xFF2A2F3D);
}

class AppTypography {
  AppTypography._();

  static TextTheme textTheme(TextTheme base) {
    return base
        .copyWith(
          titleLarge: GoogleFonts.fraunces(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
            letterSpacing: 0.1,
          ),
          titleMedium: GoogleFonts.fraunces(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
          labelLarge: GoogleFonts.ibmPlexMono(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.brass,
            letterSpacing: 1.4,
          ),
          bodyLarge: GoogleFonts.ibmPlexSans(
            fontSize: 15,
            color: AppColors.ink,
          ),
          bodyMedium: GoogleFonts.ibmPlexSans(
            fontSize: 14,
            color: AppColors.inkMuted,
          ),
          bodySmall: GoogleFonts.ibmPlexMono(
            fontSize: 13,
            color: AppColors.inkMuted,
            height: 1.5,
          ),
        )
        .apply(displayColor: AppColors.ink, bodyColor: AppColors.ink);
  }

  static TextStyle get mono => GoogleFonts.ibmPlexMono(
        fontSize: 13.5,
        color: AppColors.ink,
        height: 1.5,
      );

  static TextStyle get monoMuted => GoogleFonts.ibmPlexMono(
        fontSize: 12.5,
        color: AppColors.inkMuted,
      );
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark();

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.paper,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.brass,
      secondary: AppColors.brassDark,
      surface: AppColors.card,
      error: AppColors.stamp,
    ),
    textTheme: AppTypography.textTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.fraunces(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brass,
        foregroundColor: AppColors.paper,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        textStyle: GoogleFonts.ibmPlexMono(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    ),
    useMaterial3: true,
  );
}

/// Assigns a stable color per letter for the alphabet tabs — warmer,
/// muted jewel tones against the dark backdrop instead of olive/forest
/// greens meant for a light background.
Color tabColorForLetter(String letter) {
  const palette = [
    AppColors.brass,
    Color(0xFF7FA6A0), // muted teal
    Color(0xFF9B7EDE), // muted violet
    Color(0xFFDE8F6E), // muted terracotta
    AppColors.stamp,
    AppColors.brassDark,
  ];
  if (letter.isEmpty) return AppColors.brass;
  final index = letter.toUpperCase().codeUnitAt(0) % palette.length;
  return palette[index];
}