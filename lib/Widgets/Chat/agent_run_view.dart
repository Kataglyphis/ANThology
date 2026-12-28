import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:markdown_widget/markdown_widget.dart';

import 'package:anthology/Widgets/Chat/agent_event.dart';
import 'package:anthology/Widgets/Chat/agent_transcript.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';

export 'package:anthology/Widgets/Chat/agent_event.dart';
export 'package:anthology/Widgets/Chat/agent_transcript.dart';

/// Indents valid JSON; anything else is shown as it came.
String prettyJson(String source) {
  try {
    return const JsonEncoder.withIndent('  ').convert(jsonDecode(source));
  } on FormatException {
    return source;
  }
}

/// A run of an [AgentSession]: it folds the events and sends the user's approvals, denials and stop back.
class AgentRunView extends StatefulWidget {
  const AgentRunView({
    super.key,
    required this.session,
    this.stopInList = true,
  });

  final AgentSession session;

  /// Whether the steps end in a Stop button while the run lasts; in a chat's frame the field has one already.
  final bool stopInList;

  @override
  State<AgentRunView> createState() => _AgentRunViewState();
}

class _AgentRunViewState extends State<AgentRunView> {
  AgentTranscript _transcript = AgentTranscript();
  StreamSubscription<AgentEvent>? _events;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(AgentRunView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      _events?.cancel();
      _transcript = AgentTranscript();
      _listen();
    }
  }

  void _listen() {
    _events = widget.session.events.listen(
      (event) => setState(() => _transcript.apply(event)),
    );
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AgentStepList(
    transcript: _transcript,
    onApprove: (callId) {
      setState(() => _transcript.approve(callId));
      widget.session.approve(callId);
    },
    onDeny: (callId) {
      setState(() => _transcript.deny(callId));
      widget.session.deny(callId);
    },
    onStop: widget.stopInList ? widget.session.stop : null,
  );
}

/// The steps of a run with their text and tool calls, a Stop button while it runs if [onStop] is set, and how it ended.
class AgentStepList extends StatelessWidget {
  const AgentStepList({
    super.key,
    required this.transcript,
    this.onApprove,
    this.onDeny,
    this.onStop,
  });

  final AgentTranscript transcript;
  final ValueChanged<String>? onApprove;
  final ValueChanged<String>? onDeny;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AnthologyLocalizations.of(context)!;
    final failure = transcript.failure;
    final finish = transcript.finish;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final step in transcript.steps)
          AgentStepTile(step: step, onApprove: onApprove, onDeny: onDeny),
        if (transcript.running && onStop != null)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: onStop,
              icon: const Icon(Icons.stop_circle_outlined),
              label: Text(l10n.chatStop),
            ),
          ),
        if (failure != null) AgentFailureLine(failure: failure),
        if (finish != null) AgentFinishLine(finish: finish),
      ],
    );
  }
}

/// One step: its number and remaining budget, the model's text, then its tool calls.
class AgentStepTile extends StatelessWidget {
  const AgentStepTile({
    super.key,
    required this.step,
    this.onApprove,
    this.onDeny,
  });

  final AgentStepView step;
  final ValueChanged<String>? onApprove;
  final ValueChanged<String>? onDeny;

  @override
  Widget build(BuildContext context) {
    final l10n = AnthologyLocalizations.of(context)!;
    final theme = Theme.of(context);
    final left = step.budgetLeft;
    final text = step.text.toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            left == null
                ? l10n.agentStep(step.index + 1)
                : '${l10n.agentStep(step.index + 1)} · '
                      '${l10n.agentBudgetLeft(left.steps, left.tokens, (left.millis / 1000).toStringAsFixed(1))}',
            style: theme.textTheme.labelMedium,
          ),
          if (text.isNotEmpty)
            MarkdownBlock(
              data: text,
              config: anthologyMarkdownConfig(
                dark: theme.brightness == Brightness.dark,
                textScaler: MediaQuery.textScalerOf(context),
              ),
              generator: anthologyMarkdownGenerator,
            ),
          for (final call in step.calls)
            AgentToolCallCard(
              call: call,
              onApprove: onApprove == null
                  ? null
                  : () => onApprove!(call.callId),
              onDeny: onDeny == null ? null : () => onDeny!(call.callId),
            ),
        ],
      ),
    );
  }
}

/// A tool call: its name, read or act badge, arguments, Approve and Deny while it waits, then its result or error.
class AgentToolCallCard extends StatelessWidget {
  const AgentToolCallCard({
    super.key,
    required this.call,
    this.onApprove,
    this.onDeny,
  });

  final AgentCallView call;
  final VoidCallback? onApprove;
  final VoidCallback? onDeny;

  @override
  Widget build(BuildContext context) {
    final l10n = AnthologyLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mono = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace');
    final status = switch (call.status) {
      AgentCallStatus.proposed => null,
      AgentCallStatus.awaitingApproval => l10n.agentAwaitingApproval,
      AgentCallStatus.running => l10n.agentRunning,
      AgentCallStatus.denied => l10n.agentDenied,
      AgentCallStatus.succeeded => null,
      AgentCallStatus.failed => null,
    };
    return Card(
      color: call.acts ? scheme.tertiaryContainer : scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(call.name, style: theme.textTheme.titleSmall),
                Chip(
                  avatar: Icon(
                    call.acts ? Icons.bolt : Icons.visibility_outlined,
                    size: 16,
                  ),
                  label: Text(
                    call.acts ? l10n.agentToolActs : l10n.agentToolRead,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                if (status != null)
                  Text(status, style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.agentArguments, style: theme.textTheme.labelSmall),
            SelectableText(prettyJson(call.argumentsJson), style: mono),
            if (call.status == AgentCallStatus.awaitingApproval)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: onApprove,
                      icon: const Icon(Icons.check),
                      label: Text(l10n.agentApprove),
                    ),
                    OutlinedButton.icon(
                      onPressed: onDeny,
                      icon: const Icon(Icons.block),
                      label: Text(l10n.agentDeny),
                    ),
                  ],
                ),
              ),
            if (call.status == AgentCallStatus.succeeded &&
                call.contentJson != null)
              AgentToolResultView(contentJson: call.contentJson!),
            if (call.status == AgentCallStatus.failed)
              AgentToolErrorLine(
                name: call.name,
                error: call.error ?? call.contentJson ?? '',
              ),
          ],
        ),
      ),
    );
  }
}

/// A tool's result, indented when it is JSON.
class AgentToolResultView extends StatelessWidget {
  const AgentToolResultView({super.key, required this.contentJson});

  final String contentJson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AnthologyLocalizations.of(context)!.agentResult,
            style: theme.textTheme.labelSmall,
          ),
          SelectableText(
            prettyJson(contentJson),
            style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}

/// The error of one failed tool.
class AgentToolErrorLine extends StatelessWidget {
  const AgentToolErrorLine({
    super.key,
    required this.name,
    required this.error,
  });

  final String name;
  final String error;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: color, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              AnthologyLocalizations.of(context)!.agentToolFailed(name, error),
              style: TextStyle(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// How the run ended.
class AgentFinishLine extends StatelessWidget {
  const AgentFinishLine({super.key, required this.finish});

  final AgentFinish finish;

  @override
  Widget build(BuildContext context) {
    final l10n = AnthologyLocalizations.of(context)!;
    final text = switch (finish) {
      AgentFinish.stop => l10n.agentFinished,
      AgentFinish.length => l10n.chatTruncated,
      AgentFinish.budget => l10n.agentFinishedBudget,
      AgentFinish.cancelled => l10n.chatStopped,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

/// The error that broke the run off.
class AgentFailureLine extends StatelessWidget {
  const AgentFailureLine({super.key, required this.failure});

  final AgentFailed failure;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        AnthologyLocalizations.of(
          context,
        )!.agentFailed(failure.failureKind, failure.message),
        style: TextStyle(color: color),
      ),
    );
  }
}
