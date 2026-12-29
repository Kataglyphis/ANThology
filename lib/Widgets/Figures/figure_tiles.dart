import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A figure's name and its value, already worded.
typedef Figure = ({String name, String value});

/// Headline figures: tiles of one width, or a list where fewer than three of them fit beside each other.
class FigureTiles extends StatelessWidget {
  const FigureTiles({super.key, required this.figures});

  final List<Figure> figures;

  /// The narrowest tile at the normal text size.
  static const double _narrowest = 160;
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final double narrowest =
        _narrowest * MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final int columns = ((box.maxWidth + _gap) / (narrowest + _gap))
            .floor();
        return columns < 3
            ? _list(context, box.maxWidth / 2)
            : _grid(context, math.min(columns, 5));
      },
    );
  }

  Widget _grid(BuildContext context, int columns) => Column(
    spacing: _gap,
    children: <Widget>[
      for (int from = 0; from < figures.length; from += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: <Widget>[
              for (int i = from; i < from + columns; i++)
                Expanded(
                  child: i < figures.length
                      ? _tile(context, figures[i])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );

  static Widget _tile(BuildContext context, Figure figure) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 4,
        children: <Widget>[
          _name(context, figure.name),
          _value(figure.value, Theme.of(context).textTheme.titleLarge),
        ],
      ),
    ),
  );

  Widget _list(BuildContext context, double widestValue) => Card(
    // A screen reader reads the figures one by one.
    semanticContainer: false,
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: <Widget>[
          for (final Figure figure in figures)
            MergeSemantics(
              child: Row(
                spacing: 12,
                children: <Widget>[
                  Expanded(child: _name(context, figure.name)),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: widestValue),
                    child: _value(
                      figure.value,
                      Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  /// On one line, smaller where that is too narrow for it.
  static Widget _value(String value, TextStyle? style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(value, maxLines: 1, style: style),
  );

  static Widget _name(BuildContext context, String name) {
    final ThemeData theme = Theme.of(context);
    return Text(
      name,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
