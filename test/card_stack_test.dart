import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/card_stack/card_stack.dart';
import 'package:uilibrary/theme/app_theme.dart';
import 'package:uilibrary/theme/tokens.dart';

Future<void> _pumpStack(
  WidgetTester tester, {
  List<StackCardData>? cards,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: CardStack(cards: cards ?? StackCardData.placeholders),
        ),
      ),
    ),
  );
}

Finder _card(int depth) => find.byKey(ValueKey<int>(depth));

double _width(WidgetTester tester, Finder finder) =>
    tester.getBottomRight(finder).dx - tester.getTopLeft(finder).dx;

void main() {
  test('placeholder data has five cards in the design-system colors', () {
    final List<StackCardData> cards = StackCardData.placeholders;

    expect(cards.length, 5);
    expect(
      cards.map((StackCardData card) => card.color).toList(),
      AppColors.cards,
    );
    expect(
      cards.map((StackCardData card) => card.headline).toSet().length,
      5,
      reason: 'each placeholder headline is different',
    );
  });

  test('headline text has enough contrast on every card color', () {
    for (final StackCardData card in StackCardData.placeholders) {
      expect(
        contrastRatio(card.color, card.onColor),
        greaterThanOrEqualTo(4.5),
        reason: 'text on ${card.color} must be readable',
      );
    }
  });

  testWidgets('draws the top card and three cards behind it', (
    WidgetTester tester,
  ) async {
    await _pumpStack(tester);

    expect(find.byType(StackCardFace), findsNWidgets(4));
    for (int depth = 0; depth < 4; depth++) {
      expect(_card(depth), findsOneWidget);
    }
  });

  testWidgets('the first card is on top', (WidgetTester tester) async {
    await _pumpStack(tester);

    // Widgets are listed in paint order, back to front.
    final List<StackCardFace> faces = tester
        .widgetList<StackCardFace>(find.byType(StackCardFace))
        .toList();

    expect(
      faces.map((StackCardFace face) => face.data.color).toList(),
      <Color>[
        AppColors.cards[3],
        AppColors.cards[2],
        AppColors.cards[1],
        AppColors.cards[0],
      ],
    );
    expect(faces.last.data, same(StackCardData.placeholders.first));
  });

  testWidgets('each card uses its design-system color and the card radius', (
    WidgetTester tester,
  ) async {
    await _pumpStack(tester);

    for (int depth = 0; depth < 4; depth++) {
      final DecoratedBox box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: _card(depth),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final BoxDecoration decoration = box.decoration as BoxDecoration;

      expect(decoration.color, AppColors.cards[depth]);
      expect(
        decoration.borderRadius,
        BorderRadius.circular(AppRadius.card),
      );
    }
  });

  testWidgets('cards further back are smaller and sit lower', (
    WidgetTester tester,
  ) async {
    await _pumpStack(tester);

    for (int depth = 0; depth < 3; depth++) {
      final Finder front = _card(depth);
      final Finder back = _card(depth + 1);

      expect(_width(tester, back), lessThan(_width(tester, front)));
      expect(
        tester.getBottomRight(back).dy - tester.getBottomRight(front).dy,
        closeTo(CardStack.depthOffset, 0.01),
      );
    }
  });

  testWidgets('only the top card shows a headline', (
    WidgetTester tester,
  ) async {
    await _pumpStack(tester);

    expect(find.text('Placeholder headline 1'), findsOneWidget);
    expect(find.text('Placeholder headline 2'), findsNothing);
  });

  testWidgets('a single card draws without any cards behind it', (
    WidgetTester tester,
  ) async {
    await _pumpStack(
      tester,
      cards: <StackCardData>[StackCardData.placeholders.first],
    );

    expect(find.byType(StackCardFace), findsOneWidget);
  });
}
