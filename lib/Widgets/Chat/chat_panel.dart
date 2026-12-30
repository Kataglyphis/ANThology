import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

import 'package:anthology/Widgets/Chat/chat_entry.dart';
import 'package:anthology/Widgets/Chat/chat_input.dart';
import 'package:anthology/Widgets/Chat/chat_message_list.dart';

export 'package:anthology/Widgets/Chat/chat_entry.dart';
export 'package:anthology/Widgets/Chat/chat_input.dart';
export 'package:anthology/Widgets/Chat/chat_message_list.dart';

/// The conversation above its input; the caller owns the messages and the backend.
class ChatPanel extends StatelessWidget {
  const ChatPanel({
    super.key,
    required this.messages,
    required this.onSend,
    this.onStop,
    this.busy = false,
    this.start,
    this.closed,
    this.extras,
  });

  final List<ChatEntry> messages;
  final ValueChanged<String> onSend;
  final VoidCallback? onStop;
  final bool busy;

  /// What stands in the conversation's place until its first message: a model to load, questions to try.
  final Widget? start;

  /// Why nobody can answer yet; the field is then closed and shows it.
  final String? closed;

  final ChatInputExtras? extras;

  @override
  Widget build(BuildContext context) {
    final Widget? first =
        messages.every((ChatEntry entry) => entry.role == ChatRole.system)
        ? start
        : null;
    return ChatFrame(
      onSend: onSend,
      onStop: onStop,
      busy: busy,
      closed: closed,
      extras: extras,
      child: first == null
          ? ChatMessageList(messages: messages)
          : ChatStart(child: first),
    );
  }
}

/// The message field with [child] above it: a conversation, an agent's run or a [ChatStart].
class ChatFrame extends StatelessWidget {
  const ChatFrame({
    super.key,
    required this.child,
    required this.onSend,
    this.onStop,
    this.busy = false,
    this.closed,
    this.extras,
  });

  final Widget child;
  final ValueChanged<String> onSend;
  final VoidCallback? onStop;
  final bool busy;

  /// Why nobody can answer yet; the field is then closed and shows it.
  final String? closed;

  final ChatInputExtras? extras;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, card) => Column(
      children: [
        Expanded(child: child),
        const Divider(height: 1),
        // A long message in a low card scrolls inside its field.
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: max(0, card.maxHeight - 1)),
          child: ChatInput(
            onSend: onSend,
            onStop: onStop,
            busy: busy,
            closed: closed,
            extras: extras,
          ),
        ),
      ],
    ),
  );
}

/// [child] in the middle of a [ChatFrame] before its first message, no wider than reads well and scrolling when it is
/// taller.
class ChatStart extends StatelessWidget {
  const ChatStart({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}
