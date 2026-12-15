import 'package:material_ui/material_ui.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// How the 24 hours of a perfect day split up, one bar per activity.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp].
class PerfectDay extends StatelessWidget {
  const PerfectDay({super.key});

  /// Each activity's hours, the longest first; together one day.
  static List<(String, int)> activities(AnthologyLocalizations l10n) =>
      <(String, int)>[
        (l10n.sleep, 8),
        (l10n.studying, 8),
        (l10n.familyFriends, 4),
        (l10n.sports, 2),
        (l10n.meditation, 1),
        (l10n.guitar, 1),
      ];

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final List<(String, int)> day = activities(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          container: true,
          header: true,
          child: Text(l10n.myPerfectDay, style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: 16),
        for (final (String name, int hours) in day)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: Text(name, style: theme.textTheme.bodyLarge),
                  ),
                  Expanded(
                    flex: 3,
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: hours / day.first.$2,
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius:
                              const BorderRadiusDirectional.horizontal(
                                end: Radius.circular(4),
                              ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 72,
                    child: Text(
                      l10n.hoursShort(hours),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
