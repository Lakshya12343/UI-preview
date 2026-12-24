import 'package:material_ui/material_ui.dart';

/// Colors from the approved design system proposal.
abstract final class AppColors {
  static const Color surface = Color(0xFFFAFAF7);
  static const Color ink = Color(0xFF14141A);
  static const Color muted = Color(0xFF6B6B76);
  static const Color accent = Color(0xFF3D5AFE);
  static const Color onAccent = Color(0xFFFFFFFF);

  /// Card palette for the card stack demo.
  static const List<Color> cards = <Color>[
    Color(0xFF3D5AFE),
    Color(0xFF14141A),
    Color(0xFFFF6B35),
    Color(0xFF12B886),
    Color(0xFFF5C518),
  ];
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double card = 24;
}

/// Motion values chosen by the implementer, not measured from the reference.
abstract final class AppMotion {
  static const Duration release = Duration(milliseconds: 280);
  static const Duration crossfade = Duration(milliseconds: 420);
  static const Curve curve = Curves.easeOutCubic;
}
