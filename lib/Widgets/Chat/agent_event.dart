/// Why an agent run ended, as the loop reports it.
enum AgentFinish { stop, length, budget, cancelled }

/// What a run may still spend after a step.
class AgentBudget {
  const AgentBudget({
    required this.steps,
    required this.tokens,
    required this.millis,
  });

  final int steps;
  final int tokens;
  final int millis;
}

/// One event of the family's agent loop; OxidANT emits these and an app maps its bridge types onto them.
sealed class AgentEvent {
  const AgentEvent();

  /// Reads the shared JSON shape (`kind` plus its fields), as the browser's loop sends it.
  factory AgentEvent.fromJson(Map<String, Object?> json) {
    T field<T>(String name) {
      final value = json[name];
      if (value is T) return value;
      throw FormatException('agent event "${json['kind']}": bad "$name"');
    }

    switch (json['kind']) {
      case 'piece':
        return AgentPiece(field<String>('text'));
      case 'tool_call':
        return AgentToolCall(
          callId: field<String>('call_id'),
          name: field<String>('name'),
          argumentsJson: field<String>('arguments_json'),
          needsApproval: field<bool>('needs_approval'),
        );
      case 'approval_needed':
        return AgentApprovalNeeded(field<String>('call_id'));
      case 'tool_result':
        return AgentToolResult(
          callId: field<String>('call_id'),
          ok: field<bool>('ok'),
          contentJson: field<String>('content_json'),
          error: field<String?>('error'),
        );
      case 'step':
        final left = field<Map<String, Object?>>('budget_left');
        int count(String name) {
          final value = left[name];
          if (value is int) return value;
          throw FormatException('agent step: bad "budget_left.$name"');
        }

        return AgentStep(
          index: field<int>('index'),
          budgetLeft: AgentBudget(
            steps: count('steps'),
            tokens: count('tokens'),
            millis: count('millis'),
          ),
        );
      case 'done':
        final finish = field<String>('finish');
        return AgentDone(
          AgentFinish.values.firstWhere(
            (f) => f.name == finish,
            orElse: () =>
                throw FormatException('agent done: unknown finish "$finish"'),
          ),
        );
      case 'failed':
        return AgentFailed(
          failureKind: field<String>('failure_kind'),
          message: field<String>('message'),
        );
      default:
        throw FormatException('unknown agent event kind "${json['kind']}"');
    }
  }
}

/// A piece of the model's text.
final class AgentPiece extends AgentEvent {
  const AgentPiece(this.text);

  final String text;
}

/// The model calls a tool; `needsApproval` marks an act tool, which waits for [AgentApprovalNeeded].
final class AgentToolCall extends AgentEvent {
  const AgentToolCall({
    required this.callId,
    required this.name,
    required this.argumentsJson,
    required this.needsApproval,
  });

  final String callId;
  final String name;
  final String argumentsJson;
  final bool needsApproval;
}

/// The loop waits until the user approves or denies this call.
final class AgentApprovalNeeded extends AgentEvent {
  const AgentApprovalNeeded(this.callId);

  final String callId;
}

/// What a tool returned, or why it failed.
final class AgentToolResult extends AgentEvent {
  const AgentToolResult({
    required this.callId,
    required this.ok,
    required this.contentJson,
    this.error,
  });

  final String callId;
  final bool ok;
  final String contentJson;
  final String? error;
}

/// A new step begins; `index` counts from zero.
final class AgentStep extends AgentEvent {
  const AgentStep({required this.index, required this.budgetLeft});

  final int index;
  final AgentBudget budgetLeft;
}

/// The run ended.
final class AgentDone extends AgentEvent {
  const AgentDone(this.finish);

  final AgentFinish finish;
}

/// The run broke off with an error.
final class AgentFailed extends AgentEvent {
  const AgentFailed({required this.failureKind, required this.message});

  final String failureKind;
  final String message;
}

/// One running agent loop: its events, and the answers that go back to it.
abstract interface class AgentSession {
  /// Listened to once, by the view that shows the run.
  Stream<AgentEvent> get events;

  Future<void> approve(String callId);

  Future<void> deny(String callId, {String? reason});

  Future<void> stop();
}
