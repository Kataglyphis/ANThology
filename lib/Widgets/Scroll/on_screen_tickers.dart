import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Runs [child]'s animations only while some of it shows in the enclosing scrollable.
///
/// A list builds its items a little beyond the screen, and an animated GIF or WebP there keeps the page drawing frames
/// nobody sees. Outside the viewport [child] gets [TickerMode] off, which pauses such images and every ticker under it;
/// they go on where they stopped once it scrolls back in. Without a scrollable above it, [child] runs as usual.
class OnScreenTickers extends StatefulWidget {
  const OnScreenTickers({super.key, required this.child, this.onChanged});

  final Widget child;

  /// Told when [child] comes into view (true) or leaves it, for a ticker that lives above [child], such as the
  /// page's own.
  final ValueChanged<bool>? onChanged;

  @override
  State<OnScreenTickers> createState() => _OnScreenTickersState();
}

class _OnScreenTickersState extends State<OnScreenTickers> {
  ScrollPosition? _position;
  bool _onScreen = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollPosition? position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_check);
      _position = position?..addListener(_check);
    }
    // A new window size moves the edge of the viewport; the layout it brings comes first.
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final ScrollPosition? position = _position;
    final RenderObject? box = context.findRenderObject();
    if (position == null ||
        !position.hasPixels ||
        !position.hasViewportDimension ||
        box is! RenderBox ||
        !box.hasSize) {
      return;
    }
    final RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(
      box,
    );
    if (viewport == null) return;
    final double start = viewport.getOffsetToReveal(box, 0).offset;
    final double extent = position.axis == Axis.vertical
        ? box.size.height
        : box.size.width;
    final bool onScreen =
        start < position.pixels + position.viewportDimension &&
        start + extent > position.pixels;
    if (onScreen == _onScreen) return;
    setState(() => _onScreen = onScreen);
    widget.onChanged?.call(onScreen);
  }

  @override
  Widget build(BuildContext context) =>
      TickerMode(enabled: _onScreen, child: widget.child);
}
