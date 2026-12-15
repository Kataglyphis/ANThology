import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/Download/download_button.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Open/open_button.dart';

class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.currentDocument});
  final File currentDocument;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String path = currentDocument.baseDir + currentDocument.title;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      title: Text(
        currentDocument.label ?? currentDocument.title,
        style: theme.textTheme.titleMedium,
      ),
      subtitle: Text(
        currentDocument.additionalInfo,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          OpenButton(assetFullPath: path),
          const SizedBox(width: 4),
          DownloadButton(assetFullPath: path, iconSize: 24),
        ],
      ),
    );
  }
}
