import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A small button that puts [text] on the clipboard and shows a tick for a moment: for an address a mail link cannot
/// open where no mail program is set up. With [labelled] it carries its words, for the one thing to do in a window.
class CopyTextButton extends StatefulWidget {
  const CopyTextButton({
    super.key,
    required this.text,
    required this.tooltip,
    required this.copiedTooltip,
    this.labelled = false,
  });

  final String text;

  /// What the button does, for the tooltip and screen readers.
  final String tooltip;

  /// Said once the text is on the clipboard.
  final String copiedTooltip;

  /// Whether [tooltip], then [copiedTooltip], stands on the button instead.
  final bool labelled;

  /// How long the tick shows.
  static const Duration confirmation = Duration(seconds: 2);

  @override
  State<CopyTextButton> createState() => _CopyTextButtonState();
}

class _CopyTextButtonState extends State<CopyTextButton> {
  Timer? _reset;
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    SemanticsService.sendAnnouncement(
      View.of(context),
      widget.copiedTooltip,
      Directionality.of(context),
    );
    _reset?.cancel();
    _reset = Timer(CopyTextButton.confirmation, () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String words = _copied ? widget.copiedTooltip : widget.tooltip;
    final Widget icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: Icon(
        _copied ? Icons.check : Icons.content_copy,
        key: ValueKey<bool>(_copied),
        color: _copied ? Theme.of(context).colorScheme.primary : null,
      ),
    );
    return widget.labelled
        ? FilledButton.tonalIcon(
            onPressed: _copy,
            icon: icon,
            label: Text(words),
          )
        : IconButton(
            iconSize: 18,
            tooltip: words,
            onPressed: _copy,
            icon: icon,
          );
  }
}
