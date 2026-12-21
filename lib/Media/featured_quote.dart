import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A card with one of [quotes], the same for everyone on a given day, and buttons for another one and to copy it.
class FeaturedQuote extends StatefulWidget {
  const FeaturedQuote({super.key, required this.quotes, this.day});

  /// Each quote's text, punctuation included, and who said it.
  final List<({String text, String author})> quotes;

  /// The day picked for; today when null.
  final DateTime? day;

  /// Which of [count] quotes [day] shows, [steps] presses further on.
  static int indexFor(DateTime day, int count, [int steps = 0]) {
    final int days =
        DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    // A large prime stride, so neighbouring days do not walk a list sorted by author in order.
    return ((days + steps) * 7919) % count;
  }

  @override
  State<FeaturedQuote> createState() => _FeaturedQuoteState();
}

class _FeaturedQuoteState extends State<FeaturedQuote> {
  int _steps = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.quotes.isEmpty) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    final AnthologyLocalizations? l10n = AnthologyLocalizations.of(context);
    final int index = FeaturedQuote.indexFor(
      widget.day ?? DateTime.now(),
      widget.quotes.length,
      _steps,
    );
    final ({String text, String author}) quote = widget.quotes[index];
    final String another = l10n?.anotherQuote ?? 'Another quote';
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: SizedBox(
        width: double.infinity,
        child: Card(
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surfaceContainerHigh,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _steps == 0
                            ? l10n?.quoteOfTheDay ?? 'Quote of the day'
                            : another,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      tooltip: another,
                      onPressed: () => setState(() => _steps++),
                      icon: const Icon(Icons.shuffle),
                    ),
                    CopyTextButton(
                      text: '${quote.text} — ${quote.author}',
                      tooltip: l10n?.copyQuote ?? 'Copy the quote',
                      copiedTooltip: l10n?.copied ?? 'Copied',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 250),
                    layoutBuilder: (Widget? current, List<Widget> previous) =>
                        Stack(children: <Widget>[...previous, ?current]),
                    child: Column(
                      key: ValueKey<int>(index),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          quote.text,
                          style: theme.textTheme.titleLarge?.copyWith(
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '— ${quote.author}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
