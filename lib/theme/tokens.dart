import 'package:material_ui/material_ui.dart';

/// Colors from the "Design and UI Prompt" doc: calm, warm, one clay accent.
///
/// Dark mode is the primary design. Light mode uses a cream canvas, never pure
/// white. Clay is the only accent and is meant for small highlights.
abstract final class AppColors {
  /// The single accent.
  static const Color clay = Color(0xFFD97757);
  static const Color clayPressed = Color(0xFFC6613F);

  // Dark mode.
  static const Color darkCanvas = Color(0xFF161615);
  static const Color darkSurface = Color(0xFF1E1E1D);
  static const Color darkSurfaceHigh = Color(0xFF242423);
  static const Color darkInk = Color(0xFFFAF9F5);
  static const Color darkMuted = Color(0xFFA6A49D);

  /// 1px hairline, about 8% opacity.
  static const Color darkHairline = Color(0x14FAF9F5);

  // Light mode.
  static const Color lightCanvas = Color(0xFFFAF9F5);
  static const Color lightSurface = Color(0xFFF1EFE8);
  static const Color lightInk = Color(0xFF1F1E1D);
  static const Color lightMuted = Color(0xFF6E6C66);

  /// 1px hairline, about 8% opacity.
  static const Color lightHairline = Color(0x141F1E1D);

  /// Warm light and dark text colors for use on top of cards.
  static const Color paper = Color(0xFFFAF9F5);
  static const Color ink = Color(0xFF1F1E1D);

  /// Card palette for the card stack demo, top card first: a clay top card
  /// and tonal dark grays that recede toward the back.
  static const List<Color> cards = <Color>[
    clay,
    Color(0xFF2E2E2C),
    Color(0xFF282826),
    Color(0xFF222221),
    Color(0xFF1E1E1D),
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
  /// The doc asks for 12-16px on cards.
  static const double card = 16;
}

/// Typography. The doc asks for a literary serif for display text. No font
/// files are bundled yet, so this uses the system serif.
abstract final class AppType {
  static const String serif = 'Georgia';
  static const List<String> serifFallback = <String>['serif'];
}

/// Motion values chosen by the implementer, not measured from the reference.
/// The doc asks for calm motion with no bounce or overshoot.
abstract final class AppMotion {
  static const Duration release = Duration(milliseconds: 280);
  static const Duration crossfade = Duration(milliseconds: 420);
  static const Curve curve = Curves.easeOutCubic;
}
