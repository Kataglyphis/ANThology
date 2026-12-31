import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:anthology/Media/Film/film_player.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology/Widgets/Chat/agent_run_view.dart';
import 'package:anthology/Widgets/Chat/chat_panel.dart';
import 'package:anthology/Widgets/page_stage.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

import 'support/url_launches.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: anthologyLocalizationsDelegates,
  builder: anthologyMaterialBuilder,
  supportedLocales: AnthologyLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

const _figures = ChatFigures(
  completionTokens: 8,
  timeToFirstTokenMs: 41.6,
  decodeTokensPerSecond: 197.24,
  finish: ChatFinish.stop,
);

void main() {
  testWidgets('answers render as Markdown and questions as plain text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ChatMessageList(
          messages: [
            ChatEntry(role: ChatRole.system, text: 'hidden system prompt'),
            ChatEntry(role: ChatRole.user, text: 'What is **bold**?'),
            ChatEntry(
              role: ChatRole.assistant,
              text: 'It is **this**.',
              figures: _figures,
            ),
          ],
        ),
      ),
    );
    expect(find.text('hidden system prompt'), findsNothing);
    expect(find.text('What is **bold**?'), findsOneWidget);
    expect(
      find.textContaining('**this**', findRichText: true),
      findsNothing,
      reason: 'the Markdown is rendered, not shown',
    );
    expect(
      find.textContaining('It is this.', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('8 tokens · 42 ms to the first · 197.2 tokens/s'),
      findsOneWidget,
    );
  });

  testWidgets('a link has no space after it, and ends where it ends', (
    tester,
  ) async {
    final List<String> opened = <String>[];
    await tester.pumpWidget(
      _app(
        ChatBubble(
          entry: ChatEntry(
            role: ChatRole.assistant,
            text: 'By March [1](#one), or ${'much ' * 40}later [2](#two)',
          ),
          onLink: opened.add,
        ),
      ),
    );
    final Finder words = find.textContaining('later', findRichText: true);
    expect(
      tester.widget<RichText>(words).text.toPlainText(),
      allOf(startsWith('By March 1, or'), endsWith('later 2')),
    );
    await tester.tapOnText(find.textRange.ofSubstring('2'));
    expect(opened, <String>['#two']);
    // The last line is short: beside its end there is no link.
    await tester.tapAt(tester.getBottomRight(words) - const Offset(8, 8));
    expect(opened, <String>['#two']);
  });

  testWidgets('a German and a French page write the rate with a comma', (
    tester,
  ) async {
    for (final String language in const <String>['de', 'fr']) {
      await tester.pumpWidget(
        _app(
          const ChatFiguresLine(figures: _figures),
          locale: Locale(language),
        ),
      );
      expect(find.textContaining('197,2 '), findsOneWidget, reason: language);
    }
  });

  // Capitals too: Image.asset fetches an address with a scheme on the web.
  const pictures =
      'A ![cat](https://example.invalid/cat.png?q=secret) '
      'B ![](HTTPS://example.invalid/dog.png) '
      'C ![logo](assets/images/logo.png) '
      'D ![film](https://example.invalid/s.png "film:https://example.invalid/f.mp4") '
      'E <img src="https://example.invalid/tag.png">';
  final written = <String, Widget>{
    'an answer': const ChatBubble(
      entry: ChatEntry(role: ChatRole.assistant, text: pictures),
    ),
    "an agent's step": AgentStepTile(
      step: AgentStepView(index: 0)..text.write(pictures),
    ),
  };
  for (final MapEntry(key: name, value: shown) in written.entries) {
    testWidgets(
      '$name shows the address of a picture and opens it only on a tap',
      (tester) async {
        final opened = recordUrlLaunches(tester);
        await tester.pumpWidget(_app(SingleChildScrollView(child: shown)));
        await tester.pumpAndSettle();
        expect(find.byType(Image), findsNothing);
        expect(find.byType(FilmPlayer), findsNothing);
        expect(opened, isEmpty);
        await tester.tapOnText(
          find.textRange.ofSubstring(
            'cat (https://example.invalid/cat.png?q=secret)',
          ),
        );
        await tester.tapOnText(
          find.textRange.ofSubstring('logo (assets/images/logo.png)'),
        );
        await tester.pump();
        expect(opened, ['https://example.invalid/cat.png?q=secret']);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a picture inside a link opens on a tap, and nothing before', (
    tester,
  ) async {
    final opened = recordUrlLaunches(tester);
    await tester.pumpWidget(
      _app(
        const ChatBubble(
          entry: ChatEntry(
            role: ChatRole.assistant,
            text:
                'x [![cat](https://example.invalid/c.png)](https://example.invalid/page) y',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsNothing);
    expect(opened, isEmpty);
    await tester.tapOnText(
      find.textRange.ofSubstring('cat (https://example.invalid/c.png)'),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(opened, ['https://example.invalid/page']);
  });

  testWidgets('a link goes to the caller that wants it, not outside', (
    tester,
  ) async {
    final opened = recordUrlLaunches(tester);
    final taken = <String>[];
    await tester.pumpWidget(
      _app(
        ChatBubble(
          entry: const ChatEntry(
            role: ChatRole.assistant,
            text: r'It ends in May [\[1\]](#source-1).',
          ),
          onLink: taken.add,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('[1]'));
    await tester.pump();
    expect(taken, ['#source-1']);
    expect(opened, isEmpty);
  });

  testWidgets('a footer stands under the text of its message', (tester) async {
    await tester.pumpWidget(
      _app(
        const ChatBubble(
          entry: ChatEntry(
            role: ChatRole.assistant,
            text: 'The answer.',
            figures: _figures,
          ),
          footer: Text('The sources'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('The sources')).dy,
      greaterThan(
        tester
            .getBottomLeft(
              find.textContaining('The answer.', findRichText: true),
            )
            .dy,
      ),
    );
  });

  testWidgets('a streaming answer shows progress and no figures yet', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ChatMessageList(
          messages: [
            ChatEntry(
              role: ChatRole.assistant,
              text: 'The capital',
              streaming: true,
            ),
          ],
        ),
      ),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.textContaining('tokens/s'), findsNothing);
  });

  testWidgets('a stopped or cut-off answer says so, in the app locale', (
    tester,
  ) async {
    final stopped = ChatFigures(
      completionTokens: 1,
      timeToFirstTokenMs: 1,
      decodeTokensPerSecond: 0,
      finish: ChatFinish.cancelled,
    );
    await tester.pumpWidget(
      _app(
        ChatMessageList(
          messages: [
            ChatEntry(role: ChatRole.assistant, text: 'a', figures: stopped),
            const ChatEntry(
              role: ChatRole.assistant,
              text: 'b',
              figures: ChatFigures(
                completionTokens: 2,
                timeToFirstTokenMs: 1,
                decodeTokensPerSecond: 1,
                finish: ChatFinish.length,
              ),
            ),
          ],
        ),
        locale: const Locale('de'),
      ),
    );
    expect(find.textContaining('Abgebrochen'), findsOneWidget);
    expect(find.textContaining('Am Token-Limit abgeschnitten'), findsOneWidget);
  });

  testWidgets('the thinking is counted, and its text opens on request', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ChatMessageList(
          messages: [
            ChatEntry(
              role: ChatRole.assistant,
              text: 'Paris.',
              thinking: 'The capital of France is Paris.',
              figures: ChatFigures(
                completionTokens: 9,
                timeToFirstTokenMs: 1,
                decodeTokensPerSecond: 1,
                finish: ChatFinish.stop,
                thinkingChars: 31,
              ),
            ),
          ],
        ),
      ),
    );
    expect(find.textContaining('31 characters of thinking'), findsOneWidget);
    expect(find.text('The capital of France is Paris.'), findsNothing);
    await tester.tap(find.text("The model's thinking"));
    await tester.pumpAndSettle();
    expect(find.text('The capital of France is Paris.'), findsOneWidget);
  });

  testWidgets(
    'an answer without thinking shows neither the count nor the view',
    (tester) async {
      await tester.pumpWidget(
        _app(
          const ChatMessageList(
            messages: [
              ChatEntry(role: ChatRole.assistant, text: 'a', figures: _figures),
            ],
          ),
        ),
      );
      expect(find.textContaining('of thinking'), findsNothing);
      expect(find.byKey(const Key('chat-thinking')), findsNothing);
    },
  );

  testWidgets('send passes the trimmed text once and clears the field', (
    tester,
  ) async {
    final sent = <String>[];
    await tester.pumpWidget(_app(ChatInput(onSend: sent.add)));
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
      reason: 'nothing to send yet',
    );
    await tester.enterText(find.byType(TextField), '  Hallo  ');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(sent, ['Hallo']);
    expect(find.text('  Hallo  '), findsNothing);
  });

  testWidgets('Enter sends and Shift+Enter does not', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(_app(ChatInput(onSend: sent.add)));
    await tester.enterText(find.byType(TextField), 'first');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(sent, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(sent, ['first']);
  });

  testWidgets('while busy the button stops and sending waits', (tester) async {
    final sent = <String>[];
    var stops = 0;
    await tester.pumpWidget(
      _app(ChatInput(onSend: sent.add, onStop: () => stops++, busy: true)),
    );
    await tester.enterText(find.byType(TextField), 'next');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.tap(find.byTooltip('Stop'));
    expect(sent, isEmpty);
    expect(stops, 1);
  });

  testWidgets('the panel follows the end of a growing conversation', (
    tester,
  ) async {
    List<ChatEntry> turns(int n) => [
      for (var i = 0; i < n; i++)
        ChatEntry(
          role: i.isEven ? ChatRole.user : ChatRole.assistant,
          text: 'message $i\n\nline two',
        ),
    ];
    await tester.pumpWidget(
      _app(ChatPanel(messages: turns(2), onSend: (_) {})),
    );
    await tester.pumpWidget(
      _app(ChatPanel(messages: turns(40), onSend: (_) {})),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('message 39', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the start fills an empty conversation until its first message', (
    tester,
  ) async {
    Widget panel(List<ChatEntry> messages) => _app(
      ChatPanel(
        messages: messages,
        onSend: (_) {},
        start: const Text('Load a model'),
      ),
    );
    const system = ChatEntry(role: ChatRole.system, text: 'prompt');
    await tester.pumpWidget(panel(const [system]));
    expect(find.text('Load a model'), findsOneWidget);
    await tester.pumpWidget(
      panel(const [system, ChatEntry(role: ChatRole.user, text: 'Hello')]),
    );
    expect(find.text('Load a model'), findsNothing);
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('a long message in a low card stays above its lower edge', (
    tester,
  ) async {
    final ChatDraft draft = ChatDraft();
    addTearDown(draft.dispose);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final double scale in const <double>[1, 1.3, 2]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              height: 240,
              child: ChatFrame(
                onSend: (_) {},
                extras: ChatInputExtras(
                  draft: draft,
                  note: const SizedBox(height: 60),
                ),
                child: const SizedBox(),
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'line\n' * 9);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'text x$scale');
      final double edge = tester.getRect(find.byType(ChatFrame)).bottom;
      expect(tester.getRect(find.byType(TextField)).bottom, edge - 8);
      expect(
        tester.getRect(find.byTooltip('Send')).bottom,
        lessThanOrEqualTo(edge - 8),
      );
    }
  });

  testWidgets('a long note in a low card scrolls and leaves the field a line', (
    tester,
  ) async {
    final ChatDraft draft = ChatDraft();
    addTearDown(draft.dispose);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final double scale in const <double>[1, 1.3, 2]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      final List<String> pressed = <String>[];
      await tester.pumpWidget(
        _app(
          Center(
            child: SizedBox(
              height: PageStage.least,
              child: ChatFrame(
                onSend: (_) {},
                extras: ChatInputExtras(
                  draft: draft,
                  note: Column(
                    children: <Widget>[
                      Text('It takes one download first. ' * 20),
                      TextButton(
                        onPressed: () => pressed.add('download'),
                        child: const Text('Download'),
                      ),
                    ],
                  ),
                ),
                child: const SizedBox(),
              ),
            ),
          ),
        ),
      );
      final Rect card = tester.getRect(find.byType(ChatFrame));
      for (final int lines in const <int>[0, 9]) {
        await tester.enterText(find.byType(TextField), 'line\n' * lines);
        await tester.pump();
        final String here = '$lines lines, text x$scale';
        expect(tester.takeException(), isNull, reason: here);
        final Rect field = tester.getRect(find.byType(TextField));
        expect(field.bottom, card.bottom - 8, reason: here);
        expect(field.height, greaterThanOrEqualTo(48), reason: here);
      }
      await tester.ensureVisible(find.text('Download'));
      await tester.pump();
      await tester.tap(find.text('Download'));
      expect(pressed, <String>['download'], reason: 'text x$scale');
    }
  });

  testWidgets('a note that comes leaves the field to who types', (
    tester,
  ) async {
    final ChatDraft draft = ChatDraft();
    addTearDown(draft.dispose);
    Widget frame({Widget? note}) => _app(
      ChatFrame(
        onSend: (_) {},
        extras: ChatInputExtras(draft: draft, note: note),
        child: const SizedBox(),
      ),
    );
    await tester.pumpWidget(frame());
    await tester.enterText(find.byType(TextField), 'half a que');
    final State<StatefulWidget> field = tester.state(find.byType(EditableText));
    for (final Widget? note in const <Widget?>[Text('listening'), null]) {
      await tester.pumpWidget(frame(note: note));
      expect(tester.state(find.byType(EditableText)), same(field));
      expect(draft.focus.hasPrimaryFocus, isTrue);
      expect(draft.text.text, 'half a que');
    }
  });

  testWidgets('a frame without any height is no error', (tester) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: SizedBox(
            height: 0,
            child: ChatFrame(onSend: (_) {}, child: const SizedBox()),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a closed field says why and takes no text', (tester) async {
    final List<String> sent = [];
    await tester.pumpWidget(
      _app(
        ChatPanel(
          messages: const [],
          onSend: sent.add,
          closed: 'Load a model first.',
        ),
      ),
    );
    expect(find.text('Load a model first.'), findsOneWidget);
    expect(find.text('Message'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    expect(sent, isEmpty);
  });

  group('a draft the page keeps', () {
    late ChatDraft draft;
    setUp(() => draft = ChatDraft());
    tearDown(() => draft.dispose());

    Future<void> show(
      WidgetTester tester, {
      ValueChanged<String>? onSend,
      String? closed,
      Widget? tool,
      Widget? note,
      Key? key,
    }) async {
      await tester.pumpWidget(
        _app(
          ChatPanel(
            key: key,
            messages: const [],
            onSend: onSend ?? (_) {},
            closed: closed,
            extras: ChatInputExtras(draft: draft, tool: tool, note: note),
          ),
        ),
      );
    }

    for (final (String text, TextSelection at, String expected, int cursor)
        in const <(String, TextSelection, String, int)>[
          ('', TextSelection.collapsed(offset: -1), 'new words', 9),
          ('One', TextSelection.collapsed(offset: -1), 'One new words', 13),
          ('One ', TextSelection.collapsed(offset: 4), 'One new words', 13),
          ('two', TextSelection.collapsed(offset: 0), 'new words two', 9),
          ('a b', TextSelection.collapsed(offset: 1), 'a new words b', 11),
          ('Hi.', TextSelection.collapsed(offset: 2), 'Hi new words.', 12),
          (
            'a bad b',
            TextSelection(baseOffset: 2, extentOffset: 5),
            'a new words b',
            11,
          ),
        ]) {
      testWidgets('words go into "$text" at ${at.start}', (tester) async {
        await show(tester);
        draft.text.value = TextEditingValue(text: text, selection: at);
        draft.insert('new words');
        expect(draft.text.text, expected);
        expect(draft.text.selection, TextSelection.collapsed(offset: cursor));
        await tester.pumpAndSettle();
        expect(draft.focus.hasFocus, isTrue, reason: 'to change them at once');
      });
    }

    testWidgets('outlives the field, and only a send clears it', (
      tester,
    ) async {
      final List<String> sent = [];
      await show(tester, key: const ValueKey(1), onSend: sent.add);
      await tester.enterText(find.byType(TextField), 'kept');
      await show(tester, key: const ValueKey(2), onSend: sent.add);
      expect(find.text('kept'), findsOneWidget);
      expect(sent, isEmpty);
      await tester.tap(find.byType(TextField));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(sent, ['kept']);
      expect(draft.text.text, isEmpty);
    });

    testWidgets('a closed field opens for its words, but sends nothing', (
      tester,
    ) async {
      final List<String> sent = [];
      await show(tester, onSend: sent.add, closed: 'Load a model first.');
      draft.insert('spoken');
      await tester.pumpAndSettle();
      final TextField field = tester.widget(find.byType(TextField));
      expect(field.enabled, isTrue);
      expect(field.decoration!.helperText, 'Load a model first.');
      expect(draft.focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.tap(find.byTooltip('Send'));
      expect(sent, isEmpty);
      expect(draft.text.text, 'spoken');
    });

    testWidgets('the tool works in a closed field, under its note', (
      tester,
    ) async {
      int taps = 0;
      await show(
        tester,
        closed: 'Load a model first.',
        tool: IconButton(
          onPressed: () => taps++,
          icon: const Icon(Icons.mic_none),
        ),
        note: const Text('Listening'),
      );
      await tester.tap(find.byIcon(Icons.mic_none));
      expect(taps, 1);
      expect(
        tester.getBottomLeft(find.text('Listening')).dy,
        lessThan(tester.getTopLeft(find.byType(TextField)).dy),
      );
    });
  });
}
