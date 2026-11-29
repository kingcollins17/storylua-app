import 'package:flutter/material.dart';

/// Comic-book inspired color palette for StoryLua.
///
/// Built around high-contrast ink outlines, warm newsprint surfaces,
/// and vibrant pop-art accents suited for AI story and comic creation.
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Brand & Pop-Art Comic Accents
  // ---------------------------------------------------------------------------

  /// Primary hero action color (vibrant comic crimson).
  static const Color comicRed = Color(0xFFE63946);

  /// Classic comic caption-box & starburst yellow.
  static const Color comicYellow = Color(0xFFFFD60A);

  /// Secondary superhero cobalt blue.
  static const Color comicBlue = Color(0xFF1D63FF);

  /// AI-generation magic & energy highlight.
  static const Color comicPurple = Color(0xFF7B2CBF);

  /// Electric cyan accent for interactive highlights.
  static const Color comicCyan = Color(0xFF00B4D8);

  /// Signature comic-panel teal green.
  static const Color comicTeal = Color(0xFF4E9F8E);

  /// Warm comic pop coral.
  static const Color comicCoral = Color(0xFFEB7356);

  // ---------------------------------------------------------------------------
  // Light Mode (Newsprint & Ink)
  // ---------------------------------------------------------------------------

  /// Warm comic-book newsprint page background.
  static const Color paperBackground = Color(0xFFFFFBF0);

  /// Crisp white panel and speech-bubble surface.
  static const Color panelSurface = Color(0xFFFFFFFF);

  /// Warm narration-box / secondary surface tint.
  static const Color panelSurfaceAlt = Color(0xFFFFF2CC);

  /// Bold India-ink black for outlines, hard drop shadows, and primary text.
  static const Color inkBlack = Color(0xFF121216);

  /// Secondary charcoal ink for captions and metadata.
  static const Color inkMuted = Color(0xFF4E4E5A);

  /// Subtle halftone dot tint on newsprint.
  static const Color halftoneLight = Color(0xFFE9E0C9);

  // ---------------------------------------------------------------------------
  // Dark Mode (Midnight Noir Comic)
  // ---------------------------------------------------------------------------

  /// Deep inkwell background for dark mode.
  static const Color noirBackground = Color(0xFF12131A);

  /// Dark comic panel surface.
  static const Color noirSurface = Color(0xFF1C1E29);

  /// Elevated dark panel / speech bubble surface.
  static const Color noirSurfaceAlt = Color(0xFF262938);

  /// Warm chalk off-white for primary text in dark mode.
  static const Color chalkWhite = Color(0xFFFAF7EE);

  /// Muted chalk gray for secondary text in dark mode.
  static const Color chalkMuted = Color(0xFFA9AAB8);

  /// Subtle halftone dot tint on noir surfaces.
  static const Color halftoneDark = Color(0xFF2B2E3E);

  // ---------------------------------------------------------------------------
  // Semantic Status Colors
  // ---------------------------------------------------------------------------

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);
}

