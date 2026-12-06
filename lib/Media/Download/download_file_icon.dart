import 'package:material_ui/material_ui.dart';
import 'package:anthology/Media/Download/download_button.dart';
import 'package:anthology/Media/Files/file.dart';

class FileDownloadIcon extends StatelessWidget {
  final File document;
  const FileDownloadIcon({super.key, required this.document});

  // Laid out at its real size with its own outline, not scaled into a frame: the button keeps a 48 px tap target.
  @override
  Widget build(BuildContext context) => DownloadButton(
    assetFullPath: document.baseDir + document.title,
    iconSize: 28,
    outline: Theme.of(context).colorScheme.primary,
  );
}
