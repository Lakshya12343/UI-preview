import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/theme/tokens.dart';

/// Data for one card in the stack.
class StackCardData {
  const StackCardData({
    required this.headline,
    required this.color,
    required this.onColor,
  });

  /// Builds a card and picks whichever of cream or ink text reads better on
  /// [color].
  factory StackCardData.readable({
    required String headline,
    required Color color,
  }) {
    return StackCardData(
      headline: headline,
      color: color,
      onColor: readableOn(color),
    );
  }

  final String headline;
  final Color color;
  final Color onColor;

  /// Five placeholder cards in the design-system card colors, top card first.
  /// The headlines are placeholders until the real copy is decided.
  static final List<StackCardData> placeholders = List<StackCardData>.generate(
    AppColors.cards.length,
    (int index) => StackCardData.readable(
      headline: 'Placeholder headline ${index + 1}',
      color: AppColors.cards[index],
    ),
  );
}

/// WCAG contrast ratio between two colors, from 1 (none) to 21 (max).
double contrastRatio(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double lighter = math.max(la, lb);
  final double darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

/// Returns cream paper or warm ink, whichever has the higher contrast on
/// [background].
Color readableOn(Color background) {
  final double onPaper = contrastRatio(background, AppColors.paper);
  final double onInk = contrastRatio(background, AppColors.ink);
  return onPaper >= onInk ? AppColors.paper : AppColors.ink;
}

/// The face of a single card: a rounded color block with an optional headline.
class StackCardFace extends StatelessWidget {
  const StackCardFace({
    super.key,
    required this.data,
    this.showHeadline = true,
  });

  final StackCardData data;
  final bool showHeadline;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: data.color,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.darkHairline),
      ),
      child: showHeadline
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  data.headline,
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: data.onColor),
                ),
              ),
            )
          : null,
    );
  }
}

/// A static 3D-style card stack: the first card is on top, and up to
/// [visibleBehind] cards sit behind it, each one smaller and lower than the
/// one in front.
///
/// Layout only. There are no gestures and no animation yet.
class CardStack extends StatelessWidget {
  const CardStack({super.key, required this.cards, this.visibleBehind = 3})
    : assert(visibleBehind >= 0, 'visibleBehind must not be negative');

  /// Cards in order, top card first.
  final List<StackCardData> cards;

  /// How many cards to draw behind the top card.
  final int visibleBehind;

  /// Vertical distance between neighbouring cards.
  static const double depthOffset = AppSpacing.m;

  /// How much smaller each step back is.
  static const double depthScaleStep = 0.06;

  /// Card height as a multiple of card width.
  static const double heightFactor = 1.25;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const SizedBox.shrink();
    }
    final int behind = math.min(visibleBehind, cards.length - 1);
    final double reserved = behind * depthOffset;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double height = math.max(
          0.0,
          math.min(constraints.maxHeight - reserved, width * heightFactor),
        );

        // Back to front, so the top card is painted last.
        final List<Widget> layers = <Widget>[
          for (int depth = behind; depth >= 0; depth--)
            Positioned(
              left: 0,
              top: 0,
              width: width,
              height: height,
              child: Transform.translate(
                offset: Offset(0, depth * depthOffset),
                child: Transform.scale(
                  scale: 1 - depth * depthScaleStep,
                  alignment: Alignment.bottomCenter,
                  child: StackCardFace(
                    key: ValueKey<int>(depth),
                    data: cards[depth],
                    showHeadline: depth == 0,
                  ),
                ),
              ),
            ),
        ];

        return Center(
          child: SizedBox(
            width: width,
            height: height + reserved,
            child: Stack(clipBehavior: Clip.none, children: layers),
          ),
        );
      },
    );
  }
}
