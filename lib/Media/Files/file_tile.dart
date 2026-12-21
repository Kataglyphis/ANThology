import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/Download/download_button.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Open/open_button.dart';

/// The icon for a file of [path]'s type: a PDF, a picture or any other document.
IconData fileTypeIcon(String path) {
  final String name = path.toLowerCase();
  if (name.endsWith('.pdf')) return Icons.picture_as_pdf_outlined;
  for (final String ext in const <String>[
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
    '.gif',
    '.svg',
  ]) {
    if (name.endsWith(ext)) return Icons.image_outlined;
  }
  return Icons.description_outlined;
}

/// One file's row: its type's icon (in a row 480 px wide and up), its label and details, and buttons to open and download it.
class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.currentDocument});
  final File currentDocument;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String path = currentDocument.baseDir + currentDocument.title;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        // A narrow row, a phone's or a card's, keeps the width for the label.
        leading: constraints.maxWidth < 480
            ? null
            : CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                child: Icon(fileTypeIcon(path), size: 22),
              ),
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
      ),
    );
  }
}
