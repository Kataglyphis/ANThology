import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// An [ExpansionTile] that scrolls the page to what it opened: at the lower edge of a screen only its arrow turned.
class DetailsTile extends StatefulWidget {
  const DetailsTile({
    super.key,
    required this.title,
    required this.children,
    this.childrenPadding,
    this.initiallyExpanded = false,
  });

  final String title;
  final List<Widget> children;
  final EdgeInsetsGeometry? childrenPadding;

  /// Open from the start where what it holds is already in use; the page does not scroll to it then.
  final bool initiallyExpanded;

  @override
  State<DetailsTile> createState() => _DetailsTileState();
}

class _DetailsTileState extends State<DetailsTile> {
  void _opened(bool open) {
    if (!open) return;
    // The tile opens at once, so the next frame knows its height; the scroll is the only motion.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    if (!mounted) return;
    final ScrollPosition? page = Scrollable.maybeOf(context)?.position;
    final RenderObject? tile = context.findRenderObject();
    if (page == null || tile == null) return;
    final RenderAbstractViewport view = RenderAbstractViewport.of(tile);
    // Its end comes into view, unless that would push its title out.
    final double target = math
        .min(
          view.getOffsetToReveal(tile, 0).offset,
          math.max(page.pixels, view.getOffsetToReveal(tile, 1).offset),
        )
        .clamp(page.minScrollExtent, page.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      page.jumpTo(target);
    } else {
      page.animateTo(
        target,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(widget.title),
    initiallyExpanded: widget.initiallyExpanded,
    onExpansionChanged: _opened,
    expansionAnimationStyle: AnimationStyle.noAnimation,
    childrenPadding: widget.childrenPadding,
    // Open, it stands on the page like a card.
    shape: Theme.of(context).cardTheme.shape,
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    children: widget.children,
  );
}
