import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/card_stack/card_stack.dart';
import 'package:uilibrary/theme/tokens.dart';

/// The 3D card stack demo screen. The top card can be dragged and tilted. The
/// stack shift arrives in milestone 4 and the buttons in milestone 5.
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
