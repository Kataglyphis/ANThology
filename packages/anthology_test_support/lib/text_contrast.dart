import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The contrast that WCAG 1.4.3 asks of every text on screen, measured with the text's own colour.
///
/// Flutter's [textContrastGuideline] guesses both colours from a blurred picture and takes thin letters for grey. This
/// one draws the page without its letters, then with them in black and in white: the pixels that change are the
/// letters, and the page without them shows their ground. A last picture has boxes in the texts' own colours instead
/// of letters, so an opacity, a gradient or a filter around a text counts as it is seen.
///
/// On a picture or a gradient each pixel of a letter is compared with the ground right under it, and nine tenths of
/// them must have the contrast. A shadow does not help a text. Left out are disabled controls, the page behind a
/// dialog, covered text, icons, and text that a painter draws itself. Three rare cases pass unseen: the picture that a
/// [SnapshotWidget] shows, a shader as a text's own ground, and a nested span without a colour that inherits nothing.
class TextContrastGuideline extends AccessibilityGuideline {
  const TextContrastGuideline();

  @override
  String get description => 'Texts have the contrast that WCAG 1.4.3 asks for';

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    // First what waits for the next frame, or it is built in the middle of a picture.
    await tester.pump();
    Evaluation result = const Evaluation.pass();
    for (final RenderView view in tester.binding.renderViews) {
      result += await _judge(tester.binding, view);
    }
    return result;
  }

  static Future<Evaluation> _judge(
    TestWidgetsFlutterBinding binding,
    RenderView view,
  ) async {
    void draw() => view.owner!
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
    // Texts whose boxes overlap are drawn apart, or the letters of one would count for the other.
    final List<List<_Text>> layers = <List<_Text>>[];
    _collect(view, Offset.zero & view.size, (_Text text) {
      layers
          .firstWhere(
            (List<_Text> layer) => !layer.any(text.overlaps),
            orElse: () => (layers..add(<_Text>[])).last,
          )
          .add(text);
    });
    ui.Image picture(List<_Text> shown, _Look look) {
      for (final _Text text in layers.expand((List<_Text> layer) => layer)) {
        text.show(shown.contains(text) ? look : _Look.gone);
      }
      draw();
      return (view.debugLayer! as OffsetLayer).toImageSync(
        view.paintBounds,
        pixelRatio: 1 / view.flutterView.devicePixelRatio,
      );
    }

    // No await in here: a file that loads meanwhile would change the page between two pictures.
    final ui.Image ground;
    final List<_Layer> drawn;
    try {
      ground = picture(const <_Text>[], _Look.gone);
      drawn = <_Layer>[
        for (final List<_Text> layer in layers)
          (
            texts: layer,
            black: picture(layer, _Look.black),
            white: picture(layer, _Look.white),
            boxes: picture(layer, _Look.boxes),
          ),
      ];
    } finally {
      for (final _Text text in layers.expand((List<_Text> layer) => layer)) {
        text.restore();
      }
      draw();
    }
    return (await binding.runAsync(() async {
      Evaluation result = const Evaluation.pass();
      final int width = ground.width;
      final ByteData under = await _bytes(ground);
      for (final _Layer layer in drawn) {
        final _Pictures pictures = _Pictures(
          width,
          under,
          await _bytes(layer.black),
          await _bytes(layer.white),
          await _bytes(layer.boxes),
        );
        for (final _Run run in layer.texts.expand((_Text text) => text.runs)) {
          final String? fault = _fault(run, pictures.pixelsOf(run));
          if (fault != null) result += Evaluation.fail(fault);
        }
      }
      return result;
    }))!;
  }

  static Future<ByteData> _bytes(ui.Image image) async {
    final ByteData bytes = (await image.toByteData())!;
    image.dispose();
    return bytes;
  }

  static String? _fault(_Run run, Map<_Pair, int> pixels) {
    // WCAG's large text has 18 pt, or 14 pt in bold, and a logical pixel is 0.75 pt.
    final double needed = run.size * 0.75 >= (run.bold ? 14 : 18) ? 3 : 4.5;
    int letters = 0, weak = 0;
    _Pair? worst;
    pixels.forEach((_Pair pair, int count) {
      letters += count;
      if (_ratio(pair) >= needed) return;
      weak += count;
      if (count > (pixels[worst] ?? 0)) worst = pair;
    });
    if (weak * 10 <= letters) return null;
    final _Pair pair = worst!;
    return '"${run.text.trim()}" has a contrast of ${_ratio(pair).toStringAsFixed(2)}, ${_hex(pair.letter)} on '
        '${_hex(pair.ground)}, and needs $needed at ${run.size.toStringAsFixed(1)} px${run.bold ? ' bold' : ''}.';
  }

  static double _ratio(_Pair pair) {
    double light(int rgba) =>
        Color(0xFF000000 | rgba >> 8).computeLuminance() + 0.05;
    final double a = light(pair.letter), b = light(pair.ground);
    return a > b ? a / b : b / a;
  }

  static String _hex(int rgba) =>
      '#${(rgba >> 8).toRadixString(16).padLeft(6, '0')}';

  /// Finds the texts a visitor sees and may use, also those that a screen reader does not hear: they are [unheard].
  static void _collect(
    RenderObject object,
    Rect screen,
    void Function(_Text) add, {
    bool unheard = false,
  }) {
    // The page behind a dialog has left the semantics tree.
    final SemanticsNode? node = object.debugSemantics;
    if (!unheard && node != null && !node.attached) return;
    // The control's own word: a card that merges its parts passes for disabled as a whole.
    if (object is RenderSemanticsAnnotations &&
        object.properties.enabled == false) {
      return;
    }
    final _Text? text = switch (object) {
      RenderParagraph() => _Text(
        object,
        object.text,
        object.textScaler,
        object.getBoxesForSelection,
        (InlineSpan span) => object.text = span,
        screen,
      ),
      RenderEditable(text: final InlineSpan span) => _Text(
        object,
        span,
        object.textScaler,
        object.getBoxesForSelection,
        (InlineSpan span) => object.text = span,
        screen,
      ),
      _ => null,
    };
    if (text != null && text.runs.isNotEmpty) add(text);
    final bool silent =
        unheard ||
        (object is RenderExcludeSemantics && object.excluding) ||
        (object is SemanticsAnnotationsMixin && object.excludeSemantics);
    void visit(RenderObject child) =>
        _collect(child, screen, add, unheard: silent);
    if (object is RenderExcludeSemantics ||
        object is SemanticsAnnotationsMixin) {
      object.visitChildren(visit);
    } else {
      object.visitChildrenForSemantics(visit);
    }
  }
}

/// The colour of a letter in one pixel and of the ground under it, both as rgba.
typedef _Pair = ({int letter, int ground});

/// Letters in one style, and where they are on screen.
typedef _Run = ({String text, double size, bool bold, List<Rect> boxes});

enum _Look { gone, black, white, boxes }

/// Texts that do not overlap, and the page with only them in each look.
typedef _Layer = ({
  List<_Text> texts,
  ui.Image black,
  ui.Image white,
  ui.Image boxes,
});

class _Pictures {
  _Pictures(this._width, this._ground, this._black, this._white, this._boxes);

  final int _width;
  final ByteData _ground, _black, _white, _boxes;

  Map<_Pair, int> pixelsOf(_Run run) {
    final Map<_Pair, int> pixels = <_Pair, int>{};
    for (final Rect box in run.boxes) {
      // Whole pixels only: at the edge of a box its colour is mixed with the ground.
      for (int y = box.top.ceil(); y < box.bottom.floor(); y++) {
        for (int x = box.left.ceil(); x < box.right.floor(); x++) {
          final int at = (y * _width + x) * 4;
          final int ground = _ground.getUint32(at);
          if (_black.getUint32(at) == ground &&
              _white.getUint32(at) == ground) {
            continue;
          }
          final _Pair pair = (letter: _boxes.getUint32(at), ground: ground);
          pixels[pair] = (pixels[pair] ?? 0) + 1;
        }
      }
    }
    return pixels;
  }
}

/// One paragraph or text field of the page.
class _Text {
  _Text(
    RenderBox box,
    this._span,
    TextScaler scaler,
    List<ui.TextBox> Function(TextSelection) boxesOf,
    this._set,
    Rect screen,
  ) {
    final Matrix4 toScreen = box.getTransformTo(null);
    // A FittedBox or a Transform changes how large the letters are seen.
    final double zoom = toScreen.getColumn(1).length;
    int end = 0;
    void visit(InlineSpan span, TextStyle above) {
      if (span is! TextSpan) {
        end++;
        return;
      }
      final TextStyle style = above.merge(span.style);
      final String text = span.text ?? '';
      final int start = end;
      end += text.length;
      final List<Rect> boxes = <Rect>[
        if (!_noLetters.hasMatch(text))
          for (final ui.TextBox box in boxesOf(
            TextSelection(baseOffset: start, extentOffset: end),
          ))
            MatrixUtils.transformRect(toScreen, box.toRect()).intersect(screen),
      ]..removeWhere((Rect box) => box.isEmpty);
      if (boxes.isNotEmpty) {
        runs.add((
          text: text,
          size: zoom * scaler.scale(style.fontSize ?? kDefaultFontSize),
          bold: (style.fontWeight ?? FontWeight.normal).value >= 700,
          boxes: boxes,
        ));
      }
      for (final InlineSpan child in span.children ?? const <InlineSpan>[]) {
        visit(child, style);
      }
    }

    visit(_span, const TextStyle());
  }

  /// White space and the private code points of the icon fonts.
  static final RegExp _noLetters = RegExp(
    r'^[\s\u{E000}-\u{F8FF}\u{F0000}-\u{10FFFD}]*$',
    unicode: true,
  );

  final InlineSpan _span;
  final void Function(InlineSpan) _set;
  final List<_Run> runs = <_Run>[];
  late final Rect _bounds = runs
      .expand((_Run run) => run.boxes)
      .reduce((Rect a, Rect b) => a.expandToInclude(b));

  bool overlaps(_Text other) => _bounds.overlaps(other._bounds);

  void show(_Look look) => _set(_styled(_span, const TextStyle(), look));

  void restore() => _set(_span);

  static InlineSpan _styled(InlineSpan span, TextStyle above, _Look look) {
    if (span is! TextSpan) return span;
    final TextStyle style = above.merge(span.style);
    return TextSpan(
      text: span.text,
      style: style.copyWith(
        foreground: _paint(switch (look) {
          _Look.black => const Color(0xFF000000),
          _Look.white => const Color(0xFFFFFFFF),
          _Look.gone || _Look.boxes => const Color(0x00000000),
        }),
        background: look == _Look.boxes ? _own(style) : null,
        shadows: const <Shadow>[],
      ),
      children: <InlineSpan>[
        for (final InlineSpan child in span.children ?? const <InlineSpan>[])
          _styled(child, style, look),
      ],
    );
  }

  static Paint _paint(Color color) => Paint()..color = color;

  /// What the engine paints the letters with: white if nothing is set.
  static Paint _own(TextStyle style) => style.foreground?.shader != null
      ? style.foreground!
      : _paint(
          Color.alphaBlend(
            style.foreground?.color ?? style.color ?? const Color(0xFFFFFFFF),
            style.background?.color ??
                style.backgroundColor ??
                const Color(0x00000000),
          ),
        );
}
