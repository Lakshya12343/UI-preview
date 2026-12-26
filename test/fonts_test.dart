import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/theme/app_theme.dart';
import 'package:uilibrary/theme/tokens.dart';

List<TextStyle?> _allStyles(TextTheme t) => <TextStyle?>[
  t.displayLarge,
  t.displayMedium,
  t.displaySmall,
  t.headlineLarge,
  t.headlineMedium,
  t.headlineSmall,
  t.titleLarge,
  t.titleMedium,
  t.titleSmall,
  t.bodyLarge,
  t.bodyMedium,
  t.bodySmall,
  t.labelLarge,
  t.labelMedium,
  t.labelSmall,
];

double _lineHeight(TextStyle style) => style.height! * style.fontSize!;

void main() {
  test('pubspec declares the four font families', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, contains('family: ${AppType.workSans}'));
    expect(pubspec, contains('family: ${AppType.comfortaa}'));
    expect(pubspec, contains('family: ${AppType.iceland}'));
    expect(pubspec, contains('family: ${AppType.mono}'));
  });

  test('the font files and their licenses are bundled', () {
    const List<String> files = <String>[
      'assets/fonts/WorkSans-Variable.ttf',
      'assets/fonts/Comfortaa-Variable.ttf',
      'assets/fonts/Iceland-Regular.ttf',
      'assets/fonts/JetBrainsMono-Variable.ttf',
      'assets/fonts/licenses/OFL-WorkSans.txt',
      'assets/fonts/licenses/OFL-Comfortaa.txt',
      'assets/fonts/licenses/OFL-Iceland.txt',
      'assets/fonts/licenses/OFL-JetBrainsMono.txt',
    ];
    for (final String path in files) {
      expect(File(path).existsSync(), isTrue, reason: '$path must exist');
    }
  });

  test('the code has no serif font left in it', () {
    final Iterable<File> sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File file) => file.path.endsWith('.dart'));

    expect(sources, isNotEmpty);
    for (final File file in sources) {
      final String text = file.readAsStringSync();
      expect(text, isNot(contains('Georgia')), reason: file.path);
      expect(text, isNot(contains("'serif'")), reason: file.path);
    }
  });

  test('no serif anywhere: every text style is Work Sans or Comfortaa', () {
    for (final Brightness brightness in Brightness.values) {
      final TextTheme text = buildAppTheme(brightness).textTheme;
      for (final TextStyle? style in _allStyles(text)) {
        expect(<String>[
          AppType.workSans,
          AppType.comfortaa,
        ], contains(style?.fontFamily));
        expect(style?.fontFamilyFallback ?? <String>[], isNot(contains('serif')));
      }
    }
  });

  test('Comfortaa is only used for the hero (display) styles', () {
    final TextTheme text = buildAppTheme().textTheme;

    for (final TextStyle? style in <TextStyle?>[
      text.displayLarge,
      text.displayMedium,
      text.displaySmall,
    ]) {
      expect(style?.fontFamily, AppType.comfortaa);
    }
    for (final TextStyle? style in <TextStyle?>[
      text.headlineLarge,
      text.headlineMedium,
      text.headlineSmall,
      text.titleLarge,
      text.titleMedium,
      text.titleSmall,
      text.bodyLarge,
      text.bodyMedium,
      text.bodySmall,
      text.labelLarge,
      text.labelMedium,
      text.labelSmall,
    ]) {
      expect(style?.fontFamily, AppType.workSans);
    }
  });

  test('nothing is heavier than weight 600', () {
    final List<TextStyle> styles = <TextStyle>[
      AppType.hero,
      AppType.wordmark,
      AppType.screenTitle,
      AppType.sectionTitle,
      AppType.body,
      AppType.label,
      AppType.caption,
      AppType.code,
    ];
    for (final TextStyle style in styles) {
      expect(style.fontWeight!.value, lessThanOrEqualTo(600));
    }
    for (final TextStyle? style in _allStyles(buildAppTheme().textTheme)) {
      expect(style!.fontWeight!.value, lessThanOrEqualTo(600));
    }
  });

  test('variable fonts set the wght axis to match the font weight', () {
    final List<TextStyle> variable = <TextStyle>[
      AppType.hero,
      AppType.screenTitle,
      AppType.sectionTitle,
      AppType.body,
      AppType.label,
      AppType.caption,
      AppType.code,
    ];
    for (final TextStyle style in variable) {
      expect(style.fontVariations, hasLength(1));
      expect(style.fontVariations!.single.axis, 'wght');
      expect(style.fontVariations!.single.value, style.fontWeight!.value);
    }
    // Iceland is a static font, so it has no variation axis.
    expect(AppType.wordmark.fontVariations, isNull);
  });

  test('the hero greeting is Comfortaa, large and medium weight', () {
    expect(AppType.hero.fontFamily, AppType.comfortaa);
    expect(AppType.hero.fontWeight, FontWeight.w500);
    expect(AppType.hero.fontSize, inInclusiveRange(28, 40));
  });

  test('the wordmark is Iceland, uppercase, with letter spacing', () {
    expect(AppType.wordmark.fontFamily, AppType.iceland);
    expect(AppType.wordmark.fontWeight, FontWeight.w400);
    expect(AppType.wordmark.letterSpacing, greaterThan(0));
    expect(AppType.wordmarkText, AppType.wordmarkText.toUpperCase());
    expect(AppType.wordmarkText, 'UI LIBRARY');
  });

  test('code uses JetBrains Mono and nothing else does', () {
    expect(AppType.code.fontFamily, AppType.mono);
    for (final TextStyle? style in _allStyles(buildAppTheme().textTheme)) {
      expect(style?.fontFamily, isNot(AppType.mono));
      expect(style?.fontFamily, isNot(AppType.iceland));
    }
  });

  test('the type scale matches the spec', () {
    // role, style, size, line height
    final List<(String, TextStyle, double, double)> scale =
        <(String, TextStyle, double, double)>[
          ('hero', AppType.hero, 36, 44),
          ('wordmark', AppType.wordmark, 22, 28),
          ('screen title', AppType.screenTitle, 22, 28),
          ('section title', AppType.sectionTitle, 18, 24),
          ('body', AppType.body, 15, 22),
          ('label', AppType.label, 14, 20),
          ('caption', AppType.caption, 12, 16),
          ('code', AppType.code, 13, 20),
        ];
    for (final (String role, TextStyle style, double size, double line)
        in scale) {
      expect(style.fontSize, size, reason: '$role size');
      expect(_lineHeight(style), closeTo(line, 1e-9), reason: '$role line');
    }
  });

  test('the type scale is the same in dark and light', () {
    final TextTheme dark = buildAppTheme(Brightness.dark).textTheme;
    final TextTheme light = buildAppTheme(Brightness.light).textTheme;

    final List<TextStyle?> a = _allStyles(dark);
    final List<TextStyle?> b = _allStyles(light);
    for (int i = 0; i < a.length; i++) {
      expect(a[i]?.fontFamily, b[i]?.fontFamily);
      expect(a[i]?.fontSize, b[i]?.fontSize);
      expect(a[i]?.fontWeight, b[i]?.fontWeight);
      expect(a[i]?.height, b[i]?.height);
    }
  });
}
