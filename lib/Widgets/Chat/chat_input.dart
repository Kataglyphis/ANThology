import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:anthology/l10n/anthology_localizations.dart';

/// The words of a [ChatInput], kept by its page: they outlive the field, and more than the keyboard can write them.
class ChatDraft {
  final TextEditingController text = TextEditingController();
  final FocusNode focus = FocusNode();

  static final RegExp _endsOpen = RegExp(r'(^|\s)$');
  static final RegExp _startsOpen = RegExp(r'^($|[\s.,;:!?)])');

  /// Puts [words] in place of the chosen text or at the cursor, apart from their neighbours by a space.
  void insert(String words) {
    final TextEditingValue now = text.value;
    final TextSelection at = now.selection.isValid
        ? now.selection
        : TextSelection.collapsed(offset: now.text.length);
    final String before = at.textBefore(now.text);
    final String after = at.textAfter(now.text);
    final String upToWords =
        '$before${_endsOpen.hasMatch(before) ? '' : ' '}$words';
    text.value = TextEditingValue(
      text: '$upToWords${_startsOpen.hasMatch(after) ? '' : ' '}$after',
      selection: TextSelection.collapsed(offset: upToWords.length),
    );
    // A field that was closed until now takes the focus only after it has opened.
    WidgetsBinding.instance.addPostFrameCallback((_) => focus.requestFocus());
  }

  void dispose() {
    text.dispose();
    focus.dispose();
  }
}

/// What a page adds to a [ChatInput].
class ChatInputExtras {
  const ChatInputExtras({required this.draft, this.tool, this.note});

  final ChatDraft draft;

  /// A button beside Send, such as a microphone; it works in a closed field, too.
  final Widget? tool;

  /// Stands above the field, such as what [tool] is doing. A long one scrolls in a low card.
  final Widget? note;
}

/// The message field: Enter sends, Shift+Enter breaks the line; while an answer runs the button stops it.
class ChatInput extends StatefulWidget {
  const ChatInput({
    super.key,
    required this.onSend,
    this.onStop,
    this.busy = false,
    this.closed,
    this.extras,
  });

  /// Receives the trimmed text; never an empty one.
  final ValueChanged<String> onSend;
  final VoidCallback? onStop;

  /// An answer is being generated: sending waits and the button stops it.
  final bool busy;

  /// Why nothing can be sent yet, shown in the closed field; a field that swallowed the text would say nothing. Words
  /// that already stand there can still be changed and copied.
  final String? closed;

  final ChatInputExtras? extras;

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  ChatDraft? _own;
  late ChatDraft _draft;

  @override
  void initState() {
    super.initState();
    _takeDraft();
  }

  @override
  void didUpdateWidget(ChatInput old) {
    super.didUpdateWidget(old);
    _takeDraft();
  }

  void _takeDraft() {
    _draft = widget.extras?.draft ?? (_own ??= ChatDraft());
    _draft.focus.onKeyEvent = _onKey;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final enter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (event is! KeyDownEvent ||
        !enter ||
        HardwareKeyboard.instance.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    _send();
    return KeyEventResult.handled;
  }

  void _send() {
    final text = _draft.text.text.trim();
    if (widget.busy || widget.closed != null || text.isEmpty) return;
    widget.onSend(text);
    _draft.text.clear();
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget? note = widget.extras?.note;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: LayoutBuilder(
        builder: (context, room) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            // In a low card a long note scrolls above the field instead of pushing it out.
            if (note != null)
              Flexible(
                child: SingleChildScrollView(primary: false, child: note),
              ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: note == null ? room.maxHeight : room.maxHeight / 2,
              ),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _draft.text,
                builder: (context, value, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 8,
                  children: [
                    Expanded(child: _field(context, value.text.isEmpty)),
                    ?widget.extras?.tool,
                    _button(context, value.text.trim().isEmpty),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(BuildContext context, bool empty) {
    final String? closed = widget.closed;
    return TextField(
      controller: _draft.text,
      focusNode: _draft.focus,
      enabled: closed == null || !empty,
      minLines: 1,
      maxLines: 6,
      keyboardType: TextInputType.multiline,
      decoration: InputDecoration(
        hintText: closed ?? AnthologyLocalizations.of(context)!.chatInputHint,
        helperText: empty ? null : closed,
        helperMaxLines: 3,
      ),
    );
  }

  Widget _button(BuildContext context, bool empty) {
    final l10n = AnthologyLocalizations.of(context)!;
    return widget.busy
        ? IconButton(
            tooltip: l10n.chatStop,
            icon: const Icon(Icons.stop_circle_outlined),
            onPressed: widget.onStop,
          )
        : IconButton.filled(
            tooltip: l10n.chatSend,
            icon: const Icon(Icons.arrow_upward),
            onPressed: widget.closed != null || empty ? null : _send,
          );
  }
}
