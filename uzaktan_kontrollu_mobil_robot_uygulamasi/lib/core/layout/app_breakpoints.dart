import 'package:flutter/material.dart';

/// Ekran genisligine gore responsive kirilimlari ve sayfa bosluklarini yonetir.
class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 768;
  static const double desktop = 1200;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tablet;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static EdgeInsets pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktop) {
      return const EdgeInsets.symmetric(horizontal: 64, vertical: 32);
    }
    if (width >= tablet) {
      return const EdgeInsets.symmetric(horizontal: 40, vertical: 24);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  }
}
