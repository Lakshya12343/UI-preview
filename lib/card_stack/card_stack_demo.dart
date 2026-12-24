import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/card_stack/card_stack.dart';
import 'package:uilibrary/theme/tokens.dart';

/// The 3D card stack demo screen. Static layout for now; swipe, tilt and the
/// buttons arrive in later milestones.
class CardStackDemo extends StatelessWidget {
  const CardStackDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('3D card stack swipe')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: CardStack(cards: StackCardData.placeholders),
        ),
      ),
    );
  }
}
