import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/card_stack/card_stack.dart';
import 'package:uilibrary/theme/app_theme.dart';
import 'package:uilibrary/theme/tokens.dart';

void main() {
  test('dark theme uses the near-black canvas and lighter surface', () {
    final ThemeData theme = buildAppTheme(Brightness.dark);

    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.darkCanvas);
    expect(theme.colorScheme.surfaceContainerLow, AppColors.darkSurface);
    expect(theme.colorScheme.outlineVariant, AppColors.darkHairline);
  });

  test('light theme uses a cream canvas, never pure white', () {
    final ThemeData theme = buildAppTheme(Brightness.light);

    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.lightCanvas);
    expect(theme.scaffoldBackgroundColor, isNot(const Color(0xFFFFFFFF)));
    expect(theme.colorScheme.onSurface, AppColors.lightInk);
  });

  test('clay is the only accent in both themes', () {
    for (final Brightness brightness in Brightness.values) {
      final ColorScheme scheme = buildAppTheme(brightness).colorScheme;
      expect(scheme.secondary, AppColors.clay);
    }
  });

  test('the primary action is solid ink with a contrasting icon', () {
    final ColorScheme dark = buildAppTheme(Brightness.dark).colorScheme;
    final ColorScheme light = buildAppTheme(Brightness.light).colorScheme;

    expect(dark.primary, AppColors.darkInk);
    expect(light.primary, AppColors.lightInk);
    expect(
      contrastRatio(dark.primary, dark.onPrimary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(light.primary, light.onPrimary),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('ink and muted text are readable on the canvas in both modes', () {
    expect(
      contrastRatio(AppColors.darkCanvas, AppColors.darkInk),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(AppColors.darkCanvas, AppColors.darkMuted),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(AppColors.lightCanvas, AppColors.lightInk),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrastRatio(AppColors.lightCanvas, AppColors.lightMuted),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('display text is serif and UI text is not', () {
    final TextTheme text = buildAppTheme().textTheme;

    expect(text.headlineMedium?.fontFamily, AppType.serif);
    expect(text.titleLarge?.fontFamily, AppType.serif);
    expect(text.bodyMedium?.fontFamily, isNot(AppType.serif));
  });

  test('card radius is within the 12-16px range from the doc', () {
    expect(AppRadius.card, inInclusiveRange(12, 16));
  });

  test('card palette is a clay top card over tonal grays', () {
    expect(AppColors.cards.first, AppColors.clay);
    expect(AppColors.cards.skip(1), isNot(contains(AppColors.clay)));
  });
}
