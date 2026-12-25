import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/app.dart';
import 'package:uilibrary/card_stack/card_stack.dart';
import 'package:uilibrary/theme/tokens.dart';

void main() {
  testWidgets('gallery lists the card stack demo and opens it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UiLibraryApp());

    expect(find.text('UI Library'), findsOneWidget);
    expect(find.text('3D card stack swipe'), findsOneWidget);

    await tester.tap(find.text('3D card stack swipe'));
    await tester.pumpAndSettle();

    expect(find.byType(CardStack), findsOneWidget);
  });

  testWidgets('theme uses the design tokens', (WidgetTester tester) async {
    await tester.pumpWidget(const UiLibraryApp());

    final ThemeData theme = Theme.of(tester.element(find.text('UI Library')));
    // Dark is the primary design.
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.surface, AppColors.darkCanvas);
    expect(theme.colorScheme.onSurface, AppColors.darkInk);
    expect(theme.colorScheme.secondary, AppColors.clay);
  });
}
