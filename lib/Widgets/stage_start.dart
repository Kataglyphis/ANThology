import 'package:material_ui/material_ui.dart';

/// The middle of an empty stage: an [icon] or a [title], what to know, and in [children] what to do next.
class StageStart extends StatelessWidget {
  const StageStart({
    super.key,
    this.icon,
    this.title,
    this.lines = const <String>[],
    this.children = const <Widget>[],
  });

  /// For a stage that will hold a picture.
  final IconData? icon;

  /// Null where another start above it has one, or an [icon] says it.
  final String? title;
  final List<String> lines;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: <Widget>[
      if (icon case final IconData icon)
        Icon(
          icon,
          size: 56,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      if (title case final String title)
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      for (final String line in lines) Text(line, textAlign: TextAlign.center),
      ...children,
    ],
  );
}

/// A small line under a start's button: where the model is kept, who answers.
class StageStartNote extends StatelessWidget {
  const StageStartNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
