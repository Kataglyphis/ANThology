import 'dart:convert';

import 'package:anthology/Widgets/Chat/agent_run_view.dart';
import 'package:anthology/Widgets/Chat/chat_panel.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology_test_support/fake_agent_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: anthologyLocalizationsDelegates,
  builder: anthologyMaterialBuilder,
  supportedLocales: AnthologyLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

Future<void> _show(
  WidgetTester tester,
  FakeAgentSession session, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(_app(AgentRunView(session: session), locale: locale));
  await tester.pump();
}

void main() {
  test('the shared JSON shape reads into each event', () {
    AgentEvent read(String json) =>
        AgentEvent.fromJson(jsonDecode(json) as Map<String, Object?>);
    expect(read('{"kind":"piece","text":"hi"}'), isA<AgentPiece>());
    final call =
        read(
              '{"kind":"tool_call","call_id":"c1","name":"move","arguments_json":"{}","needs_approval":true}',
            )
            as AgentToolCall;
    expect((call.callId, call.name, call.needsApproval), ('c1', 'move', true));
    expect(
      read('{"kind":"approval_needed","call_id":"c1"}'),
      isA<AgentApprovalNeeded>(),
    );
    final result =
        read(
              '{"kind":"tool_result","call_id":"c1","ok":false,"content_json":"null","error":"busy"}',
            )
            as AgentToolResult;
    expect((result.ok, result.error), (false, 'busy'));
    final step =
        read(
              '{"kind":"step","index":2,"budget_left":{"steps":3,"tokens":40,"millis":900}}',
            )
            as AgentStep;
    expect((step.index, step.budgetLeft.tokens), (2, 40));
    expect(
      (read('{"kind":"done","finish":"budget"}') as AgentDone).finish,
      AgentFinish.budget,
    );
    expect(
      read('{"kind":"failed","failure_kind":"model","message":"oom"}'),
      isA<AgentFailed>(),
    );
    expect(() => read('{"kind":"nope"}'), throwsFormatException);
    expect(
      () => read('{"kind":"done","finish":"later"}'),
      throwsFormatException,
    );
    expect(() => read('{"kind":"piece"}'), throwsFormatException);
  });

  testWidgets('a German page writes the seconds left with a comma', (
    tester,
  ) async {
    await _show(
      tester,
      FakeAgentSession(script: sampleAgentTurn()),
      locale: const Locale('de'),
    );
    expect(find.textContaining('1800 Tokens, 25,0 s'), findsOne);
  });

  testWidgets('a read call runs freely: badge, indented arguments, result', (
    tester,
  ) async {
    final session = FakeAgentSession(script: sampleAgentTurn());
    await _show(tester, session);
    expect(find.text('Step 1 · 7 steps, 1800 tokens, 25.0 s left'), findsOne);
    expect(find.text('list_cameras'), findsOne);
    expect(find.text('Read'), findsOne);
    expect(find.text('Acts'), findsOne);
    expect(find.text('{\n  "camera": "cam0",\n  "fps": 15\n}'), findsOne);
    expect(find.textContaining('"name": "Webcam"'), findsOne);
    expect(find.text('Approve'), findsOne, reason: 'only the act call asks');
  });

  testWidgets('Approve answers the loop and the call runs to its result', (
    tester,
  ) async {
    final session = FakeAgentSession(
      script: sampleAgentTurn(),
      afterApprove: (id) => [
        AgentToolResult(callId: id, ok: true, contentJson: '{"started":true}'),
        const AgentDone(AgentFinish.stop),
      ],
    );
    await _show(tester, session);
    expect(find.text('Waiting for approval'), findsOne);
    await tester.tap(find.text('Approve'));
    await tester.pump();
    expect(session.approved, ['call-act']);
    expect(session.denied, isEmpty);
    expect(find.text('Approve'), findsNothing);
    expect(find.textContaining('"started": true'), findsOne);
    expect(find.text('Finished'), findsOne);
    expect(find.text('Stop'), findsNothing, reason: 'the run has ended');
  });

  testWidgets(
    'a view that closes and opens again shows the whole run and asks once',
    (tester) async {
      final session = FakeAgentSession(
        afterApprove: (id) => [
          AgentToolResult(
            callId: id,
            ok: true,
            contentJson: '{"started":true}',
          ),
          const AgentDone(AgentFinish.stop),
        ],
      );
      Future<void> away() => tester.pumpWidget(_app(const SizedBox()));
      await _show(tester, session);
      await away();
      session.emitAll(sampleAgentTurn());
      await _show(tester, session);
      expect(
        find.textContaining('Looking at the camera first.', findRichText: true),
        findsOne,
      );
      await tester.tap(find.text('Approve'));
      await tester.pump();
      await away();
      await _show(tester, session);
      expect(tester.takeException(), isNull);
      expect(find.text('list_cameras'), findsOne);
      expect(find.textContaining('"started": true'), findsOne);
      expect(find.text('Finished'), findsOne);
      expect(find.text('Approve'), findsNothing);
      expect(session.approved, ['call-act']);
    },
  );

  testWidgets('Deny answers the loop and the call never runs', (tester) async {
    final session = FakeAgentSession(
      script: sampleAgentTurn(),
      afterDeny: (id, _) => [
        AgentToolResult(
          callId: id,
          ok: false,
          contentJson: 'null',
          error: 'denied by the user',
        ),
      ],
    );
    await _show(tester, session);
    await tester.tap(find.text('Deny'));
    await tester.pump();
    expect(session.denied.single.callId, 'call-act');
    expect(session.approved, isEmpty);
    expect(find.text('Denied'), findsOne);
    expect(find.text('Approve'), findsNothing);
    expect(
      find.textContaining('failed'),
      findsNothing,
      reason: 'a refusal is not a tool error',
    );
  });

  testWidgets('Stop ends the run as cancelled and asks nothing more', (
    tester,
  ) async {
    final session = FakeAgentSession(script: sampleAgentTurn());
    await _show(tester, session);
    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(session.stops, 1);
    expect(find.text('Stopped'), findsOne);
    expect(find.text('Stop'), findsNothing);
    expect(find.text('Approve'), findsNothing);
    expect(session.approved, isEmpty);
  });

  testWidgets('a failed tool shows its error and the run goes on', (
    tester,
  ) async {
    final session = FakeAgentSession(
      script: const [
        AgentToolCall(
          callId: 'c1',
          name: 'read_file',
          argumentsJson: '{"path":"/missing"}',
          needsApproval: false,
        ),
        AgentToolResult(
          callId: 'c1',
          ok: false,
          contentJson: 'null',
          error: 'no such file',
        ),
        AgentStep(
          index: 1,
          budgetLeft: AgentBudget(steps: 2, tokens: 10, millis: 500),
        ),
        AgentPiece('The file is missing.'),
        AgentDone(AgentFinish.budget),
      ],
    );
    await _show(tester, session);
    expect(find.text('read_file failed: no such file'), findsOne);
    expect(find.byIcon(Icons.error_outline), findsOne);
    expect(find.text('Step 2 · 2 steps, 10 tokens, 0.5 s left'), findsOne);
    expect(
      find.textContaining('The file is missing.', findRichText: true),
      findsOne,
    );
    expect(find.text('Stopped at the step, token or time budget'), findsOne);
  });

  testWidgets('a failed run says why, and the card reads German', (
    tester,
  ) async {
    final session = FakeAgentSession(
      script: [
        ...sampleAgentTurn(),
        const AgentFailed(failureKind: 'model', message: 'out of memory'),
      ],
    );
    await _show(tester, session, locale: const Locale('de'));
    expect(
      find.text('Der Agent ist fehlgeschlagen (model): out of memory'),
      findsOne,
    );
    expect(find.text('Liest'), findsOne);
    expect(find.text('Handelt'), findsOne);
    expect(find.text('Abgelehnt'), findsOne, reason: 'an unanswered call');
    expect(find.text('Erlauben'), findsNothing);
    expect(find.text('Stopp'), findsNothing);
  });

  testWidgets('in a chat\'s frame the field stops the run, once', (
    tester,
  ) async {
    final session = FakeAgentSession(script: sampleAgentTurn());
    await tester.pumpWidget(
      _app(
        ChatFrame(
          onSend: (_) {},
          onStop: session.stop,
          busy: true,
          child: AgentRunView(session: session, stopInList: false),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Stop'), findsNothing, reason: 'one Stop is enough');
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    expect(session.stops, 1);
    expect(find.text('Stopped'), findsOne);
  });

  testWidgets('a pending approval reads German', (tester) async {
    await _show(
      tester,
      FakeAgentSession(script: sampleAgentTurn()),
      locale: const Locale('de'),
    );
    expect(find.text('Wartet auf Freigabe'), findsOne);
    expect(find.text('Erlauben'), findsOne);
    expect(find.text('Ablehnen'), findsOne);
    expect(find.text('Stopp'), findsOne);
  });
}
