import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Comic-book typography system for StoryLua.
///
/// Pairs `Bangers` for punchy comic-cover titles and sound effects with
/// `Comic Neue` for legible story narration, speech bubbles, and UI controls.
abstract final class AppTypography {
  /// Builds the Material [TextTheme] for the given [brightness].
  static TextTheme textTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color primaryColor = isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color mutedColor = isDark ? AppColors.chalkMuted : AppColors.inkMuted;

    return TextTheme(
      displayLarge: GoogleFonts.bangers(
        fontSize: 52,
        height: 1.05,
        letterSpacing: 1.5,
        color: primaryColor,
      ),
      displayMedium: GoogleFonts.bangers(
        fontSize: 40,
        height: 1.08,
        letterSpacing: 1.2,
        color: primaryColor,
      ),
      displaySmall: GoogleFonts.bangers(
        fontSize: 32,
        height: 1.1,
        letterSpacing: 1.0,
        color: primaryColor,
      ),
      headlineLarge: GoogleFonts.bangers(
        fontSize: 28,
        height: 1.15,
        letterSpacing: 0.9,
        color: primaryColor,
      ),
      headlineMedium: GoogleFonts.comicNeue(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: primaryColor,
      ),
      headlineSmall: GoogleFonts.comicNeue(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: primaryColor,
      ),
      titleLarge: GoogleFonts.comicNeue(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: primaryColor,
      ),
      titleMedium: GoogleFonts.comicNeue(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: primaryColor,
      ),
      titleSmall: GoogleFonts.comicNeue(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: primaryColor,
      ),
      bodyLarge: GoogleFonts.comicNeue(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.5,
        color: primaryColor,
      ),
      bodyMedium: GoogleFonts.comicNeue(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primaryColor,
      ),
      bodySmall: GoogleFonts.comicNeue(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: mutedColor,
      ),
      labelLarge: GoogleFonts.comicNeue(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: primaryColor,
      ),
      labelMedium: GoogleFonts.comicNeue(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: primaryColor,
      ),
      labelSmall: GoogleFonts.comicNeue(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: mutedColor,
      ),
    );
  }

  /// Bold comic sound-effect / starburst callout style.
  static TextStyle sfxStyle({
    Color color = AppColors.comicYellow,
    double fontSize = 24,
  }) {
    return GoogleFonts.bangers(
      fontSize: fontSize,
      letterSpacing: 1.6,
      color: color,
      shadows: const <Shadow>[
        Shadow(
          color: AppColors.inkBlack,
          offset: Offset(2, 2),
        ),
      ],
    );
  }

  /// Speech-bubble dialogue style.
  static TextStyle speechBubbleStyle({
    Color color = AppColors.inkBlack,
    double fontSize = 15,
  }) {
    return GoogleFonts.comicNeue(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: 1.35,
      color: color,
    );
  }

  /// Narration-box caption style.
  static TextStyle captionStyle({
    Color color = AppColors.inkBlack,
    double fontSize = 13,
  }) {
    return GoogleFonts.comicNeue(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      height: 1.35,
      color: color,
    );
  }
}

