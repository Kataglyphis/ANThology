import 'dart:convert';

import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:anthology/Pages/Home/Widgets/page_bar.dart';
import 'package:anthology/Pages/Home/Widgets/page_rail.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:anthology/Widgets/Chat/agent_run_view.dart';
import 'package:anthology/Widgets/Chat/chat_panel.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/Detection/detection_overlay.dart';
import 'package:anthology/Widgets/Detection/detection_stage.dart';
import 'package:anthology/Widgets/Device/board_panel.dart';
import 'package:anthology/Widgets/Figures/value_bars.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/Widgets/skill_chip.dart';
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

/// [control] as the shell's page, whose words and theme the bigger controls need.
Map<String, Object?> _page(Map<String, Object?> control) => <String, Object?>{
  ..._shell,
  'content': <String, Object?>{
    '_c': 'AnthologyPageColumn',
    '_i': 10,
    'controls': <Object>[
      <String, Object?>{'_i': 11, ...control},
    ],
  },
};

/// What Python changed on the control with [id], as the client applies it.
Future<void> _change(
  WidgetTester tester,
  _Backend backend,
  int id,
  Map<String, Object?> properties,
) async {
  tester
      .widgetList<ControlWidget>(find.byType(ControlWidget))
      .map((ControlWidget widget) => widget.control)
      .firstWhere((Control control) => control.id == id)
      .update(properties, shouldNotify: true);
  await tester.pump();
  await tester.pump();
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

/// A picture of one pixel, as Python would send a photo.
final Uint8List _onePixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// What Flet's LayoutControl reads of each control to place, turn or enlarge it.
const Set<String> _fletsOwn = <String>{
  'align',
  'aspect_ratio',
  'badge',
  'bottom',
  'expand',
  'flip',
  'height',
  'left',
  'margin',
  'offset',
  'opacity',
  'right',
  'rotate',
  'scale',
  'tooltip',
  'top',
  'width',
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

  testWidgets('bars take their names, notes and unit from Python', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _page(const <String, Object?>{
        '_c': 'AnthologyValueBars',
        'unit': 'ms',
        'sequence': true,
        'bars': <Object>[
          <Object?>['Aufnahme', 2.5, '20 %', 'reading the camera'],
          <Object?>['Erkennung', 10, null, 'the model'],
        ],
      }),
    );
    final ValueBars bars = tester.widget(find.byType(ValueBars));
    expect(bars.sequence, isTrue);
    expect(bars.bars.last.note, isNull);
    expect(find.text('2,5 ms'), findsOneWidget);
    expect(find.text('20 %'), findsOneWidget);
  });

  testWidgets('the value of a full bar does not magnify the bars', (
    WidgetTester tester,
  ) async {
    Future<Size> drawn(Map<String, Object?> more) async {
      await _pump(
        tester,
        _page(<String, Object?>{
          '_c': 'AnthologyValueBars',
          'bars': <Object>[
            <Object?>['CPU', 50, null, 'half'],
          ],
          ...more,
        }),
      );
      return tester.getRect(find.byType(ValueBars)).size;
    }

    final Size plain = await drawn(const <String, Object?>{});
    expect(await drawn(const <String, Object?>{'full_at': 100}), plain);
    expect(tester.widget<ValueBars>(find.byType(ValueBars)).scale, 100);
  });

  test('no control reads a property that Flet itself applies to every one', () {
    final Set<String> read = <String>{
      for (final FileSystemEntity file in Directory(
        'packages/anthology_flet/lib/src',
      ).listSync())
        for (final RegExpMatch match in RegExp(
          r"control\.get\w*(?:<[^(]*>)?\(\s*'(\w+)'",
        ).allMatches(File(file.path).readAsStringSync()))
          match[1]!,
    };
    expect(read, contains('full_at'));
    expect(read.intersection(_fletsOwn), isEmpty);
  }, testOn: 'vm');

  testWidgets('a live picture carries the boxes Python tells', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(
      tester,
      _page(const <String, Object?>{
        '_c': 'AnthologyDetectionFrame',
        'content': <String, Object?>{'_c': 'Text', '_i': 12, 'value': 'live'},
      }),
    );
    DetectionOverlay overlay() => tester.widget(find.byType(DetectionOverlay));
    expect(find.text('live'), findsOneWidget);
    expect(overlay().frame.boxes, isEmpty);
    await _change(tester, backend, 11, <String, Object?>{
      'size': <num>[1280, 720],
      'boxes': <Object>[
        <Object>[10, 20.5, 110, 220, 'cat', 0.87],
      ],
    });
    expect(overlay().frame.source, const Size(1280, 720));
    expect(
      overlay().frame.boxes.single.rect,
      const Rect.fromLTRB(10, 20.5, 110, 220),
    );
    expect(overlay().frame.boxes.single.score, 0.87);
  });

  testWidgets('the photo page tells what was asked and shows what was found', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(
      tester,
      _page(const <String, Object?>{
        '_c': 'AnthologyDetectionStage',
        'hint': 'It stays here.',
        'pick_label': 'Bild wählen',
        'on_camera': true,
      }),
    );
    await tester.tap(find.text('Bild wählen'));
    await tester.tap(find.text('Beispiel ausprobieren'));
    await tester.tap(find.text('Auf meiner Kamera erkennen'));
    expect(backend.events, <(String, Object?)>[
      ('pick', null),
      ('example', null),
      ('camera', null),
    ]);
    await _change(tester, backend, 11, <String, Object?>{
      'busy': true,
      'pending': _onePixel,
    });
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Bild wählen'));
    expect(backend.events, hasLength(3), reason: 'one picture at a time');
    await _change(tester, backend, 11, <String, Object?>{
      'busy': false,
      'pending': null,
      'image': _onePixel,
      'size': <num>[640, 480],
      'boxes': <Object>[
        <Object>[10, 20, 110, 220, 'cat', 0.87],
      ],
      'line': '1 gefunden in 25 ms',
    });
    expect(find.byType(DetectionView), findsOneWidget);
    expect(find.text('Katze 87 %'), findsOneWidget);
    expect(find.text('1 gefunden in 25 ms'), findsOneWidget);
    await _change(tester, backend, 11, <String, Object?>{'on_camera': false});
    expect(find.text('Auf meiner Kamera erkennen'), findsNothing);
    expect(find.text('Bild wählen'), findsOneWidget);
  });

  testWidgets('the board panel shows the state and tells every wish', (
    WidgetTester tester,
  ) async {
    final _Backend backend = await _pump(
      tester,
      _page(const <String, Object?>{
        '_c': 'AnthologyBoardPanel',
        'unavailable': 'Ohne Brücke',
      }),
    );
    expect(find.text('Ohne Brücke'), findsOneWidget);
    await _change(tester, backend, 11, <String, Object?>{
      'unavailable': null,
      'ports': <Object>[
        <String, Object?>{'path': '/dev/ttyACM0', 'espressif': true},
      ],
      'chosen': '/dev/ttyACM0',
      'connected': true,
      'uptime_ms': 61000,
      'camera': <int>[2, 874],
    });
    final BoardState board = tester
        .widget<BoardPanel>(find.byType(BoardPanel))
        .board;
    expect(board.ports.single.espressif, isTrue);
    expect(board.camera, (hits: 2, permille: 874));
    expect(find.text('1m 1s'), findsOneWidget);
    for (final String button in <String>['Ping', 'Impuls 0,5 s', 'Trennen']) {
      await tester.ensureVisible(find.text(button));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
    }
    expect(backend.events[0], ('ping', null));
    expect(backend.events[1].$1, 'led');
    expect(backend.events[1].$2, <int>[0, 0, 255, 500]);
    expect(backend.events[2], ('disconnect', null));
  });

  testWidgets('a conversation shows its start, then what was said', (
    WidgetTester tester,
  ) async {
    final Map<String, Object?> chat = _page(const <String, Object?>{
      '_c': 'AnthologyChatPanel',
      'start': <String, Object?>{'_c': 'Text', '_i': 12, 'value': 'Ask away'},
    });
    final _Backend backend = await _pump(tester, chat);
    expect(find.text('Ask away'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' Which capital? ');
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(ChatInput),
        matching: find.byIcon(Icons.arrow_upward),
      ),
    );
    expect(backend.events, contains(('send', 'Which capital?')));

    await _change(tester, backend, 11, <String, Object?>{
      'busy': true,
      'messages': <Object>[
        <String, Object?>{'role': 'user', 'text': 'Which capital?'},
        <String, Object?>{
          'role': 'assistant',
          'text': 'Paris',
          'streaming': true,
        },
      ],
    });
    expect(find.text('Ask away'), findsNothing);
    expect(find.text('Which capital?'), findsOneWidget);
    final ChatPanel panel = tester.widget(find.byType(ChatPanel));
    expect(panel.messages.last.streaming, isTrue);
    panel.onStop!();
    expect(backend.events, contains(('stop', null)));
  });

  testWidgets('a finished answer carries its figures, a closed field why', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      _page(<String, Object?>{
        '_c': 'AnthologyChatPanel',
        'closed': 'Load a model first',
        'messages': <Object>[
          <String, Object?>{
            'role': 'assistant',
            'text': 'Paris',
            'thinking': 'France, so',
            'figures': <String, Object?>{
              'completion_tokens': 8,
              'time_to_first_token_ms': 21.4,
              'decode_tokens_per_second': 60,
              'finish_reason': 'length',
              'thinking_chars': 10,
            },
          },
          <String, Object?>{'role': 'unheard of', 'text': 'still shown'},
        ],
      }),
    );
    final ChatPanel panel = tester.widget(find.byType(ChatPanel));
    final ChatFigures figures = panel.messages.first.figures!;
    expect(figures.completionTokens, 8);
    expect(figures.timeToFirstTokenMs, 21.4);
    expect(figures.decodeTokensPerSecond, 60);
    expect(figures.finish, ChatFinish.length);
    expect(figures.thinkingChars, 10);
    expect(panel.messages.first.thinking, 'France, so');
    expect(panel.messages.last.role, ChatRole.assistant);
    expect(panel.messages.last.figures, isNull);
    expect(find.text('Load a model first'), findsOneWidget);
  });

  testWidgets("an agent's run grows event by event and asks before it acts", (
    WidgetTester tester,
  ) async {
    final List<String> events = <String>[
      jsonEncode(<String, Object?>{
        'kind': 'step',
        'index': 0,
        'budget_left': <String, int>{'steps': 8, 'tokens': 256, 'millis': 9000},
      }),
      jsonEncode(<String, Object?>{
        'kind': 'tool_call',
        'call_id': 'c1',
        'name': 'clear_detection_history',
        'arguments_json': '{}',
        'needs_approval': true,
      }),
    ];
    final _Backend backend = await _pump(
      tester,
      _page(const <String, Object?>{
        '_c': 'AnthologyAgentPanel',
        'start': <String, Object?>{'_c': 'Text', '_i': 12, 'value': 'Ask it'},
      }),
    );
    expect(find.text('Ask it'), findsOneWidget);
    expect(find.byType(AgentRunView), findsNothing);

    await _change(tester, backend, 11, <String, Object?>{
      'run': 1,
      'busy': true,
      'question': 'Forget the cats',
      'answered_by': 'Answered by Qwen3',
      'events': events,
    });
    expect(find.text('Ask it'), findsNothing);
    expect(find.text('Forget the cats'), findsOneWidget);
    expect(find.text('Answered by Qwen3'), findsOneWidget);
    expect(find.text('clear_detection_history'), findsOneWidget);
    expect(find.text('Erlauben'), findsNothing);

    await _change(tester, backend, 11, <String, Object?>{
      'events': <String>[
        ...events,
        jsonEncode(<String, Object?>{
          'kind': 'approval_needed',
          'call_id': 'c1',
        }),
      ],
    });
    expect(
      find.text('clear_detection_history'),
      findsOneWidget,
      reason: 'an event is told once',
    );
    final AgentStepList steps = tester.widget(find.byType(AgentStepList));
    steps.onApprove!('c1');
    steps.onDeny!('c1');
    expect(backend.events, contains(('approve', 'c1')));
    expect(backend.events, contains(('deny', 'c1')));

    await _change(tester, backend, 11, <String, Object?>{
      'run': 2,
      'question': 'What now?',
      'events': const <String>[],
    });
    expect(find.text('What now?'), findsOneWidget);
    expect(find.text('clear_detection_history'), findsNothing);
  });

  for (final (double width, bool beside) in const <(double, bool)>[
    (1440, true),
    (500, false),
  ]) {
    testWidgets(
      'the owner stands ${beside ? 'beside' : 'above'} the skills at $width px',
      (WidgetTester tester) async {
        await _pump(
          tester,
          _page(<String, Object?>{
            '_c': 'AnthologyAboutMe',
            'photo': _onePixel,
            'profile': jsonEncode(<String, Object?>{
              'firstName': 'Ada',
              'lastName': 'Lovelace',
              'businessEmail': 'ada@example.org',
              'quotation': 'That brain of mine',
              'photo': 'profile/photo.jpg',
              'skills': <String, String>{
                'de': 'profile/skills/de.json',
                'en': 'profile/skills/en.json',
              },
              'links': <String, String>{'GitHub': 'https://example.org/ada'},
            }),
            'skills': jsonEncode(<String, Object?>{
              'Sprachen': <String>['Python', 'Whitespace'],
            }),
            'links': <Object>[
              <String, Object?>{'_c': 'Text', '_i': 12, 'value': 'My blog'},
            ],
            'controls': <Object>[
              <String, Object?>{'_c': 'Text', '_i': 13, 'value': 'Version 1'},
            ],
          }),
          width: width,
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Ada Lovelace'), findsOneWidget);
        expect(find.text('ada@example.org'), findsOneWidget);
        expect(find.text('My blog'), findsOneWidget);
        expect(find.text('Sprachen'), findsOneWidget);
        final Map<String, List<SkillProject>> chips =
            <String, List<SkillProject>>{
              for (final SkillChip chip in tester.widgetList<SkillChip>(
                find.byType(SkillChip),
              ))
                chip.skill: chip.projects,
            };
        expect(chips['Python'], isNotEmpty);
        expect(chips['Whitespace'], isEmpty);
        final double person = tester.getTopLeft(find.text('Ada Lovelace')).dx;
        final double version = tester.getTopLeft(find.text('Version 1')).dx;
        expect(version > person + 100, beside);
      },
    );
  }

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
