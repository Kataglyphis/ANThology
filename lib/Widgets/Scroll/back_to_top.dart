import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Puts a small button in the corner of a long scrolling [child] once the reader is more than a screen down; it takes
/// them back to the start.
///
/// It listens to the scroll notifications [child]'s own scrollable sends, so [child] needs no controller. The scroll
/// glides back, or jumps when the system asks for less motion.
class BackToTop extends StatefulWidget {
  const BackToTop({super.key, required this.child});

  final Widget child;

  /// How many screens down the button shows.
  static const double showAfterScreens = 1.2;

  @override
  State<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends State<BackToTop> {
  ScrollPosition? _position;
  bool _shown = false;

  bool _onScroll(ScrollNotification notification) {
    // Only the page's own scrollable: a list nested in the page is not the page.
    if (notification.depth != 0) return false;
    final ScrollMetrics metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;
    final bool shown =
        metrics.pixels - metrics.minScrollExtent >
        metrics.viewportDimension * BackToTop.showAfterScreens;
    final BuildContext? context = notification.context;
    if (context != null) _position = Scrollable.maybeOf(context)?.position;
    if (shown != _shown) setState(() => _shown = shown);
    return false;
  }

  void _toTop() {
    final ScrollPosition? position = _position;
    if (position == null || !position.hasPixels) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(position.minScrollExtent);
    } else {
      position.animateTo(
        position.minScrollExtent,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    // An app without ANThology's delegate still gets a label.
    final String label =
        AnthologyLocalizations.of(context)?.backToTop ?? 'Back to top';
    return Stack(
      // The child keeps the constraints it was given: a short or narrow page does not shrink to its content.
      fit: StackFit.passthrough,
      children: <Widget>[
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        PositionedDirectional(
          end: 20,
          bottom: 20,
          child: IgnorePointer(
            ignoring: !_shown,
            child: AnimatedSlide(
              offset: _shown ? Offset.zero : const Offset(0, 0.4),
              duration: still
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: _shown ? 1 : 0,
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                // Hidden, it is no stop for the keyboard nor for a screen reader.
                child: ExcludeFocus(
                  excluding: !_shown,
                  child: ExcludeSemantics(
                    excluding: !_shown,
                    child: FloatingActionButton.small(
                      heroTag: null,
                      tooltip: label,
                      onPressed: _toTop,
                      child: const Icon(Icons.arrow_upward),
                    ),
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
