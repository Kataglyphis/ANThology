import 'dart:async';

import 'package:anthology/Widgets/Chat/agent_event.dart';

/// An [AgentSession] with no model: a test emits the events and reads back what the user answered.
class FakeAgentSession implements AgentSession {
  FakeAgentSession({
    Iterable<AgentEvent> script = const <AgentEvent>[],
    this.afterApprove,
    this.afterDeny,
    this.finishOnStop = true,
  }) {
    script.forEach(_events.add);
  }

  // Single-subscription, so events emitted before the view listens are buffered, not lost.
  final StreamController<AgentEvent> _events = StreamController<AgentEvent>();

  /// The events emitted once a call is approved, such as its result and the next step.
  final Iterable<AgentEvent> Function(String callId)? afterApprove;
  final Iterable<AgentEvent> Function(String callId, String? reason)? afterDeny;

  /// [stop] ends the run with [AgentFinish.cancelled], as the loop does.
  final bool finishOnStop;

  final List<String> approved = <String>[];
  final List<({String callId, String? reason})> denied =
      <({String callId, String? reason})>[];
  int stops = 0;

  @override
  Stream<AgentEvent> get events => _events.stream;

  void emit(AgentEvent event) => _events.add(event);

  void emitAll(Iterable<AgentEvent> events) => events.forEach(_events.add);

  Future<void> close() => _events.close();

  @override
  Future<void> approve(String callId) async {
    approved.add(callId);
    emitAll(afterApprove?.call(callId) ?? const <AgentEvent>[]);
  }

  @override
  Future<void> deny(String callId, {String? reason}) async {
    denied.add((callId: callId, reason: reason));
    emitAll(afterDeny?.call(callId, reason) ?? const <AgentEvent>[]);
  }

  @override
  Future<void> stop() async {
    stops++;
    if (finishOnStop) emit(const AgentDone(AgentFinish.cancelled));
  }
}

/// A step with a read call answered and an act call waiting for approval: the case every consent test starts from.
List<AgentEvent> sampleAgentTurn({
  String readCallId = 'call-read',
  String actCallId = 'call-act',
}) => <AgentEvent>[
  const AgentStep(
    index: 0,
    budgetLeft: AgentBudget(steps: 7, tokens: 1800, millis: 25000),
  ),
  const AgentPiece('Looking at the camera first.'),
  AgentToolCall(
    callId: readCallId,
    name: 'list_cameras',
    argumentsJson: '{}',
    needsApproval: false,
  ),
  AgentToolResult(
    callId: readCallId,
    ok: true,
    contentJson: '[{"id":"cam0","name":"Webcam"}]',
  ),
  AgentToolCall(
    callId: actCallId,
    name: 'start_stream',
    argumentsJson: '{"camera":"cam0","fps":15}',
    needsApproval: true,
  ),
  AgentApprovalNeeded(actCallId),
];
