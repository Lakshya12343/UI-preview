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

/// Which way the top card was swiped away.
enum SwipeDirection { left, right }

/// A 3D-style card stack: the first card is on top, and up to [visibleBehind]
/// cards sit behind it, each one smaller and lower than the one in front.
///
/// The top card follows the finger and tilts in 3D. On release it either
/// commits (flies off the side) or restores (returns to rest). Both use the
/// same calm ease-out with no bounce.
///
/// The stack does not shift yet: after a commit the card returns to the top
/// and [onCommit] is called. Shifting the stack arrives in milestone 4.
class CardStack extends StatefulWidget {
  const CardStack({
    super.key,
    required this.cards,
    this.visibleBehind = 3,
    this.onCommit,
  }) : assert(visibleBehind >= 0, 'visibleBehind must not be negative');

  /// Cards in order, top card first.
  final List<StackCardData> cards;

  /// How many cards to draw behind the top card.
  final int visibleBehind;

  /// Called after the top card has flown off the side.
  final ValueChanged<SwipeDirection>? onCommit;

  /// Vertical distance between neighbouring cards.
  static const double depthOffset = AppSpacing.m;

  /// How much smaller each step back is.
  static const double depthScaleStep = 0.06;

  /// Card height as a multiple of card width.
  static const double heightFactor = 1.25;

  /// A release commits when the card is dragged past this fraction of its
  /// width.
  static const double commitDistanceFraction = 0.35;

  /// A release also commits when the horizontal fling is faster than this
  /// (logical pixels per second) and points the way the card was dragged.
  static const double commitVelocity = 700;

  /// A committed card flies this many card-widths away from where it started.
  static const double flyOutFactor = 1.5;

  /// Perspective strength for the 3D tilt.
  static const double perspective = 0.001;

  /// Tilt around the vertical axis at a full card-width of horizontal drag.
  static const double maxTiltY = 0.35;

  /// Tilt around the horizontal axis at a full card-height of vertical drag.
  static const double maxTiltX = 0.15;

  @override
  State<CardStack> createState() => _CardStackState();
}

class _CardStackState extends State<CardStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Where the top card is, relative to its resting place.
  Offset _offset = Offset.zero;

  /// Start and end of the current release animation.
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;

  /// Set while a committed card is flying off.
  SwipeDirection? _committing;

  /// Size of the top card, taken from the latest layout.
  Size _cardSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.release)
      ..addListener(_onTick)
      ..addStatusListener(_onStatus);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTick() {
    final double t = AppMotion.curve.transform(_controller.value);
    setState(() {
      _offset = Offset.lerp(_from, _to, t)!;
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    final SwipeDirection? direction = _committing;
    if (direction == null) {
      return;
    }
    _committing = null;
    // The stack shifts in milestone 4. Until then the card returns to the top.
    setState(() {
      _offset = Offset.zero;
    });
    widget.onCommit?.call(direction);
  }

  void _animateTo(Offset target, {SwipeDirection? commit}) {
    _committing = commit;
    _from = _offset;
    _to = target;
    _controller.forward(from: 0);
  }

  void _onPanStart(DragStartDetails details) {
    // Grabbing the card mid-release cancels any commit in progress.
    _controller.stop();
    _committing = null;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _offset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final double dx = _offset.dx;
    final double vx = details.velocity.pixelsPerSecond.dx;
    final bool farEnough =
        dx.abs() > _cardSize.width * CardStack.commitDistanceFraction;
    final bool flung =
        vx.abs() > CardStack.commitVelocity && vx.sign == dx.sign;

    if (farEnough || flung) {
      final SwipeDirection direction = dx > 0
          ? SwipeDirection.right
          : SwipeDirection.left;
      _animateTo(
        Offset(dx.sign * _cardSize.width * CardStack.flyOutFactor, _offset.dy),
        commit: direction,
      );
    } else {
      _animateTo(Offset.zero);
    }
  }

  void _onPanCancel() {
    _animateTo(Offset.zero);
  }

  /// Perspective plus a tilt that follows the drag.
  Matrix4 _tiltMatrix() {
    final double width = math.max(_cardSize.width, 1.0);
    final double height = math.max(_cardSize.height, 1.0);
    final double tiltY =
        (_offset.dx / width).clamp(-1.0, 1.0) * CardStack.maxTiltY;
    final double tiltX =
        -(_offset.dy / height).clamp(-1.0, 1.0) * CardStack.maxTiltX;
    return Matrix4.identity()
      ..setEntry(3, 2, CardStack.perspective)
      ..rotateX(tiltX)
      ..rotateY(tiltY);
  }

  Widget _buildTopCard() {
    return Transform.translate(
      key: const ValueKey<String>('card-stack-offset'),
      offset: _offset,
      child: Transform(
        key: const ValueKey<String>('card-stack-tilt'),
        alignment: Alignment.center,
        transform: _tiltMatrix(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          onPanCancel: _onPanCancel,
          child: StackCardFace(
            key: const ValueKey<int>(0),
            data: widget.cards[0],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return const SizedBox.shrink();
    }
    final int behind = math.min(widget.visibleBehind, widget.cards.length - 1);
    final double reserved = behind * CardStack.depthOffset;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final double height = math.max(
          0.0,
          math.min(
            constraints.maxHeight - reserved,
            width * CardStack.heightFactor,
          ),
        );
        _cardSize = Size(width, height);

        // Back to front, so the top card is painted last.
        final List<Widget> layers = <Widget>[
          for (int depth = behind; depth >= 0; depth--)
            Positioned(
              left: 0,
              top: 0,
              width: width,
              height: height,
              child: depth == 0
                  ? _buildTopCard()
                  : Transform.translate(
                      offset: Offset(0, depth * CardStack.depthOffset),
                      child: Transform.scale(
                        scale: 1 - depth * CardStack.depthScaleStep,
                        alignment: Alignment.bottomCenter,
                        child: StackCardFace(
                          key: ValueKey<int>(depth),
                          data: widget.cards[depth],
                          showHeadline: false,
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
