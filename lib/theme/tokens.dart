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

/// Typography from the Fonts guide. No serif anywhere.
///
/// - Work Sans: all normal app text, weights 400, 500 and 600 only.
/// - Comfortaa: greeting and hero text only, large (28-40px).
/// - Iceland: the "UI Library" wordmark only, uppercase with letter spacing.
/// - JetBrains Mono: code blocks.
///
/// Work Sans, Comfortaa and JetBrains Mono are variable fonts, so each style
/// sets the `wght` axis as well as the font weight.
abstract final class AppType {
  /// Family names exactly as declared in pubspec.yaml.
  static const String workSans = 'WorkSans';
  static const String comfortaa = 'Comfortaa';
  static const String iceland = 'Iceland';
  static const String mono = 'JetBrainsMono';

  /// The wordmark text. Always uppercase.
  static const String wordmarkText = 'UI LIBRARY';

  static TextStyle _style({
    required String family,
    required FontWeight weight,
    required double size,
    required double lineHeight,
    double letterSpacing = 0,
    bool variable = true,
  }) {
    return TextStyle(
      fontFamily: family,
      fontWeight: weight,
      fontVariations: variable
          ? <FontVariation>[FontVariation.weight(weight.value.toDouble())]
          : null,
      fontSize: size,
      height: lineHeight / size,
      letterSpacing: letterSpacing,
    );
  }

  /// Hero greeting, e.g. "What do you want to build?". Comfortaa 500, 36/44.
  static final TextStyle hero = _style(
    family: comfortaa,
    weight: FontWeight.w500,
    size: 36,
    lineHeight: 44,
  );

  /// The "UI LIBRARY" wordmark. Iceland 400, 22/28, +1.5 letter spacing.
  static final TextStyle wordmark = _style(
    family: iceland,
    weight: FontWeight.w400,
    size: 22,
    lineHeight: 28,
    letterSpacing: 1.5,
    variable: false,
  );

  /// Screen title. Work Sans 600, 22/28.
  static final TextStyle screenTitle = _style(
    family: workSans,
    weight: FontWeight.w600,
    size: 22,
    lineHeight: 28,
  );

  /// Card or section title. Work Sans 600, 18/24.
  static final TextStyle sectionTitle = _style(
    family: workSans,
    weight: FontWeight.w600,
    size: 18,
    lineHeight: 24,
  );

  /// Body text and list rows. Work Sans 400, 15/22.
  static final TextStyle body = _style(
    family: workSans,
    weight: FontWeight.w400,
    size: 15,
    lineHeight: 22,
  );

  /// Labels, chips, buttons and tabs. Work Sans 500, 14/20.
  static final TextStyle label = _style(
    family: workSans,
    weight: FontWeight.w500,
    size: 14,
    lineHeight: 20,
  );

  /// Captions and tips. Work Sans 400, 12/16.
  static final TextStyle caption = _style(
    family: workSans,
    weight: FontWeight.w400,
    size: 12,
    lineHeight: 16,
  );

  /// Code blocks. JetBrains Mono 400, 13/20.
  static final TextStyle code = _style(
    family: mono,
    weight: FontWeight.w400,
    size: 13,
    lineHeight: 20,
  );

  /// Every Material text slot mapped to the nearest role, so no text falls
  /// back to a platform font.
  static final TextTheme textTheme = TextTheme(
    displayLarge: hero,
    displayMedium: hero,
    displaySmall: hero,
    headlineLarge: screenTitle,
    headlineMedium: screenTitle,
    headlineSmall: screenTitle,
    titleLarge: screenTitle,
    titleMedium: sectionTitle,
    titleSmall: label,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: label,
    labelSmall: caption,
  );
}

/// Motion values chosen by the implementer, not measured from the reference.
/// The doc asks for calm motion with no bounce or overshoot.
abstract final class AppMotion {
  static const Duration release = Duration(milliseconds: 280);
  static const Duration crossfade = Duration(milliseconds: 420);
  static const Curve curve = Curves.easeOutCubic;
}
