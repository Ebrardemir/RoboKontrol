import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Uygulamanin tipografi stil kisayollarini ve Material text theme yapisini uretir.
class AppTextStyles {
  AppTextStyles._();

  /// Tema scheme bilgisi burada tutulacak
  static late ColorScheme _scheme;

  /// Uygulama açıldığında ThemeData oluşturulurken çağrılacak
  static void init(ColorScheme scheme) {
    _scheme = scheme;
  }

  // ---- CUSTOM SHORTCUT STYLES ----

  static TextStyle get headline => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: _scheme.onSurface,
  );

  static TextStyle get cardTitle => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: _scheme.onSurface,
  );

  static TextStyle get meta => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: _scheme.onSurface.withValues(alpha: 0.7),
  );

  static TextStyle get body => TextStyle(
    fontSize: 14,
    height: 1.45,
    color: _scheme.onSurface.withValues(alpha: 0.9),
  );

  // ---- MATERIAL3 TEXT THEME ----
  static TextTheme buildTextTheme(ColorScheme scheme) {
    return TextTheme(
      displayLarge: GoogleFonts.inter(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        height: 1.08,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface.withValues(alpha: 0.9),
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface.withValues(alpha: 0.9),
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface.withValues(alpha: 0.9),
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface.withValues(alpha: 0.95),
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface.withValues(alpha: 0.9),
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: scheme.onSurface.withValues(alpha: 0.8),
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
