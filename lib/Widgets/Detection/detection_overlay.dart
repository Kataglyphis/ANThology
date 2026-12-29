import 'dart:math' as math;

import 'package:anthology/Widgets/Detection/class_names.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// One box to draw, in its source's own pixels, with the name and score it is labelled with.
@immutable
class OverlayBox {
  const OverlayBox({
    required this.rect,
    this.classId = -1,
    required this.label,
    required this.score,
  });

  final Rect rect;

  /// The COCO class id, for an app that filters by it; -1 where none does.
  final int classId;
  final String label;
  final double score;
}

/// The boxes of one frame or image and the size of the picture they were found in.
@immutable
class OverlayFrame {
  const OverlayFrame({required this.source, this.boxes = const <OverlayBox>[]});

  /// Nothing found yet, over a picture of [source]'s size.
  const OverlayFrame.empty(this.source) : boxes = const <OverlayBox>[];

  final Size source;
  final List<OverlayBox> boxes;

  /// Only the boxes [keep] accepts, over the same picture.
  OverlayFrame where(bool Function(OverlayBox box) keep) =>
      OverlayFrame(source: source, boxes: boxes.where(keep).toList());
}

/// What a screen reader says for [frame]: `3 found: person ×2, cat`, the most frequent class first.
String detectionSummary(AnthologyLocalizations l10n, OverlayFrame frame) {
  if (frame.boxes.isEmpty) return l10n.detectionNone;
  final counts = <String, int>{};
  for (final box in frame.boxes) {
    final name = className(box.label, l10n.localeName);
    counts.update(name, (n) => n + 1, ifAbsent: () => 1);
  }
  final classes = counts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return l10n.detectionSummary(
    frame.boxes.length,
    classes
        .map((e) => e.value == 1 ? e.key : '${e.key} ×${e.value}')
        .join(', '),
  );
}

/// The one overlay every camera and image view of the apps draws its boxes with. A screen reader reads
/// [detectionSummary]; the painted boxes say nothing to it.
class DetectionOverlay extends StatelessWidget {
  const DetectionOverlay({super.key, required this.frame});

  final OverlayFrame frame;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AnthologyLocalizations.of(context);
    final paint = CustomPaint(
      key: const Key('detection-boxes'),
      painter: DetectionOverlayPainter(
        frame: frame,
        color: scheme.primary,
        textColor: scheme.onPrimary,
        textStyle: theme.textTheme.labelMedium ?? const TextStyle(fontSize: 12),
        language: l10n?.localeName ?? 'en',
      ),
    );
    if (l10n == null) return paint;
    // Not a live region: a camera's summary changes many times a second; it is read when focused.
    return Semantics(
      container: true,
      label: detectionSummary(l10n, frame),
      child: paint,
    );
  }
}

/// [DetectionOverlay] for a frame that changes many times a second: only the overlay repaints, not the view.
class LiveDetectionOverlay extends StatelessWidget {
  const LiveDetectionOverlay({super.key, required this.frame});

  final ValueListenable<OverlayFrame> frame;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ValueListenableBuilder<OverlayFrame>(
      valueListenable: frame,
      builder: (context, value, _) => DetectionOverlay(frame: value),
    ),
  );
}

/// Paints [frame]'s boxes, scaled from the source's pixels onto the widget, each with a tag `name 87 %`.
class DetectionOverlayPainter extends CustomPainter {
  DetectionOverlayPainter({
    required this.frame,
    required this.color,
    required this.textColor,
    required this.textStyle,
    this.language = 'en',
  });

  final OverlayFrame frame;
  final Color color;

  /// The tag's text and a rim around each box, which shows on a picture in the box's own [color] too.
  final Color textColor;
  final TextStyle textStyle;

  /// The page's language, which names the classes.
  final String language;

  /// Where a [tag] goes for the box at [rect] in a picture of [size]: on its upper edge, inside the picture, and under
  /// every one of [taken] that it would cover.
  @visibleForTesting
  static Rect placeTag(Rect rect, Size tag, Size size, List<Rect> taken) {
    Rect spot =
        Offset(
          rect.left.clamp(0, math.max(0, size.width - tag.width)),
          math.max(0, rect.top - tag.height),
        ) &
        tag;
    // From the top down, so what it moves under cannot lead back to one above.
    for (final Rect other
        in taken.toList()..sort((a, b) => a.top.compareTo(b.top))) {
      if (spot.overlaps(other)) {
        spot = spot.translate(0, other.bottom - spot.top);
      }
    }
    return spot;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final source = frame.source;
    if (frame.boxes.isEmpty || source.width <= 0 || source.height <= 0) return;
    final sx = size.width / source.width;
    final sy = size.height / source.height;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final rim = line(textColor.withValues(alpha: 0.6), 4);
    final stroke = line(color, 2);
    final fill = Paint()..color = color;
    final rects = <Rect>[
      for (final box in frame.boxes)
        Rect.fromLTRB(
          box.rect.left * sx,
          box.rect.top * sy,
          box.rect.right * sx,
          box.rect.bottom * sy,
        ),
    ];
    for (final rect in rects) {
      canvas
        ..drawRect(rect, rim)
        ..drawRect(rect, stroke);
    }
    // The tags come last, so no box's edge runs through a name.
    final tags = <Rect>[];
    for (final (i, box) in frame.boxes.indexed) {
      final name = className(box.label, language);
      final text = TextPainter(
        text: TextSpan(
          text: '$name ${(box.score * 100).round()} %',
          style: textStyle.copyWith(color: textColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final tag = placeTag(
        rects[i],
        Size(text.width + 10, text.height + 2),
        size,
        tags,
      );
      tags.add(tag);
      canvas.drawRect(tag, fill);
      text
        ..paint(canvas, tag.topLeft + const Offset(5, 1))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(DetectionOverlayPainter old) =>
      old.frame != frame ||
      old.color != color ||
      old.textColor != textColor ||
      old.textStyle != textStyle ||
      old.language != language;
}
