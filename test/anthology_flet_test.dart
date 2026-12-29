import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:anthology/Pages/Home/Widgets/page_bar.dart';
import 'package:anthology/Pages/Home/Widgets/page_rail.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology_flet/anthology_flet.dart';
import 'package:flet/flet.dart';
// ignore: implementation_imports -- Flet exports no core extension, and a page mixes both kinds of controls.
import 'package:flet/src/flet_core_extension.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Records what the controls tell Python instead of sending it.
class _Backend extends FletBackend {
  _Backend()
    : super(
        pageUri: Uri.parse('http://localhost'),
        assetsDir: '',
        extensions: <FletExtension>[Extension(), FletCoreExtension()],
        multiView: false,
      );

  final List<(String, Object?)> events = <(String, Object?)>[];

  @override
  void triggerControlEvent(Control control, String eventName, [dynamic data]) =>
      events.add((eventName, data));
}

/// The control [properties] describe, as Python would send it, in a window of [width] times 900.
Future<_Backend> _pump(
  WidgetTester tester,
  Map<String, Object?> properties, {
  double width = 1440,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final _Backend backend = _Backend();
  final Control control = Control.fromMap(<Object?, Object?>{
    '_i': 1,
    ...properties,
  }, backend);
  await tester.pumpWidget(
    ChangeNotifierProvider<FletBackend>.value(
      value: backend,
      child: MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(body: ControlWidget(control: control)),
      ),
    ),
  );
  await tester.pump();
  return backend;
}

const Map<String, Object?> _shell = <String, Object?>{
  '_c': 'AnthologyShell',
  'title': 'OrchestrANT',
  'docs_url': 'https://example.org/docs',
  'language': 'de',
  'languages': <String>['de', 'en'],
  'links': <String, String>{'GitHub': 'https://www.github.com/Kataglyphis/'},
  'destinations': <Object>[
    <String, Object?>{
      '_c': 'NavigationRailDestination',
      '_i': 2,
      'icon': 65536,
      'label': 'Kamera',
    },
    <String, Object?>{
      '_c': 'NavigationRailDestination',
      '_i': 3,
      'icon': 65537,
      'label': 'Profiling',
    },
  ],
  'content': <String, Object?>{'_c': 'Text', '_i': 4, 'value': 'the page'},
};

void main() {
  testWidgets('the frame marks the first page and shows its content', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _shell);
    expect(find.text('OrchestrANT'), findsOneWidget);
    expect(find.text('the page'), findsOneWidget);
    expect(tester.widget<PageRail>(find.byType(PageRail)).selectedIndex, 0);
    expect(find.text('Dokumentation'), findsOneWidget);
  });

  testWidgets('a page on the rail is told to Python and marked', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(tester, _shell);
    await tester.tap(find.text('Profiling'));
    await tester.pump();
    expect(backend.events, contains(('change', 1)));
  });

  testWidgets('the footer tells Python which legal text to open', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(tester, _shell);
    await tester.tap(find.text('Impressum'));
    expect(backend.events, contains(('legal_page', '/imprint')));
  });

  testWidgets('the brightness button asks for the other one', (
    WidgetTester tester,
  ) async {
    final _Backend bright = await _pump(tester, _shell);
    await tester.tap(find.byTooltip('Helligkeit'));
    expect(bright.events, contains(('brightness_change', false)));
    final _Backend dark = await _pump(
      tester,
      _shell,
      brightness: Brightness.dark,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Helligkeit'));
    expect(dark.events, contains(('brightness_change', true)));
  });

  testWidgets('a language is told by its code', (WidgetTester tester) async {
    final _Backend backend = await _pump(tester, _shell);
    await tester.tap(find.byTooltip('Sprache'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(backend.events, contains(('language_change', 'en')));
  });

  testWidgets('the search opens a page', (WidgetTester tester) async {
    final _Backend backend = await _pump(tester, _shell);
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'profil');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(backend.events, contains(('change', 1)));
    expect(find.byType(CommandPalette), findsOneWidget);
  });

  testWidgets('a narrow window has the pages below and no footer', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(tester, _shell, width: 500);
    await tester.pumpAndSettle();
    expect(find.text('Impressum'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(PageBar),
        matching: find.byType(NavigationDestination).last,
      ),
    );
    expect(backend.events, contains(('change', 1)));
  });

  testWidgets('a single page has no rail, and its buttons in the bar', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(tester, <String, Object?>{
      ..._shell,
      'destinations': (_shell['destinations']! as List<Object>).sublist(1),
    });
    expect(find.byType(PageRail), findsNothing);
    await tester.tap(find.byTooltip('Helligkeit'));
    expect(backend.events, contains(('brightness_change', false)));
  });

  testWidgets('everything in the frame takes the brand', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _shell, brightness: Brightness.dark);
    final BuildContext page = tester.element(find.text('the page'));
    expect(Theme.of(page).scaffoldBackgroundColor, KataglyphisColors.dark.page);
    // ignore: deprecated_member_use -- Markdown still draws with flutter/material and takes the theme from here.
    expect(find.byType(MaterialUiCompatibilityBridge), findsOneWidget);
  });

  testWidgets('a header without modes has no switch, with two it tells them', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const <String, Object?>{
      '_c': 'AnthologyModeHeader',
      'title': 'Kamera',
    });
    expect(find.text('Kamera'), findsOneWidget);
    expect(find.byType(SegmentedButton<int>), findsNothing);
    final _Backend backend = await _pump(tester, <String, Object?>{
      '_c': 'AnthologyModeHeader',
      'title': 'Kamera',
      'modes': _shell['destinations'],
    });
    await tester.tap(find.text('Profiling'));
    expect(backend.events, contains(('change', 1)));
  });

  testWidgets('a status takes its tone by name', (WidgetTester tester) async {
    await _pump(tester, const <String, Object?>{
      '_c': 'AnthologyStatusNotice',
      'tone': 'error',
      'lines': <String>['No camera'],
      'detail': 'device 0',
    });
    final StatusNotice notice = tester.widget(find.byType(StatusNotice));
    expect(notice.tone, StatusTone.error);
    expect(find.text('device 0'), findsOneWidget);
    await _pump(tester, const <String, Object?>{
      '_c': 'AnthologyStatusLine',
      'tone': 'unheard of',
      'text': '2 found',
    });
    final StatusLine line = tester.widget(find.byType(StatusLine));
    expect(line.tone, StatusTone.neutral);
  });

  testWidgets('figures, a chart and the tiles stand in a page column', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const <String, Object?>{
      '_c': 'AnthologyShell',
      'content': <String, Object?>{
        '_c': 'AnthologyPageColumn',
        '_i': 10,
        'controls': <Object>[
          <String, Object?>{
            '_c': 'AnthologyFigureTiles',
            '_i': 11,
            'figures': <List<String>>[
              <String>['Camera', '30 FPS'],
              <String>['CPU', '48 %'],
              <String>['RAM', '2 GB'],
            ],
          },
          <String, Object?>{
            '_c': 'AnthologyTitledCard',
            '_i': 12,
            'title': 'Time',
            'content': <String, Object?>{
              '_c': 'AnthologyLineChart',
              '_i': 13,
              'unit': 'ms',
              'seconds': 10,
              'series': <Object>[
                <Object>[
                  'Detection',
                  <Object>[
                    <num>[0, 20],
                    <num>[10, 41.5],
                  ],
                ],
              ],
            },
          },
          <String, Object?>{
            '_c': 'AnthologyDetailsTile',
            '_i': 14,
            'title': 'Technical details',
            'controls': <Object>[
              <String, Object?>{'_c': 'Text', '_i': 15, 'value': 'still'},
            ],
          },
        ],
      },
    });
    expect(find.text('30 FPS'), findsOneWidget);
    expect(find.text('41.5 ms'), findsOneWidget, reason: 'the highest value');
    expect(find.text('still'), findsNothing);
    await tester.ensureVisible(find.text('Technical details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Technical details'));
    await tester.pumpAndSettle();
    expect(find.text('still'), findsOneWidget);
  });

  testWidgets('a stage holds the picture and its line inside the window', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const <String, Object?>{
      '_c': 'AnthologyStageCard',
      'content': <String, Object?>{'_c': 'Container', '_i': 20, 'expand': true},
      'status': <String, Object?>{
        '_c': 'AnthologyStatusLine',
        '_i': 21,
        'text': '2 found',
      },
    });
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Card)).height, 600);
    expect(find.text('2 found'), findsOneWidget);
  });

  test(
    'the client lists the licence of the fonts the package brings',
    () async {
      LicenseRegistry.reset();
      resetAnthologyLicenseRegistration();
      addTearDown(() {
        LicenseRegistry.reset();
        resetAnthologyLicenseRegistration();
      });
      Extension().ensureInitialized();
      final LicenseEntry roboto = await LicenseRegistry.licenses
          .firstWhere((LicenseEntry entry) => entry.packages.contains('Roboto'))
          .timeout(const Duration(seconds: 10));
      expect(roboto.paragraphs.first.text, contains('Apache License'));
    },
    testOn: 'vm',
  );

  testWidgets('a control of another package is left to that one', (
    WidgetTester tester,
  ) async {
    final Control other = Control.fromMap(<Object?, Object?>{
      '_c': 'Text',
      '_i': 1,
    }, _Backend());
    expect(Extension().createWidget(null, other), isNull);
  });
}
