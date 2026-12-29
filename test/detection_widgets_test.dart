import 'dart:convert';
import 'dart:typed_data';

import 'package:anthology/Widgets/Detection/class_names.dart';
import 'package:anthology/Widgets/Detection/detection_frame.dart';
import 'package:anthology/Widgets/Detection/detection_overlay.dart';
import 'package:anthology/Widgets/Detection/detection_stage.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  builder: anthologyMaterialBuilder,
  localizationsDelegates: anthologyLocalizationsDelegates,
  supportedLocales: AnthologyLocalizations.supportedLocales,
  home: Scaffold(
    body: SingleChildScrollView(child: Center(child: child)),
  ),
);

OverlayBox _box(String label, {double score = 0.9}) => OverlayBox(
  rect: const Rect.fromLTRB(10, 20, 110, 220),
  label: label,
  score: score,
);

/// A picture of one pixel.
final Uint8List _onePixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  test('a class has its German name on a German page only', () {
    expect(className('cat', 'de'), 'Katze');
    expect(className('toothbrush', 'de'), 'Zahnbürste');
    expect(className('cat', 'fr'), 'chat');
    expect(className('fire hydrant', 'fr'), "bouche d'incendie");
    expect(className('cat', 'en'), 'cat');
    expect(className('unicorn', 'de'), 'unicorn');
  });

  testWidgets('the frame lays the overlay over the picture at its aspect', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 400,
          child: DetectionFrame(
            aspectRatio: DetectionFrame.aspectOf(640, 480),
            picture: const ColoredBox(color: Colors.black),
            overlay: DetectionOverlay(
              frame: OverlayFrame(
                source: const Size(640, 480),
                boxes: <OverlayBox>[_box('cat')],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(DetectionFrame)), const Size(400, 300));
    expect(find.byKey(const Key('detection-boxes')), findsOneWidget);
    expect(DetectionFrame.aspectOf(0, 480), 4 / 3);
  });

  testWidgets('a screen reader hears what the overlay found', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final OverlayFrame frame = OverlayFrame(
      source: const Size(640, 480),
      boxes: <OverlayBox>[_box('cat'), _box('person'), _box('person')],
    );
    final ValueNotifier<OverlayFrame> live = ValueNotifier<OverlayFrame>(frame);
    addTearDown(live.dispose);
    await tester.pumpWidget(
      _host(
        SizedBox.square(
          dimension: 200,
          child: LiveDetectionOverlay(frame: live),
        ),
      ),
    );
    expect(find.bySemanticsLabel('3 found: person ×2, cat'), findsOneWidget);

    live.value = const OverlayFrame.empty(Size(640, 480));
    await tester.pump();
    expect(find.bySemanticsLabel('Nothing found'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        SizedBox.square(dimension: 200, child: DetectionOverlay(frame: frame)),
        locale: const Locale('de'),
      ),
    );
    expect(
      find.bySemanticsLabel('3 gefunden: Person ×2, Katze'),
      findsOneWidget,
    );

    // Without the package's strings, as in a bare host, the overlay still paints and stays silent.
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DetectionOverlay(frame: frame),
      ),
    );
    expect(find.byKey(const Key('detection-boxes')), findsOneWidget);
    semantics.dispose();
  });

  test('two names at one corner stand one under the other', () {
    const Size tag = Size(60, 16), view = Size(200, 200);
    const Rect box = Rect.fromLTRB(20, 40, 180, 190);
    Rect place(Rect rect, List<Rect> taken) =>
        DetectionOverlayPainter.placeTag(rect, tag, view, taken);
    final Rect first = place(box, const <Rect>[]);
    expect(first, const Rect.fromLTWH(20, 24, 60, 16), reason: 'on its edge');
    final Rect second = place(box.shift(const Offset(4, 2)), <Rect>[first]);
    expect(second.top, first.bottom);
    expect(place(box, <Rect>[second, first]).top, second.bottom);
    expect(
      place(const Rect.fromLTRB(190, 0, 200, 50), const <Rect>[]),
      const Rect.fromLTWH(140, 0, 60, 16),
      reason: 'inside the picture',
    );
  });

  testWidgets('the photo stage goes from the hint to the found objects', (
    WidgetTester tester,
  ) async {
    final List<String> asked = <String>[];
    Widget stage({
      Uint8List? pending,
      DetectedImage? shown,
      bool busy = false,
    }) => _host(
      SizedBox(
        width: 900,
        child: DetectionStage(
          hint: 'It stays on this device.',
          pickLabel: 'Bild wählen',
          onPick: busy ? null : () => asked.add('pick'),
          onExample: busy ? null : () => asked.add('example'),
          onCamera: () => asked.add('camera'),
          pending: pending,
          shown: shown,
        ),
      ),
      locale: const Locale('de'),
    );
    await tester.pumpWidget(stage());
    expect(find.text('It stays on this device.'), findsOneWidget);
    for (final String key in <String>['pick', 'example', 'camera']) {
      await tester.tap(find.byKey(Key('detection-$key')));
    }
    expect(asked, <String>['pick', 'example', 'camera']);

    await tester.pumpWidget(stage(pending: _onePixel, busy: true));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(DetectionView), findsNothing);

    await tester.pumpWidget(
      stage(
        shown: (
          image: _onePixel,
          found: OverlayFrame(
            source: const Size(640, 480),
            boxes: <OverlayBox>[_box('cat', score: 0.874)],
          ),
          line: '1 gefunden',
        ),
      ),
    );
    expect(find.byType(DetectionView), findsOneWidget);
    expect(find.text('1 gefunden'), findsOneWidget);
    expect(find.text('Katze 87 %'), findsOneWidget);
  });

  testWidgets('a stage without a live page offers none', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const DetectionStage(
          hint: '',
          pickLabel: 'Pick an image',
          onPick: null,
          onExample: null,
        ),
      ),
    );
    expect(find.byKey(const Key('detection-camera')), findsNothing);
  });
}
