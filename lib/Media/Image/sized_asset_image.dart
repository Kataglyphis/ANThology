import 'package:material_ui/material_ui.dart';

/// An asset image decoded at the size it is drawn, not at the file's: less decoding and less GPU memory, mostly on phones.
///
/// With a bounded height the decode is wide enough to cover a box twice as wide as tall, so [BoxFit.cover] stays sharp
/// for pictures up to 2:1.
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

  /// The decode width for a box of [constraints], or null when nothing bounds it.
  static int? decodeWidth(BoxConstraints constraints, double pixelRatio) {
    final double w = constraints.hasBoundedWidth ? constraints.maxWidth : 0;
    final double h = constraints.hasBoundedHeight ? constraints.maxHeight : 0;
    final double logical = w > 2 * h ? w : 2 * h;
    if (logical <= 0) return null;
    return (logical * pixelRatio).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) =>
          Image.asset(
            path,
            fit: fit,
            width: width,
            height: height,
            semanticLabel: semanticLabel,
            excludeFromSemantics: excludeFromSemantics,
            cacheWidth: decodeWidth(constraints, ratio),
          ),
    );
  }
}
