import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/theme/tokens.dart';

/// Builds the app theme. Dark is the primary design; pass [Brightness.light]
/// for the cream light mode.
ThemeData buildAppTheme([Brightness brightness = Brightness.dark]) {
  final bool dark = brightness == Brightness.dark;
  final Color canvas = dark ? AppColors.darkCanvas : AppColors.lightCanvas;
  final Color surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
  final Color ink = dark ? AppColors.darkInk : AppColors.lightInk;
  final Color onInk = dark ? AppColors.lightInk : AppColors.darkInk;
  final Color muted = dark ? AppColors.darkMuted : AppColors.lightMuted;
  final Color hairline = dark
      ? AppColors.darkHairline
      : AppColors.lightHairline;

  final ColorScheme scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.clay,
        brightness: brightness,
      ).copyWith(
        // The primary action is a solid white (dark) or black (light) pill.
        primary: ink,
        onPrimary: onInk,
        // Clay is the only accent.
        secondary: AppColors.clay,
        onSecondary: AppColors.ink,
        surface: canvas,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerLow: surface,
        outlineVariant: hairline,
      );

  final ThemeData base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: canvas,
  );
  final TextTheme text = base.textTheme;

  TextStyle? serif(TextStyle? style) => style?.copyWith(
    fontFamily: AppType.serif,
    fontFamilyFallback: AppType.serifFallback,
    fontWeight: FontWeight.w600,
  );

  return base.copyWith(
    textTheme: text.copyWith(
      displaySmall: serif(text.displaySmall),
      headlineMedium: serif(text.headlineMedium),
      headlineSmall: serif(text.headlineSmall),
      titleLarge: serif(text.titleLarge),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
  );
}
