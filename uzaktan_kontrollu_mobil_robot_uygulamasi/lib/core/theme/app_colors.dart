import 'package:flutter/material.dart';

/// Uygulamanin ortak renk paletini, gradyanlarini ve color scheme yapisini tutar.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF0A84FF);
  static const Color secondary = Color(0xFF00A3A3);
  static const Color accent = Color(0xFF4F46E5);

  // Status
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0284C7);

  // Robot states
  static const Color robotOnline = Color(0xFF10B981);
  static const Color robotIdle = Color(0xFF38BDF8);
  static const Color robotOffline = Color(0xFF94A3B8);
  static const Color robotCritical = Color(0xFFEF4444);

  // Neutrals
  static const Color background = Color(0xFFF3F7FC);
  static const Color darkBackground = Color(0xFF060B14);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);

  static const Color gray50 = Color(0xFFF8FAFC);
  static const Color gray100 = Color(0xFFE2E8F0);
  static const Color gray300 = Color(0xFFCBD5E1);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray800 = Color(0xFF1E293B);
  static const Color gray900 = Color(0xFF0F172A);

  // UI surfaces
  static const Color panelDark = Color(0xFF0C2438);
  static const Color panelDarkSoft = Color(0xFF0E2A42);
  static const Color panelDarkBorder = Color(0xFF1D415F);
  static const Color panelDarkBorderStrong = Color(0xFF1A5A86);
  static const Color sidebarSurface = Color(0xFF0D2E48);
  static const Color sidebarBorder = Color(0xFF163954);
  static const Color sidebarOutline = Color(0xFF24557C);
  static const Color dashboardEditSurface = Color(0xFF0A2236);
  static const Color dashboardEditSurfaceSoft = Color(0xFF10314A);
  static const Color dashboardEditBorder = Color(0xFF1F6C9D);
  static const Color loginDarkCardBackground = Color(0xE1142233);
  static const Color loginDarkCardBorder = Color(0x66498AB6);
  static const Color liveIndicator = Color(0xFFEF4444);

  // Koyu "sahne" (kamera/lidar onizleme) uzerindeki metin/ikon renkleri.
  // Bu yuzeyler her iki temada da koyu kaldigi icin sabit acik tonlar kullanilir.
  static const Color onStage = Colors.white;
  static const Color onStageMuted = Color(0xB3FFFFFF); // ~%70
  static const Color onStageFaint = Color(0x8AFFFFFF); // ~%54
  static const Color onStageDim = Color(0x61FFFFFF); // ~%38

  // Telemetry
  static const Color telemetryRobot = Color(0xFF1E88E5);
  static const Color telemetryConnection = Color(0xFF0EA5A5);
  static const Color telemetryLatency = Color(0xFF06B6D4);
  static const Color telemetryBattery = Color(0xFFF59E0B);
  static const Color telemetrySpeed = Color(0xFF22C55E);
  static const Color telemetryAction = Color(0xFF2563EB);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A84FF), Color(0xFF00A3A3)],
  );

  static const LinearGradient darkHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E3A8A), Color(0xFF0F766E)],
  );

  static const LinearGradient stageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF061626), Color(0xFF0A2E47), Color(0xFF0A4C57)],
  );

  static const LinearGradient previewGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF071B2B), Color(0xFF0A314A)],
  );

  static const LinearGradient previewInnerGradient = LinearGradient(
    colors: [Color(0xFF0A253A), Color(0xFF104A67)],
  );

  static const LinearGradient profileHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A2B45), Color(0xFF114C66)],
  );

  static const LinearGradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF081B2C), Color(0xFF0B2439), Color(0xFF0A1E31)],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFF7F1D1D), Color(0xFFDC2626)],
  );

  static const LinearGradient routeGradient = LinearGradient(
    colors: [Color(0xFF22C55E), Color(0xFF06B6D4)],
  );

  // Auth / Login
  static const LinearGradient loginBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF071427), Color(0xFF0A2C46), Color(0xFF0F766E)],
  );
  static const LinearGradient loginLightBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEAF2FF), Color(0xFFE6F4F6), Color(0xFFDDF1ED)],
  );
  static const Color loginCardBackground = Color(0xEDFFFFFF);
  static const Color loginCardBorder = Color(0x66FFFFFF);
  static const Color loginCardShadow = Color(0x2E000000);
  static const Color loginOnDark = Colors.white;
  static const Color loginOnDarkMuted = Color(0xE0FFFFFF);

  static final ColorScheme lightScheme =
      ColorScheme.fromSeed(
        seedColor: primary,
        dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
        brightness: Brightness.light,
      ).copyWith(
        primary: primary,
        secondary: secondary,
        tertiary: accent,
        error: error,
        surface: surface,
        onSurface: textPrimary,
        onSurfaceVariant: textSecondary,
        primaryContainer: const Color(0xFFDCEAFF),
        secondaryContainer: const Color(0xFFCCF4F2),
        tertiaryContainer: const Color(0xFFE4E7FF),
        surfaceContainerHighest: gray100,
        outline: gray300,
        outlineVariant: const Color(0xFFD8E0EA),
      );

  static final ColorScheme darkScheme =
      ColorScheme.fromSeed(
        seedColor: primary,
        dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
        brightness: Brightness.dark,
        surface: darkBackground,
      ).copyWith(
        primary: const Color(0xFF7AB6FF),
        secondary: const Color(0xFF49D3CF),
        tertiary: const Color(0xFFA5A8FF),
        error: error,
        onSurface: const Color(0xFFE2E8F0),
        onSurfaceVariant: const Color(0xFF94A3B8),
        primaryContainer: const Color(0xFF133B72),
        secondaryContainer: const Color(0xFF0E4E4E),
        tertiaryContainer: const Color(0xFF373B86),
        surfaceContainerHighest: gray800,
        outline: gray700,
        outlineVariant: const Color(0xFF293548),
      );
}
