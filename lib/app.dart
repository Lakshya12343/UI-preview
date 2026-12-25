import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/gallery/gallery_home.dart';
import 'package:uilibrary/theme/app_theme.dart';

class UiLibraryApp extends StatelessWidget {
  const UiLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UI Library',
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.dark,
      home: const GalleryHome(),
    );
  }
}
