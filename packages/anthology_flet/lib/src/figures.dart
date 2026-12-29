import 'package:anthology/Widgets/Figures/figure_colors.dart';
import 'package:anthology/Widgets/Figures/figure_tiles.dart';
import 'package:anthology/Widgets/Figures/line_chart.dart';
import 'package:anthology/Widgets/Figures/line_chart_painter.dart';
import 'package:anthology/Widgets/Figures/titled_card.dart';
import 'package:anthology/Widgets/Figures/value_bars.dart';
import 'package:flet/flet.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A card with a heading, a hint, and one control.
class TitledCardControl extends StatelessWidget {
  const TitledCardControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: TitledCard(
      title: control.getString('title', '')!,
      hint: control.getString('hint'),
      child: control.buildWidget('content') ?? const SizedBox.shrink(),
    ),
  );
}

/// Headline figures from `[name, value]` pairs.
class FigureTilesControl extends StatelessWidget {
  const FigureTilesControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: FigureTiles(
      figures: <Figure>[
        for (final dynamic pair
            in control.get<List<dynamic>>('figures') ?? <dynamic>[])
          (name: '${pair[0]}', value: '${pair[1]}'),
      ],
    ),
  );
}

/// Words a value in the page's language, with the control's `unit` behind it.
String Function(double) _format(BuildContext context, Control control) {
  final String unit = control.getString('unit', '')!;
  final NumberFormat number = NumberFormat(
    '#,##0.#',
    Localizations.localeOf(context).languageCode,
  );
  return (double value) => '${number.format(value)} $unit'.trimRight();
}

/// Named values as bars from `[name, value, note, detail]`; `sequence` lets each start where the last one ended.
class ValueBarsControl extends StatelessWidget {
  const ValueBarsControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: ValueBars(
      color: figureColors(context).first,
      format: _format(context, control),
      sequence: control.getBool('sequence', false)!,
      scale: control.getDouble('full_at', 0)!,
      bars: <ValueBar>[
        for (final dynamic bar
            in control.get<List<dynamic>>('bars') ?? const <dynamic>[])
          ValueBar(
            '${bar[0]}',
            (bar[1] as num).toDouble(),
            note: bar[2] as String?,
            detail: '${bar[3]}',
          ),
      ],
    ),
  );
}

/// Lines over time; `series` holds `[label, [[at, value], …]]`, and `unit` stands behind each value.
class LineChartControl extends StatelessWidget {
  const LineChartControl({super.key, required this.control});

  final Control control;

  static List<TimedValue> _points(List<dynamic> pairs) => <TimedValue>[
    for (final dynamic pair in pairs)
      (at: (pair[0] as num).toDouble(), value: (pair[1] as num).toDouble()),
  ];

  @override
  Widget build(BuildContext context) {
    final FigureColors colors = figureColors(context);
    final List<Color> inks = <Color>[colors.first, colors.second, colors.third];
    return LayoutControl(
      control: control,
      child: LineChart(
        seconds: control.getDouble('seconds', 1)!,
        limit: control.getDouble('limit'),
        limitLabel: control.getString('limit_label'),
        cut: control.getBool('cut', false)!,
        format: _format(context, control),
        series: <ChartSeries>[
          for (final (int i, dynamic line)
              in (control.get<List<dynamic>>('series') ?? <dynamic>[]).indexed)
            ChartSeries(
              label: '${line[0]}',
              color: inks[i % inks.length],
              points: _points(line[1] as List<dynamic>),
            ),
        ],
      ),
    );
  }
}
