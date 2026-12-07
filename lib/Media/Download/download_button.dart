import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

class DownloadButton extends StatelessWidget {
  final String assetFullPath;
  final FileActions? fileActions;
  const DownloadButton({
    super.key,
    required this.assetFullPath,
    this.fileActions,
    this.iconSize = 44,
    this.outline,
  });

  final double iconSize;

  /// A rounded outline drawn by the button itself, so it never takes room from the tap target.
  final Color? outline;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AnthologyLocalizations.of(context)?.downloadFile,
      icon: Icon(Icons.file_download, size: iconSize),
      onPressed: () => performFileAction(
        context,
        () => (fileActions ?? FileActionsScope.of(context)).save(assetFullPath),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        shape: outline == null
            ? null
            : RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: outline!, width: 3),
              ),
      ),
    );
  }
}
