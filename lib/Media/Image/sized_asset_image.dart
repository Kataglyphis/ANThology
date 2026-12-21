import 'package:material_ui/material_ui.dart';

/// An asset image decoded at the size it is drawn, not at the file's: less decoding and less GPU memory, mostly on phones.
///
/// With a bounded height the decode is wide enough to cover a box twice as wide as tall, so [BoxFit.cover] stays sharp
/// for pictures up to 2:1. The width is rounded up to one of a few [steps], so a window being resized decodes the
/// picture again only when it crosses one, and the old picture stays up until the new one is ready.
class SizedAssetImage extends StatelessWidget {
  const SizedAssetImage(
    this.path, {
    super.key,
    this.fit,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.width,
    this.height,
  });

  final String path;
  final BoxFit? fit;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final double? width;
  final double? height;

  /// Decode widths in device pixels; past the last, whole multiples of 1024.
  static const List<int> steps = <int>[
    128, 192, 256, 384, 512, 768, 1024, 1536, 2048, 3072, 4096, //
  ];

  /// The decode width for a box of [constraints], the smallest of [steps] that covers it, or null when nothing bounds
  /// it.
  static int? decodeWidth(BoxConstraints constraints, double pixelRatio) {
    final double w = constraints.hasBoundedWidth ? constraints.maxWidth : 0;
    final double h = constraints.hasBoundedHeight ? constraints.maxHeight : 0;
    final double logical = w > 2 * h ? w : 2 * h;
    if (logical <= 0) return null;
    final int needed = (logical * pixelRatio).ceil();
    for (final int step in steps) {
      if (step >= needed) return step;
    }
    return (needed / 1024).ceil() * 1024;
  }

  @override
  Widget build(BuildContext context) {
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    // A visitor who asks for less motion sees an animated GIF or WebP's first frame, held.
    return TickerMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) =>
            Image.asset(
              path,
              fit: fit,
              width: width,
              height: height,
              semanticLabel: semanticLabel,
              excludeFromSemantics: excludeFromSemantics,
              cacheWidth: decodeWidth(constraints, ratio),
              gaplessPlayback: true,
            ),
      ),
    );
  }
}
