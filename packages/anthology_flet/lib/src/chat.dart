import 'dart:async';
import 'dart:convert';

import 'package:anthology/Widgets/Chat/agent_run_view.dart';
import 'package:anthology/Widgets/Chat/chat_panel.dart';
import 'package:anthology/Widgets/mode_header.dart' show pageStageHeight;
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// One message as Python tells it; an unknown role is the assistant's, an unknown finish a plain end.
ChatEntry chatEntryOf(Map<dynamic, dynamic> message) {
  final Object? figures = message['figures'];
  return ChatEntry(
    role: ChatRole.values.asNameMap()[message['role']] ?? ChatRole.assistant,
    text: '${message['text'] ?? ''}',
    streaming: message['streaming'] == true,
    thinking: '${message['thinking'] ?? ''}',
    figures: figures is Map
        ? ChatFigures(
            completionTokens: _number(figures['completion_tokens']).toInt(),
            timeToFirstTokenMs: _number(
              figures['time_to_first_token_ms'],
            ).toDouble(),
            decodeTokensPerSecond: _number(
              figures['decode_tokens_per_second'],
            ).toDouble(),
            finish:
                ChatFinish.values.asNameMap()[figures['finish_reason']] ??
                ChatFinish.stop,
            thinkingChars: _number(figures['thinking_chars']).toInt(),
          )
        : null,
  );
}

num _number(Object? value) => value is num ? value : 0;

/// The card a conversation or an agent's run fills; it scrolls inside while the page scrolls around it.
class _ConversationCard extends StatelessWidget {
  const _ConversationCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: pageStageHeight(context),
    child: Card(child: child),
  );
}

/// A conversation in its card, with the field for the next message below it.
class ChatPanelControl extends StatelessWidget {
  const ChatPanelControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: _ConversationCard(
      child: ChatPanel(
        messages: <ChatEntry>[
          for (final dynamic message
              in control.get<List<dynamic>>('messages') ?? const <dynamic>[])
            chatEntryOf(message as Map<dynamic, dynamic>),
        ],
        onSend: (String text) => control.triggerEvent('send', text),
        onStop: () => control.triggerEvent('stop'),
        busy: control.getBool('busy', false)!,
        closed: control.getString('closed'),
        start: control.buildWidget('start'),
      ),
    ),
  );
}

/// The run Python tells event by event; the answers go back to it.
class _ToldSession implements AgentSession {
  _ToldSession(this.control);

  final Control control;
  final StreamController<AgentEvent> _events = StreamController<AgentEvent>();

  /// How many of the control's events the view has.
  int told = 0;

  void tell(String event) {
    told++;
    _events.add(AgentEvent.fromJson(jsonDecode(event) as Map<String, Object?>));
  }

  /// Not awaited: a run nobody listened to would never finish closing.
  void close() => unawaited(_events.close());

  @override
  Stream<AgentEvent> get events => _events.stream;

  @override
  Future<void> approve(String callId) async =>
      control.triggerEvent('approve', callId);

  @override
  Future<void> deny(String callId, {String? reason}) async =>
      control.triggerEvent('deny', callId);

  @override
  Future<void> stop() async => control.triggerEvent('stop');
}

/// An agent's run in the chat's frame: what it was asked, who answers, and its steps with Approve and Deny.
class AgentPanelControl extends StatefulWidget {
  const AgentPanelControl({super.key, required this.control});

  final Control control;

  @override
  State<AgentPanelControl> createState() => _AgentPanelControlState();
}

class _AgentPanelControlState extends State<AgentPanelControl> {
  late _ToldSession _session = _ToldSession(_control);
  int _run = 0;

  Control get _control => widget.control;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(AgentPanelControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    _listen();
  }

  /// Hands the view the events that are new; another run starts it afresh.
  void _listen() {
    final int run = _control.getInt('run', 0)!;
    final List<dynamic> events =
        _control.get<List<dynamic>>('events') ?? const <dynamic>[];
    if (run != _run) {
      _session.close();
      _session = _ToldSession(_control);
      _run = run;
    }
    for (final dynamic event in events.skip(_session.told).toList()) {
      _session.tell('$event');
    }
  }

  @override
  void dispose() {
    _session.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: _control,
    child: _ConversationCard(
      child: ChatFrame(
        onSend: (String text) => _control.triggerEvent('send', text),
        onStop: _session.stop,
        busy: _control.getBool('busy', false)!,
        closed: _control.getString('closed'),
        child: _run == 0
            ? ChatStart(
                child: _control.buildWidget('start') ?? const SizedBox.shrink(),
              )
            : _steps(context),
      ),
    ),
  );

  Widget _steps(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: <Widget>[
            Text(
              _control.getString('question', '')!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_control.getString('answered_by') case final String who)
              Text(who, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      Expanded(child: AgentRunView(session: _session, stopInList: false)),
    ],
  );
}
