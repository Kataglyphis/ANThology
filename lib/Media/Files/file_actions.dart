import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Files/file_actions_contract.dart';
import 'package:anthology/Media/Files/file_actions_native.dart'
    if (dart.library.js_interop) 'package:anthology/Media/Files/file_actions_web.dart'
    as platform;
import 'package:anthology/l10n/anthology_localizations.dart';

export 'package:anthology/Media/Files/file_actions_contract.dart';

final FileActions defaultFileActions = platform.createFileActions();

/// Gives the widgets below one [FileActions], such as an integration test's fake around the whole app.
class FileActionsScope extends InheritedWidget {
  const FileActionsScope({
    super.key,
    required this.actions,
    required super.child,
  });

  final FileActions actions;

  /// The nearest scope's actions, else [defaultFileActions]; read in callbacks, so it adds no dependency.
  static FileActions of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FileActionsScope>()?.actions ??
      defaultFileActions;

  @override
  bool updateShouldNotify(FileActionsScope oldWidget) =>
      actions != oldWidget.actions;
}

/// Reports action failures in the page instead of letting a button callback throw.
Future<void> performFileAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final message = AnthologyLocalizations.of(context)!.fileActionFailed;
  try {
    await action();
  } catch (error, stack) {
    debugPrint('File action failed: $error\n$stack');
    if (context.mounted) {
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
