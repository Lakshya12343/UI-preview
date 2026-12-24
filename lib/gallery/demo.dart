import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/card_stack/card_stack_placeholder.dart';

/// One entry in the gallery.
class Demo {
  const Demo({
    required this.title,
    required this.description,
    required this.builder,
  });

  final String title;
  final String description;
  final WidgetBuilder builder;
}

final List<Demo> demos = <Demo>[
  Demo(
    title: '3D card stack swipe',
    description: 'Swipe or tap Next to move through a stack of cards.',
    builder: (BuildContext context) => const CardStackPlaceholder(),
  ),
];
