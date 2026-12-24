import 'package:material_ui/material_ui.dart';

/// Stand-in screen until the card stack is built in milestone 2.
class CardStackPlaceholder extends StatelessWidget {
  const CardStackPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('3D card stack swipe')),
      body: const Center(child: Text('Card stack: coming in milestone 2')),
    );
  }
}
