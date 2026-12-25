import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/card_stack/card_stack.dart';
import 'package:uilibrary/theme/app_theme.dart';
import 'package:uilibrary/theme/tokens.dart';

Future<void> _pumpStack(
  WidgetTester tester, {
  ValueChanged<SwipeDirection>? onCommit,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: CardStack(
            cards: StackCardData.placeholders,
            onCommit: onCommit,
          ),
        ),
      ),
    ),
  );
}

final Finder _top = find.byKey(const ValueKey<int>(0));

/// Horizontal squash of the top card's 3D tilt: 1 when flat, less when
/// rotated around the vertical axis.
double _tiltAroundY(WidgetTester tester) {
  return tester
      .widget<Transform>(find.byKey(const ValueKey<String>('card-stack-tilt')))
      .transform
      .entry(0, 0);
}

/// Vertical squash of the top card's 3D tilt: 1 when flat, less when rotated
/// around the horizontal axis.
double _tiltAroundX(WidgetTester tester) {
  return tester
      .widget<Transform>(find.byKey(const ValueKey<String>('card-stack-tilt')))
      .transform
      .entry(1, 1);
}

/// Puts a finger down on the top card and drags it to exactly [target] away
/// from its resting place, then returns the gesture still held down.
///
/// The first moves get past the touch slop so the pan starts. The last move
/// corrects for however much of the slop the card picked up, so [target] is
/// exact. Moves are a second apart, so the release velocity is zero and only
/// the distance decides between commit and restore.
Future<TestGesture> _dragTopCard(WidgetTester tester, Offset target) async {
  final Offset start = tester.getCenter(_top);
  final TestGesture gesture = await tester.startGesture(start);
  await gesture.moveBy(
    const Offset(30, 0),
    timeStamp: const Duration(seconds: 1),
  );
  await gesture.moveBy(
    const Offset(30, 0),
    timeStamp: const Duration(seconds: 2),
  );
  await tester.pump();

  final Offset applied = tester.getCenter(_top) - start;
  await gesture.moveBy(target - applied, timeStamp: const Duration(seconds: 3));
  await tester.pump();
  return gesture;
}

void main() {
  testWidgets('at rest the top card is flat', (WidgetTester tester) async {
    await _pumpStack(tester);

    expect(_tiltAroundY(tester), closeTo(1.0, 1e-9));
    expect(_tiltAroundX(tester), closeTo(1.0, 1e-9));
  });

  testWidgets('dragging moves the top card with the finger and tilts it', (
    WidgetTester tester,
  ) async {
    await _pumpStack(tester);
    final Offset start = tester.getCenter(_top);

    final TestGesture gesture = await _dragTopCard(tester, const Offset(120, 0));

    expect(tester.getCenter(_top).dx, closeTo(start.dx + 120, 0.01));
    expect(_tiltAroundY(tester), lessThan(0.9999));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('dragging vertically tilts around the horizontal axis', (
    WidgetTester tester,
  ) async {
    await _pumpStack(tester);

    final TestGesture gesture = await _dragTopCard(tester, const Offset(0, 200));

    expect(_tiltAroundX(tester), lessThan(0.9999));

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a short slow drag restores the card to rest', (
    WidgetTester tester,
  ) async {
    final List<SwipeDirection> commits = <SwipeDirection>[];
    await _pumpStack(tester, onCommit: commits.add);
    final Offset start = tester.getCenter(_top);

    final TestGesture gesture = await _dragTopCard(tester, const Offset(60, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(commits, isEmpty);
    expect(tester.getCenter(_top).dx, closeTo(start.dx, 0.01));
    expect(tester.getCenter(_top).dy, closeTo(start.dy, 0.01));
    expect(_tiltAroundY(tester), closeTo(1.0, 1e-9));
  });

  testWidgets('a vertical drag never commits', (WidgetTester tester) async {
    final List<SwipeDirection> commits = <SwipeDirection>[];
    await _pumpStack(tester, onCommit: commits.add);
    final Offset start = tester.getCenter(_top);

    final TestGesture gesture = await _dragTopCard(tester, const Offset(0, 250));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(commits, isEmpty);
    expect(tester.getCenter(_top).dy, closeTo(start.dy, 0.01));
  });

  testWidgets('dragging past the threshold commits to the right', (
    WidgetTester tester,
  ) async {
    final List<SwipeDirection> commits = <SwipeDirection>[];
    await _pumpStack(tester, onCommit: commits.add);
    final Offset start = tester.getCenter(_top);
    final double width = tester.getSize(_top).width;
    final double distance = width * CardStack.commitDistanceFraction + 40;

    final TestGesture gesture = await _dragTopCard(tester, Offset(distance, 0));
    await gesture.up();

    // Partway through the release the card is still flying off.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.getCenter(_top).dx, greaterThan(start.dx + distance));
    expect(commits, isEmpty);

    await tester.pumpAndSettle();

    expect(commits, <SwipeDirection>[SwipeDirection.right]);
    // The stack does not shift yet, so the card is back on top.
    expect(tester.getCenter(_top).dx, closeTo(start.dx, 0.01));
  });

  testWidgets('dragging left past the threshold commits to the left', (
    WidgetTester tester,
  ) async {
    final List<SwipeDirection> commits = <SwipeDirection>[];
    await _pumpStack(tester, onCommit: commits.add);
    final double width = tester.getSize(_top).width;
    final double distance = width * CardStack.commitDistanceFraction + 40;

    final TestGesture gesture = await _dragTopCard(tester, Offset(-distance, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(commits, <SwipeDirection>[SwipeDirection.left]);
  });

  testWidgets('a fast fling commits even after a short drag', (
    WidgetTester tester,
  ) async {
    final List<SwipeDirection> commits = <SwipeDirection>[];
    await _pumpStack(tester, onCommit: commits.add);

    await tester.fling(_top, const Offset(-100, 0), 1500);
    await tester.pumpAndSettle();

    expect(commits, <SwipeDirection>[SwipeDirection.left]);
  });

  testWidgets('a slow drag just under the threshold restores', (
    WidgetTester tester,
  ) async {
    final List<SwipeDirection> commits = <SwipeDirection>[];
    await _pumpStack(tester, onCommit: commits.add);
    final Offset start = tester.getCenter(_top);
    final double width = tester.getSize(_top).width;
    final double distance = width * CardStack.commitDistanceFraction - 20;

    final TestGesture gesture = await _dragTopCard(tester, Offset(distance, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(commits, isEmpty);
    expect(tester.getCenter(_top).dx, closeTo(start.dx, 0.01));
  });
}
