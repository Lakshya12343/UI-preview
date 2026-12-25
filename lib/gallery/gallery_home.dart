import 'package:material_ui/material_ui.dart';
import 'package:uilibrary/gallery/demo.dart';
import 'package:uilibrary/theme/tokens.dart';

class GalleryHome extends StatelessWidget {
  const GalleryHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UI Library')),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.m),
        itemCount: demos.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: AppSpacing.s),
        itemBuilder: (BuildContext context, int index) {
          final Demo demo = demos[index];
          return Card(
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              title: Text(demo.title),
              subtitle: Text(demo.description),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: demo.builder),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
