import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand accent — same orange used across the app.
const Color accentOrange = Color(0xFFD97736);
const Color errorRed = Color(0xFFC93B3B);

/// Dark surface palette
const Color darkBg = Color(0xFF050505);
const Color darkSurface = Color(0xFF1E1E1E);

/// Light surface palette
const Color lightBg = Color(0xFFFAFAFA);
const Color lightSurface = Color(0xFFFFFFFF);
const Color lightTextPrimary = Color(0xFF1C1C1E);
const Color lightTextSecondary = Color(0xFF7C7F87);

class AppThemes {
  AppThemes._();

  /// Resolve the font family. Empty string = system default. Otherwise pull
  /// from Google Fonts.
  static String? _resolveFont(String fontFamily) {
    if (fontFamily.isEmpty || fontFamily == 'System') return null;
    return GoogleFonts.getFont(fontFamily).fontFamily;
  }

  static ThemeData dark({required String fontFamily}) {
    final font = _resolveFont(fontFamily);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: font,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        surface: darkSurface,
        primary: accentOrange,
        secondary: accentOrange,
        error: errorRed,
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          fontFamily: font,
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkSurface.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentOrange,
        foregroundColor: Colors.white,
        shape: CircleBorder(),
      ),
      iconTheme: const IconThemeData(color: Color(0xFFA0A0A0)),
      dividerColor: Colors.white.withValues(alpha: 0.05),
    );
  }

  static ThemeData light({required String fontFamily}) {
    final font = _resolveFont(fontFamily);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: font,
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: const ColorScheme.light(
        surface: lightSurface,
        primary: accentOrange,
        secondary: accentOrange,
        error: errorRed,
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: lightTextPrimary),
        titleTextStyle: TextStyle(
          fontFamily: font,
          color: lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentOrange,
        foregroundColor: Colors.white,
        shape: CircleBorder(),
      ),
      iconTheme: const IconThemeData(color: lightTextSecondary),
      dividerColor: Colors.black.withValues(alpha: 0.05),
    );
  }

  /// Background gradient for the wrapping container in [main.dart].
  static LinearGradient backgroundGradient(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [darkSurface, darkBg],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF5F5F7), Color(0xFFE8E8EC)],
    );
  }
}
