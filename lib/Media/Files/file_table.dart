import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_tile.dart';

/// Files to open or download, one per row under an optional [title]; nothing when [docs] is empty.
class FileTable extends StatelessWidget {
  const FileTable({super.key, required this.docs, this.title});

  final List<File> docs;
  final String? title;

  @override
  Widget build(BuildContext context) {
    if (docs.isEmpty) return const SizedBox();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title case final String title) ...<Widget>[
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
          ],
          const Divider(height: 1),
          for (final File doc in docs) ...<Widget>[
            FileTile(currentDocument: doc),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
