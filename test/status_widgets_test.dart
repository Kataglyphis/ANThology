import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology_test_support/text_contrast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.dark}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      builder: anthologyMaterialBuilder,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  // Every tone, boxed and inline with coloured text, reads in both themes: no fixed colour fails the light one.
  for (final Brightness brightness in Brightness.values) {
    testWidgets('every tone meets the contrast guideline, ${brightness.name}', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: <Widget>[
              for (final StatusTone tone in StatusTone.values) ...<Widget>[
                StatusNotice(
                  tone: tone,
                  icon: Icons.info_outline,
                  lines: <String>['${tone.name} notice text'],
                ),
                StatusLine(
                  tone: tone,
                  icon: Icons.circle,
                  text: '${tone.name} line text',
                  colorText: true,
                ),
              ],
            ],
          ),
          brightness: brightness,
        ),
      );
      await expectLater(tester, meetsGuideline(const TextContrastGuideline()));
    });
  }

  testWidgets('an error is announced, any other notice only when asked', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        Column(
          children: <Widget>[
            StatusNotice.error('camera failed', key: const Key('error')),
            const StatusNotice(
              key: Key('done'),
              tone: StatusTone.success,
              lines: <String>['connected'],
            ),
            const StatusNotice(
              key: Key('live'),
              tone: StatusTone.neutral,
              lines: <String>['listening'],
              live: true,
            ),
          ],
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('error'))),
      matchesSemantics(isLiveRegion: true, label: 'camera failed'),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('done'))),
      matchesSemantics(label: 'connected'),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('live'))),
      matchesSemantics(isLiveRegion: true, label: 'listening'),
    );
    semantics.dispose();
  });

  testWidgets(
    'error and neutral follow the scheme, an extension sets the rest',
    (WidgetTester tester) async {
      const StatusToneColors green = StatusToneColors(
        foreground: Color(0xff00ff00),
        container: Color(0xff003300),
        onContainer: Color(0xffccffcc),
      );
      final ThemeData theme = ThemeData(
        brightness: Brightness.light,
        extensions: <ThemeExtension<dynamic>>[
          StatusColors.fallback(Brightness.light).copyWith(success: green),
        ],
      );
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (BuildContext c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(statusColors(context, StatusTone.success), same(green));
      expect(
        statusColors(context, StatusTone.warning).foreground,
        StatusColors.fallback(Brightness.light).warning.foreground,
      );
      expect(
        statusColors(context, StatusTone.error).container,
        theme.colorScheme.errorContainer,
      );
      expect(
        statusColors(context, StatusTone.neutral).foreground,
        theme.colorScheme.onSurfaceVariant,
      );
    },
  );

  test('the fallback differs by brightness and lerps between sets', () {
    final StatusColors light = StatusColors.fallback(Brightness.light);
    final StatusColors dark = StatusColors.fallback(Brightness.dark);
    expect(light.success.foreground, isNot(dark.success.foreground));
    expect(light.lerp(dark, 1).warning.container, dark.warning.container);
    expect(light.lerp(null, 0.5), same(light));
    expect(light.copyWith().success, same(light.success));
  });

  testWidgets('a line without an icon is its text or child alone', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: <Widget>[
            StatusLine(tone: StatusTone.neutral, text: 'plain'),
            StatusLine(tone: StatusTone.warning, child: Text('child')),
            StatusNotice(tone: StatusTone.neutral, lines: <String>['boxed']),
          ],
        ),
      ),
    );
    expect(find.text('plain'), findsOneWidget);
    expect(find.text('child'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('a notice keeps the technical detail small, below the message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        StatusNotice.error('No camera answers.', detail: 'ENODEV /dev/video0'),
      ),
    );
    final Finder message = find.text('No camera answers.');
    final Finder detail = find.text('ENODEV /dev/video0');
    expect(
      tester.getTopLeft(detail).dy,
      greaterThan(tester.getTopLeft(message).dy),
    );
    expect(tester.widget<Text>(detail).style?.fontSize, 12);
  });
}
