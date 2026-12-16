import 'package:anthology/Widgets/Chat/agent_event.dart';

/// Where one tool call stands.
enum AgentCallStatus {
  /// An act call announced, before the loop asks.
  proposed,
  awaitingApproval,
  running,
  denied,
  succeeded,
  failed,
}

/// One tool call as the widgets show it.
class AgentCallView {
  AgentCallView(AgentToolCall call)
    : callId = call.callId,
      name = call.name,
      argumentsJson = call.argumentsJson,
      acts = call.needsApproval,
      status = call.needsApproval
          ? AgentCallStatus.proposed
          : AgentCallStatus.running;

  final String callId;
  final String name;
  final String argumentsJson;

  /// An act tool: it changes something and asks first; a read tool runs freely.
  final bool acts;

  AgentCallStatus status;
  String? contentJson;
  String? error;
}

/// One step: its remaining budget, the model's text and its tool calls.
class AgentStepView {
  AgentStepView({required this.index, this.budgetLeft});

  final int index;
  final AgentBudget? budgetLeft;
  final StringBuffer text = StringBuffer();
  final List<AgentCallView> calls = <AgentCallView>[];
}

/// A run folded from its events; plain Dart, so the fold is testable without a widget.
class AgentTranscript {
  final List<AgentStepView> steps = <AgentStepView>[];
  AgentFinish? finish;
  AgentFailed? failure;

  bool get running => finish == null && failure == null;

  AgentStepView get _current {
    if (steps.isEmpty) steps.add(AgentStepView(index: 0));
    return steps.last;
  }

  AgentCallView? call(String callId) {
    for (final step in steps.reversed) {
      for (final call in step.calls) {
        if (call.callId == callId) return call;
      }
    }
    return null;
  }

  void apply(AgentEvent event) {
    switch (event) {
      case AgentPiece(:final text):
        _current.text.write(text);
      case AgentToolCall():
        _current.calls.add(AgentCallView(event));
      case AgentApprovalNeeded(:final callId):
        final view = call(callId);
        if (view != null && view.status == AgentCallStatus.proposed) {
          view.status = AgentCallStatus.awaitingApproval;
        }
      case AgentToolResult(:final callId, :final ok, :final contentJson):
        final view = call(callId);
        if (view == null) return;
        view.contentJson = contentJson;
        view.error = event.error;
        // A denied call keeps its state; the loop's refusal result only adds the reason.
        if (view.status != AgentCallStatus.denied) {
          view.status = ok ? AgentCallStatus.succeeded : AgentCallStatus.failed;
        }
      case AgentStep(:final index, :final budgetLeft):
        steps.add(AgentStepView(index: index, budgetLeft: budgetLeft));
      case AgentDone(finish: final f):
        finish = f;
        _settle();
      case AgentFailed():
        failure = event;
        _settle();
    }
  }

  /// The user approved: the call runs until its result arrives.
  void approve(String callId) => _answer(callId, AgentCallStatus.running);

  void deny(String callId) => _answer(callId, AgentCallStatus.denied);

  void _answer(String callId, AgentCallStatus status) {
    final view = call(callId);
    if (view != null && view.status == AgentCallStatus.awaitingApproval) {
      view.status = status;
    }
  }

  // An ended run asks nothing more: an unanswered call counts as denied.
  void _settle() {
    for (final step in steps) {
      for (final call in step.calls) {
        if (call.status == AgentCallStatus.proposed ||
            call.status == AgentCallStatus.awaitingApproval) {
          call.status = AgentCallStatus.denied;
        }
      }
    }
  }
}
