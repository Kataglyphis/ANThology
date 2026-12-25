import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Whether some of [context]'s box lies in the view of the scrollable at [position], or within [margin] (a share of the
/// view) of it; null without a scrollable or a layout.
bool? isInView(
  BuildContext context,
  ScrollPosition? position, {
  double margin = 0,
}) {
  final RenderObject? box = context.findRenderObject();
  if (position == null ||
      !position.hasPixels ||
      !position.hasViewportDimension ||
      box is! RenderBox ||
      !box.hasSize) {
    return null;
  }
  final RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(box);
  if (viewport == null) return null;
  final double start = viewport.getOffsetToReveal(box, 0).offset;
  final double extent = position.axis == Axis.vertical
      ? box.size.height
      : box.size.width;
  final double ahead = position.viewportDimension * margin;
  return start < position.pixels + position.viewportDimension + ahead &&
      start + extent > position.pixels - ahead;
}
