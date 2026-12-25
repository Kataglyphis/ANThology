import 'package:anthology_test_support/app_contracts.dart';
import 'package:anthology_test_support/text_contrast.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Judges [child] on a white page, or on a black one in the dark theme.
Future<Evaluation> _judge(
  WidgetTester tester,
  Widget child, [
  Brightness brightness = Brightness.light,
]) async {
  final SemanticsHandle semantics = tester.ensureSemantics();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        brightness: brightness,
        scaffoldBackgroundColor: _page(brightness),
      ),
      home: Scaffold(
        body: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );
  final Evaluation result = await const TextContrastGuideline().evaluate(
    tester,
  );
  semantics.dispose();
  return result;
}

Color _page(Brightness brightness) =>
    brightness == Brightness.light ? Colors.white : Colors.black;

Text _styled(TextStyle style) => Text('some words', style: style);

Text _words(Color color, {double size = 14, FontWeight? weight}) =>
    _styled(TextStyle(color: color, fontSize: size, fontWeight: weight));

Paint _paint(Color color) => Paint()..color = color;

Widget _across(
  List<Color> colors, {
  List<double>? stops,
  required Widget child,
}) => DecoratedBox(
  decoration: BoxDecoration(
    gradient: LinearGradient(colors: colors, stops: stops),
  ),
  child: child,
);

Widget _dyed(List<Color> colors) => ShaderMask(
  blendMode: BlendMode.srcIn,
  shaderCallback: LinearGradient(colors: colors).createShader,
  child: _words(Colors.red),
);

/// 3.5:1 on white: enough for large text only.
const Color _grey = Color(0xFF888888);

/// 1.9:1 on white.
const Color _pale = Color(0xFFBBBBBB);

void main() {
  for (final Brightness brightness in Brightness.values) {
    final Color page = _page(brightness);
    final Color ink = _page(
      brightness == Brightness.light ? Brightness.dark : Brightness.light,
    );
    final Color weak = Color.lerp(page, ink, 0.3)!;
    final Color fair = Color.lerp(page, ink, 0.7)!;
    const Color card = Color(0xFF336699);
    final Map<String, (Widget, Widget)>
    weakAndStrong = <String, (Widget, Widget)>{
      'its colour': (_words(weak), _words(fair)),
      'the alpha of its colour': (
        _words(ink.withValues(alpha: 0.3)),
        _words(ink.withValues(alpha: 0.7)),
      ),
      'an opacity around it': (
        Opacity(opacity: 0.3, child: _words(ink)),
        Opacity(opacity: 0.7, child: _words(ink)),
      ),
      'the card under it': (
        ColoredBox(color: card, child: _words(const Color(0xFF88AACC))),
        ColoredBox(color: card, child: _words(Colors.white)),
      ),
      'an opacity around its card': (
        Opacity(
          opacity: 0.3,
          child: ColoredBox(color: ink, child: _words(page)),
        ),
        Opacity(
          opacity: 0.9,
          child: ColoredBox(color: ink, child: _words(page)),
        ),
      ),
      'the gradient under it': (
        _across(<Color>[page, ink], child: _words(ink)),
        _across(<Color>[page, weak], child: _words(ink)),
      ),
      'the gradient that dyes it': (
        _dyed(<Color>[ink, page]),
        _dyed(<Color>[ink, fair]),
      ),
      'the paint of its letters': (
        _styled(TextStyle(foreground: _paint(weak))),
        _styled(TextStyle(foreground: _paint(fair))),
      ),
      'its alpha on a ground of its own': (
        _styled(
          TextStyle(color: page.withValues(alpha: 0.3), backgroundColor: ink),
        ),
        _styled(
          TextStyle(color: page.withValues(alpha: 0.7), backgroundColor: ink),
        ),
      ),
      'its painted alpha on a ground of its own': (
        _styled(
          TextStyle(
            foreground: _paint(page.withValues(alpha: 0.3)),
            backgroundColor: ink,
          ),
        ),
        _styled(
          TextStyle(
            foreground: _paint(page.withValues(alpha: 0.7)),
            backgroundColor: ink,
          ),
        ),
      ),
      'its alpha on a painted ground': (
        _styled(
          TextStyle(
            color: page.withValues(alpha: 0.3),
            background: _paint(ink),
          ),
        ),
        _styled(
          TextStyle(
            color: page.withValues(alpha: 0.7),
            background: _paint(ink),
          ),
        ),
      ),
    };
    for (final MapEntry<String, (Widget, Widget)>(
          key: String why,
          value: (Widget weak, Widget strong),
        )
        in weakAndStrong.entries) {
      testWidgets('$why can make a text too weak, ${brightness.name}', (
        WidgetTester tester,
      ) async {
        expect((await _judge(tester, weak, brightness)).passed, isFalse);
        final Evaluation result = await _judge(tester, strong, brightness);
        expect(result.passed, isTrue, reason: result.reason);
      });
    }
  }

  testWidgets('names the weak word among strong ones, its colours and need', (
    WidgetTester tester,
  ) async {
    final Evaluation result = await _judge(
      tester,
      const Text.rich(
        TextSpan(
          text: 'strong ',
          style: TextStyle(color: Colors.black),
          children: <InlineSpan>[
            TextSpan(
              text: 'weak',
              style: TextStyle(color: _pale),
            ),
            TextSpan(text: ' strong'),
          ],
        ),
      ),
    );
    expect(
      result.reason,
      '"weak" has a contrast of 1.92, #bbbbbb on #ffffff, and needs 4.5 at 14.0 px.',
    );
  });

  testWidgets('large text needs less: 24 px, or 19 px in bold', (
    WidgetTester tester,
  ) async {
    for (final (double size, FontWeight weight, bool enough)
        in <(double, FontWeight, bool)>[
          (24, FontWeight.w400, true),
          (23, FontWeight.w400, false),
          (19, FontWeight.w700, true),
          (19, FontWeight.w600, false),
          (18, FontWeight.w700, false),
        ]) {
      final Evaluation result = await _judge(
        tester,
        _words(_grey, size: size, weight: weight),
      );
      expect(result.passed, enough, reason: '$size px, $weight');
    }
    // 3.03:1 and 2.99:1 on white.
    for (final (int grey, bool enough) in <(int, bool)>[
      (0xFF949494, true),
      (0xFF959595, false),
    ]) {
      final Evaluation result = await _judge(
        tester,
        _words(Color(grey), size: 24),
      );
      expect(result.passed, enough, reason: result.reason);
    }
  });

  testWidgets('the size of a text is the one that is seen', (
    WidgetTester tester,
  ) async {
    final Evaluation enlarged = await _judge(
      tester,
      const Text(
        'words',
        textScaler: TextScaler.linear(2),
        style: TextStyle(color: _grey, fontSize: 12),
      ),
    );
    expect(enlarged.passed, isTrue, reason: enlarged.reason);
    final Evaluation turned = await _judge(
      tester,
      Transform.rotate(angle: 0.9, child: _words(_grey, size: 24)),
    );
    expect(turned.passed, isTrue, reason: turned.reason);
    final Evaluation shrunk = await _judge(
      tester,
      SizedBox(height: 20, child: FittedBox(child: _words(_grey, size: 40))),
    );
    expect(shrunk.passed, isFalse);
  });

  testWidgets('a tenth of a text may lie on the weak side of a picture', (
    WidgetTester tester,
  ) async {
    for (final (double share, bool enough) in <(double, bool)>[
      (0.05, true),
      (0.2, false),
    ]) {
      final Evaluation result = await _judge(
        tester,
        _across(
          const <Color>[Colors.black, Colors.white],
          stops: <double>[share, share],
          child: _words(Colors.black),
        ),
      );
      expect(result.passed, enough, reason: '$share: ${result.reason}');
    }
  });

  testWidgets('a shadow neither helps a text nor harms it', (
    WidgetTester tester,
  ) async {
    for (final Color color in <Color>[Colors.black, Colors.white]) {
      final Evaluation result = await _judge(
        tester,
        _styled(
          TextStyle(
            color: color,
            shadows: const <Shadow>[Shadow(blurRadius: 4)],
          ),
        ),
      );
      expect(result.passed, color == Colors.black, reason: result.reason);
    }
  });

  testWidgets('a letter between two pixels is not taken for a pale one', (
    WidgetTester tester,
  ) async {
    final Evaluation result = await _judge(
      tester,
      const Padding(
        padding: EdgeInsets.all(10.5),
        child: Text(
          'C',
          style: TextStyle(
            color: Colors.black,
            fontSize: 8,
            height: 1,
            letterSpacing: 0,
          ),
        ),
      ),
    );
    expect(result.passed, isTrue, reason: result.reason);
  });

  testWidgets('judges a field, its hint and words with another label', (
    WidgetTester tester,
  ) async {
    const TextStyle style = TextStyle(color: _pale);
    for (final Widget weak in <Widget>[
      const SelectableText('words', style: style),
      const TextField(
        decoration: InputDecoration(hintText: 'words', hintStyle: style),
      ),
      const Text('words', semanticsLabel: 'heard', style: style),
      const ExcludeSemantics(child: Text('words', style: style)),
      Semantics(
        label: 'heard',
        excludeSemantics: true,
        child: const Text('words', style: style),
      ),
    ]) {
      expect(
        (await _judge(tester, weak)).passed,
        isFalse,
        reason: '${weak.runtimeType}',
      );
    }
  });

  testWidgets('leaves out disabled controls, icons and what is not seen', (
    WidgetTester tester,
  ) async {
    for (final Widget exempt in <Widget>[
      TextButton(onPressed: null, child: _words(_pale)),
      const Icon(Icons.info, color: _pale),
      Opacity(opacity: 0, child: _words(_pale)),
      Offstage(child: _words(_pale)),
      Stack(
        children: <Widget>[
          _words(_pale),
          const Positioned.fill(child: ColoredBox(color: Colors.white)),
        ],
      ),
    ]) {
      final Evaluation result = await _judge(tester, exempt);
      expect(result.passed, isTrue, reason: result.reason);
    }
  });

  testWidgets('a disabled control excuses no other words of its card', (
    WidgetTester tester,
  ) async {
    for (final Widget control in <Widget>[
      const Checkbox(value: false, onChanged: null),
      const Switch(value: false, onChanged: null),
      const TextField(enabled: false),
    ]) {
      final Evaluation result = await _judge(
        tester,
        Card(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[control, _words(_pale)],
          ),
        ),
      );
      expect(result.passed, isFalse, reason: '${control.runtimeType}');
    }
  });

  testWidgets('judges words that a screen reader no longer hears', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    for (final bool excluding in <bool>[false, true]) {
      final Evaluation result = await _judge(
        tester,
        ExcludeSemantics(excluding: excluding, child: _words(_pale)),
      );
      expect(result.passed, isFalse, reason: 'excluding: $excluding');
    }
    semantics.dispose();
  });

  testWidgets('a covered text does not answer for the letters above it', (
    WidgetTester tester,
  ) async {
    final Evaluation result = await _judge(
      tester,
      Stack(
        children: <Widget>[
          _words(Colors.black),
          ColoredBox(color: Colors.white, child: _words(_grey, size: 30)),
        ],
      ),
    );
    expect(result.passed, isTrue, reason: result.reason);
  });

  testWidgets('judges a dialog, not the page behind it', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await _judge(tester, _words(_pale));
    for (final Color color in <Color>[Colors.black, _pale]) {
      showDialog<void>(
        context: tester.element(find.byType(Align).first),
        builder: (_) =>
            Dialog(backgroundColor: Colors.white, child: _words(color)),
      );
      await tester.pumpAndSettle();
      final Evaluation result = await const TextContrastGuideline().evaluate(
        tester,
      );
      expect(result.passed, color == Colors.black, reason: result.reason);
    }
    semantics.dispose();
  });

  testWidgets('judges the page on top, not the one that was never laid out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/top',
        routes: <String, WidgetBuilder>{
          '/': (_) => Material(child: _words(_pale)),
          '/top': (_) => Material(child: _words(Colors.black)),
        },
      ),
    );
    final Evaluation result = await const TextContrastGuideline().evaluate(
      tester,
    );
    expect(result.passed, isTrue, reason: result.reason);
  });

  testWidgets('a file that arrives meanwhile does not disturb it', (
    WidgetTester tester,
  ) async {
    // It comes with the first real time that passes, which is after the page was drawn.
    late final Future<String> file;
    await tester.runAsync(() async => file = Future<String>(() => 'loaded'));
    final Evaluation result = await _judge(
      tester,
      ListView.builder(
        itemBuilder: (_, int index) => index > 0
            ? null
            : Column(
                children: <Widget>[
                  _words(Colors.black),
                  FutureBuilder<String>(
                    future: file,
                    builder: (_, AsyncSnapshot<String> read) =>
                        Text(read.data ?? 'loading'),
                  ),
                ],
              ),
      ),
    );
    expect(result.passed, isTrue, reason: result.reason);
    await tester.pump();
    expect(find.text('loaded'), findsOneWidget);
  });

  testWidgets('draws what waits for the next frame before it judges', (
    WidgetTester tester,
  ) async {
    final ValueNotifier<String> words = ValueNotifier<String>('loading');
    addTearDown(words.dispose);
    await _judge(
      tester,
      LayoutBuilder(
        builder: (_, _) => ValueListenableBuilder<String>(
          valueListenable: words,
          builder: (_, String text, _) =>
              Text(text, style: const TextStyle(color: Colors.black)),
        ),
      ),
    );
    words.value = 'loaded';
    final Evaluation result = await const TextContrastGuideline().evaluate(
      tester,
    );
    expect(find.text('loaded'), findsOneWidget);
    expect(result.passed, isTrue, reason: result.reason);
  });

  testWidgets('leaves the page as it was', (WidgetTester tester) async {
    const Key key = Key('words');
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Text('words', key: key),
      ),
    );
    final RenderParagraph text = tester.renderObject<RenderParagraph>(
      find.text('words'),
    );
    final InlineSpan before = text.text;
    await const TextContrastGuideline().evaluate(tester);
    expect(text.text, same(before));
    expect(text.debugNeedsPaint, isFalse);
  });

  testWidgets('an app is judged by it', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    // A word that Flutter's own check overlooks between two others.
    await _judge(
      tester,
      const Text.rich(
        TextSpan(
          text: 'strong ',
          style: TextStyle(color: Colors.black),
          children: <InlineSpan>[
            TextSpan(
              text: 'weak',
              style: TextStyle(color: _pale),
            ),
          ],
        ),
      ),
    );
    final List<bool> passed = <bool>[
      for (final AccessibilityGuideline guideline in appGuidelines)
        (await guideline.evaluate(tester)).passed,
    ];
    expect(passed.where((bool passed) => !passed), hasLength(1));
    semantics.dispose();
  });
}
