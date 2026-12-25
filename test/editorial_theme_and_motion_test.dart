import 'package:anthology/Decoration/hover_card.dart';
import 'package:anthology/Decoration/section_heading.dart';
import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Theme/editorial_theme.dart';
import 'package:anthology/Widgets/Motion/grow_in.dart';
import 'package:anthology/Widgets/Motion/hover_zoom.dart';
import 'package:anthology/Widgets/Motion/page_entrance.dart';
import 'package:anthology/Widgets/Motion/reveal.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology_test_support/text_contrast.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {bool still = false}) => MaterialApp(
  theme: editorialTheme(Brightness.light, Colors.green, kAppShellFontFamily),
  builder: (BuildContext context, Widget? child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: anthologyMaterialBuilder(context, child),
  ),
  home: Scaffold(body: Center(child: child)),
);

double _opacityOf(WidgetTester tester, Finder child) => tester
    .widget<FadeTransition>(
      find.ancestor(of: child, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

void main() {
  group('editorialTheme', () {
    for (final Brightness brightness in Brightness.values) {
      test('follows the seed and the brightness, ${brightness.name}', () {
        final ThemeData theme = editorialTheme(
          brightness,
          Colors.indigo,
          kAppShellFontFamily,
        );
        final ColorScheme seeded = ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: brightness,
        );
        expect(theme.brightness, brightness);
        expect(theme.colorScheme.primary, seeded.primary);
      });

      testWidgets('an error notice is a tint that reads, ${brightness.name}', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: editorialTheme(
              brightness,
              Colors.greenAccent,
              kAppShellFontFamily,
            ),
            builder: anthologyMaterialBuilder,
            home: Scaffold(
              body: Center(
                child: StatusNotice.error(
                  'camera failed',
                  icon: Icons.error_outline,
                  detail: 'ENODEV',
                ),
              ),
            ),
          ),
        );
        await expectLater(
          tester,
          meetsGuideline(const TextContrastGuideline()),
        );
        final ColorScheme scheme = Theme.of(
          tester.element(find.text('camera failed')),
        ).colorScheme;
        expect(scheme.onErrorContainer, scheme.onSurface);
      });
    }

    // Component styles copied from the text theme get no sizes from Theme.of; a missing size shrank the app bar's title.
    test('component text styles carry their sizes', () {
      final ThemeData theme = editorialTheme(
        Brightness.dark,
        Colors.green,
        kAppShellFontFamily,
      );
      expect(theme.appBarTheme.titleTextStyle?.fontSize, 22);
      final TextStyle? label = theme.navigationBarTheme.labelTextStyle?.resolve(
        <WidgetState>{WidgetState.selected},
      );
      expect(label?.fontSize, 11);
    });

    test('buttons are at least 44 px high', () {
      final ThemeData theme = editorialTheme(
        Brightness.light,
        Colors.green,
        kAppShellFontFamily,
      );
      Size? minimum(ButtonStyle? style) =>
          style?.minimumSize?.resolve(<WidgetState>{});
      expect(minimum(theme.filledButtonTheme.style)?.height, 44);
      expect(minimum(theme.outlinedButtonTheme.style)?.height, 44);
      expect(minimum(theme.elevatedButtonTheme.style)?.height, 44);
    });
  });

  group('Reveal', () {
    testWidgets('fades in after its delay', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          const Reveal(
            delay: Duration(milliseconds: 200),
            child: Text('hello'),
          ),
        ),
      );
      expect(_opacityOf(tester, find.text('hello')), 0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(_opacityOf(tester, find.text('hello')), 0);
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, find.text('hello')), 1);
    });

    testWidgets('is shown at once when the system asks for less motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const Reveal(child: Text('hello')), still: true),
      );
      expect(_opacityOf(tester, find.text('hello')), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('PageEntrance', () {
    testWidgets('plays again each time its ticker comes back on', (
      WidgetTester tester,
    ) async {
      Widget page({required bool shown}) => _host(
        TickerMode(
          enabled: shown,
          child: const PageEntrance(child: Text('page')),
        ),
      );
      await tester.pumpWidget(page(shown: true));
      expect(_opacityOf(tester, find.text('page')), 0);
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, find.text('page')), 1);

      await tester.pumpWidget(page(shown: false));
      await tester.pump();
      expect(_opacityOf(tester, find.text('page')), 1);

      await tester.pumpWidget(page(shown: true));
      expect(_opacityOf(tester, find.text('page')), 0);
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, find.text('page')), 1);
    });

    testWidgets('keeps its child\'s state', (WidgetTester tester) async {
      final GlobalKey<State<StatefulWidget>> key = GlobalKey();
      Widget page({required bool shown}) => _host(
        TickerMode(
          enabled: shown,
          child: PageEntrance(
            child: Checkbox(key: key, value: true, onChanged: null),
          ),
        ),
      );
      await tester.pumpWidget(page(shown: true));
      final State<StatefulWidget> before = key.currentState!;
      await tester.pumpWidget(page(shown: false));
      await tester.pumpWidget(page(shown: true));
      await tester.pumpAndSettle();
      expect(key.currentState, same(before));
    });
  });

  group('GrowIn', () {
    testWidgets('runs from 0 to 1', (WidgetTester tester) async {
      final List<double> seen = <double>[];
      await tester.pumpWidget(
        _host(
          GrowIn(
            builder: (BuildContext context, double t) {
              seen.add(t);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(seen.first, 0);
      expect(seen.last, 1);
    });

    testWidgets('starts at 1 when the system asks for less motion', (
      WidgetTester tester,
    ) async {
      final List<double> seen = <double>[];
      await tester.pumpWidget(
        _host(
          GrowIn(
            builder: (BuildContext context, double t) {
              seen.add(t);
              return const SizedBox();
            },
          ),
          still: true,
        ),
      );
      expect(seen, everyElement(1));
    });
  });

  group('hover', () {
    Future<TestGesture> hover(WidgetTester tester, Finder target) async {
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(target));
      await tester.pumpAndSettle();
      return mouse;
    }

    testWidgets('HoverZoom grows under the mouse and settles back', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const HoverZoom(child: SizedBox(width: 80, height: 80))),
      );
      double scale() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
      expect(scale(), 1);
      final TestGesture mouse = await hover(tester, find.byType(HoverZoom));
      expect(scale(), 1.04);
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(scale(), 1);
    });

    testWidgets('HoverZoom stays still when the system asks for less motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const HoverZoom(child: SizedBox(width: 80, height: 80)),
          still: true,
        ),
      );
      await hover(tester, find.byType(HoverZoom));
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });

    testWidgets('HoverCard takes the primary colour on its edge', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const HoverCard(child: SizedBox(width: 120, height: 60))),
      );
      Color edge() =>
          ((tester
                              .widget<AnimatedContainer>(
                                find.byType(AnimatedContainer),
                              )
                              .decoration!
                          as BoxDecoration)
                      .border!
                  as Border)
              .top
              .color;
      final Color resting = edge();
      await hover(tester, find.byType(HoverCard));
      expect(edge(), isNot(resting));
    });

    testWidgets(
      'a HoverCard with onTap answers a tap, and Enter once focused',
      (WidgetTester tester) async {
        int taps = 0;
        await tester.pumpWidget(
          _host(
            HoverCard(
              onTap: () => taps++,
              child: const SizedBox(width: 120, height: 60),
            ),
          ),
        );
        Color edge() =>
            ((tester
                                .widget<AnimatedContainer>(
                                  find.byType(AnimatedContainer),
                                )
                                .decoration!
                            as BoxDecoration)
                        .border!
                    as Border)
                .top
                .color;
        final Color resting = edge();
        await tester.tap(find.byType(HoverCard));
        expect(taps, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(edge(), isNot(resting));
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(taps, 2);
      },
    );

    testWidgets('a HoverCard without onTap takes no focus', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(const HoverCard(child: SizedBox(width: 120, height: 60))),
      );
      expect(find.byType(InkWell), findsNothing);
    });
  });

  testWidgets('SectionHeading is a heading', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const SectionHeading('From the blog')));
    expect(
      tester.getSemantics(find.text('From the blog')),
      matchesSemantics(label: 'From the blog', isHeader: true),
    );
    semantics.dispose();
  });

  group('SizedAssetImage.decodeWidth', () {
    test('a bounded width alone decodes at the step that covers it', () {
      expect(
        SizedAssetImage.decodeWidth(const BoxConstraints(maxWidth: 300), 2),
        768,
      );
    });

    test('a window resized within a step decodes nothing new', () {
      final Set<int?> widths = <int?>{
        for (double w = 520; w <= 760; w += 7)
          SizedAssetImage.decodeWidth(BoxConstraints(maxWidth: w), 1),
      };
      expect(widths, <int>{768});
      expect(
        SizedAssetImage.decodeWidth(const BoxConstraints(maxWidth: 3000), 2),
        6144,
      );
    });

    test('a box covers pictures up to twice as wide as tall', () {
      expect(
        SizedAssetImage.decodeWidth(
          const BoxConstraints(maxWidth: 320, maxHeight: 200),
          1,
        ),
        512,
      );
      expect(
        SizedAssetImage.decodeWidth(
          const BoxConstraints(maxWidth: 500, maxHeight: 100),
          1,
        ),
        512,
      );
    });

    test('an unbounded box leaves the file\'s size', () {
      expect(SizedAssetImage.decodeWidth(const BoxConstraints(), 3), isNull);
    });
  });
}
