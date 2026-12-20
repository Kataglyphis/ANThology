import 'package:material_ui/material_ui.dart';

/// A thin bar along the top of a long scrolling [child] that fills as the reader goes down; a short page shows none.
///
/// Only the bar's scale changes while scrolling, so the page under it is not repainted.
class ReadingProgress extends StatefulWidget {
  const ReadingProgress({super.key, required this.child, this.height = 3});

  final Widget child;
  final double height;

  /// A page must scroll at least this share of a screen before the bar shows.
  static const double minScrollScreens = 0.5;

  @override
  State<ReadingProgress> createState() => _ReadingProgressState();
}

class _ReadingProgressState extends State<ReadingProgress> {
  /// Null while the page is too short to need the bar.
  final ValueNotifier<double?> _progress = ValueNotifier<double?>(null);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    final double range = metrics.maxScrollExtent - metrics.minScrollExtent;
    _progress.value =
        range < metrics.viewportDimension * ReadingProgress.minScrollScreens
        ? null
        : ((metrics.pixels - metrics.minScrollExtent) / range).clamp(0, 1);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Stack(
      children: <Widget>[
        // Metrics also arrive when the page first lays out, before any scroll.
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (ScrollMetricsNotification n) =>
              _onMetrics(n.metrics, n.depth),
          child: NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification n) =>
                _onMetrics(n.metrics, n.depth),
            child: widget.child,
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: widget.height,
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: ValueListenableBuilder<double?>(
                  valueListenable: _progress,
                  builder: (BuildContext context, double? progress, _) =>
                      progress == null
                      ? const SizedBox.shrink()
                      : Transform.scale(
                          scaleX: progress,
                          alignment: AlignmentDirectional.centerStart.resolve(
                            Directionality.of(context),
                          ),
                          child: ColoredBox(color: scheme.primary),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
