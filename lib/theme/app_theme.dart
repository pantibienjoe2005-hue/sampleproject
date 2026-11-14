import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/diary_state.dart';
import '../models/theme_preset.dart';

class AppColors {
  // Default Tala Arawan Classic Tokens
  static const Color primary = Color(0xFF882908);
  static const Color primaryContainer = Color(0xFFA8401F);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFF8F6);
  static const Color surfaceContainerLow = Color(0xFFFFF1EC);
  static const Color surfaceContainer = Color(0xFFFFE9E2);
  static const Color surfaceContainerHigh = Color(0xFFFEE2D9);
  static const Color surfaceContainerHighest = Color(0xFFF8DDD3);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFEEDCD4);
  static const Color onSecondaryContainer = Color(0xFF6D605A);
  static const Color onSurface = Color(0xFF261813);
  static const Color onSurfaceVariant = Color(0xFF57423C);
  static const Color outline = Color(0xFF8B716A);
  static const Color outlineVariant = Color(0xFFDEC0B8);
  static const Color cardCream = Color(0xFFFBF6F1);
  static const Color tapeColor = Color(0x99F8DDD3);
  static const Color success = Color(0xFF4A7C59);
}

class AppTheme {
  static ThemeData get lightTheme => buildTheme(kThemePresets.first);

  static ThemeData buildTheme(ThemePreset preset) {
    final textTheme = TextTheme(
      headlineLarge: GoogleFonts.literata(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: preset.onSurface,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.literata(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: preset.onSurface,
      ),
      headlineSmall: GoogleFonts.literata(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: preset.onSurface,
      ),
      titleLarge: GoogleFonts.literata(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: preset.onSurface,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: preset.onSurface,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 16,
        color: preset.onSurface,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 14,
        color: preset.onSurfaceVariant,
        height: 1.4,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 12,
        color: preset.onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: preset.surface,
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: preset.primary,
        onPrimary: Colors.white,
        primaryContainer: preset.primaryContainer,
        onPrimaryContainer: Colors.white,
        secondary: preset.primaryContainer,
        onSecondary: Colors.white,
        secondaryContainer: preset.secondaryContainer,
        onSecondaryContainer: preset.onSecondaryContainer,
        surface: preset.surface,
        onSurface: preset.onSurface,
        onSurfaceVariant: preset.onSurfaceVariant,
        error: const Color(0xFFBA1A1A),
        onError: Colors.white,
        outline: preset.outline,
        outlineVariant: preset.outlineVariant,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: preset.surface.withValues(alpha: 0.95),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.literata(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: preset.onSurface,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: preset.onSurface),
      ),
      cardTheme: CardThemeData(
        color: preset.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: preset.outlineVariant, width: 0.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: preset.primaryContainer,
          foregroundColor: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.dmSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: preset.surfaceContainerLow,
        hintStyle: GoogleFonts.dmSans(
          color: preset.onSurfaceVariant.withValues(alpha: 0.6),
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: preset.outlineVariant, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: preset.outlineVariant, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: preset.primaryContainer, width: 1.5),
        ),
      ),
    );
  }
}

/// Decorative Scrapbook Washi-Tape Widget
class ScrapbookTape extends StatelessWidget {
  final double width;
  final double height;
  final double angle;
  final Color? color;

  const ScrapbookTape({
    super.key,
    this.width = 90,
    this.height = 22,
    this.angle = -0.03,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    Color tapeColor = color ?? AppColors.tapeColor;
    if (color == null) {
      try {
        final diary = DiaryProvider.of(context);
        tapeColor = diary.currentTheme.accentTape;
      } catch (_) {}
    }

    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: tapeColor,
          borderRadius: BorderRadius.circular(2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}
