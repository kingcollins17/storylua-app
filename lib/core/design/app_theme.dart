import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'typography.dart';

/// Comic-book [ThemeData] definitions for StoryLua (light & dark modes).
abstract final class AppTheme {
  static const double borderWidth = 2.0;
  static const double panelRadius = 12.0;

  /// Light theme: warm newsprint paper with bold India-ink outlines.
  static ThemeData get light => _buildTheme(Brightness.light);

  /// Dark theme: midnight noir comic panels with high-contrast chalk outlines.
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final TextTheme textTheme = AppTypography.textTheme(brightness);

    final Color background =
        isDark ? AppColors.noirBackground : AppColors.paperBackground;
    final Color surface =
        isDark ? AppColors.noirSurface : AppColors.panelSurface;
    final Color surfaceAlt =
        isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;
    final Color onSurface =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color mutedText =
        isDark ? AppColors.chalkMuted : AppColors.inkMuted;

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.comicRed,
      onPrimary: AppColors.panelSurface,
      primaryContainer: AppColors.comicYellow,
      onPrimaryContainer: AppColors.inkBlack,
      secondary: AppColors.comicBlue,
      onSecondary: AppColors.panelSurface,
      secondaryContainer: surfaceAlt,
      onSecondaryContainer: onSurface,
      tertiary: AppColors.comicPurple,
      onTertiary: AppColors.panelSurface,
      tertiaryContainer: AppColors.comicCyan,
      onTertiaryContainer: AppColors.inkBlack,
      error: AppColors.error,
      onError: AppColors.panelSurface,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceAlt,
      onSurfaceVariant: mutedText,
      outline: borderColor,
      outlineVariant: isDark ? AppColors.halftoneDark : AppColors.halftoneLight,
    );

    final RoundedRectangleBorder panelShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(panelRadius),
      side: BorderSide(color: borderColor, width: borderWidth),
    );

    final OutlineInputBorder baseInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(panelRadius),
      borderSide: BorderSide(color: borderColor, width: borderWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.noirSurface : AppColors.comicYellow,
        foregroundColor: onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineLarge,
        shape: Border(
          bottom: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: panelShape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.comicRed,
          foregroundColor: AppColors.panelSurface,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: panelShape,
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.comicYellow,
          foregroundColor: AppColors.inkBlack,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: panelShape,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: borderColor, width: borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(panelRadius),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.comicYellow,
        foregroundColor: AppColors.inkBlack,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: mutedText),
        labelStyle: textTheme.labelLarge,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: baseInputBorder,
        enabledBorder: baseInputBorder,
        focusedBorder: baseInputBorder.copyWith(
          borderSide: BorderSide(
            color: isDark ? AppColors.comicYellow : AppColors.comicBlue,
            width: borderWidth + 0.5,
          ),
        ),
        errorBorder: baseInputBorder.copyWith(
          borderSide: const BorderSide(
            color: AppColors.error,
            width: borderWidth,
          ),
        ),
        focusedErrorBorder: baseInputBorder.copyWith(
          borderSide: const BorderSide(
            color: AppColors.error,
            width: borderWidth + 0.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        selectedColor: AppColors.comicYellow,
        labelStyle: textTheme.labelMedium,
        side: BorderSide(color: borderColor, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1.5,
      ),
    );
  }
}

