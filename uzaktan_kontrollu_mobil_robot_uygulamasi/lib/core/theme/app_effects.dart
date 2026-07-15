import 'package:flutter/material.dart';

/// Uygulamada tekrar eden shadow ve glow efektlerini tek yerde toplar.
class AppEffects {
  AppEffects._();

  static List<BoxShadow> cardShadow(Color color) => [
    BoxShadow(
      color: color,
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> elevatedShadow(Color color) => [
    BoxShadow(
      color: color,
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> stageShadow(Color color) => [
    BoxShadow(
      color: color,
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> heroGlow(Color color) => [
    BoxShadow(
      color: color,
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> selectedGlow(Color color) => [
    BoxShadow(
      color: color,
      blurRadius: 14,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> loginCardShadow(Color color) => [
    BoxShadow(
      color: color,
      blurRadius: 30,
      offset: const Offset(0, 16),
    ),
  ];
}
