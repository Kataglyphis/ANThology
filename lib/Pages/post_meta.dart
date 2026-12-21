import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/Pages/reading_time.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// A post's date and reading time in one quiet line, "Zuletzt geändert 03.04.2024 · 4 Min. Lesezeit", with a button
/// that copies [route]'s full address when one is given and the app runs in a browser.
class PostMeta extends StatelessWidget {
  const PostMeta({
    super.key,
    required this.lastModified,
    required this.filePath,
    this.route,
  });

  /// The date as the post's config gives it.
  final String lastModified;

  /// The post's markdown asset, read once for its reading time.
  final String filePath;

  /// The post's route; its address is what the link button copies.
  final String? route;

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final String? route = this.route;
    return Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        FutureBuilder<int?>(
          future: loadReadingMinutes(filePath),
          builder: (BuildContext context, AsyncSnapshot<int?> minutes) => Text(
            <String>[
              '${l10n.lastModified} $lastModified',
              if (minutes.data case final int m) l10n.readingTime(m),
            ].join(' · '),
            style: text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        // Only a browser has an address worth sharing.
        if (kIsWeb && route != null)
          CopyTextButton(
            text: Uri.base.resolve(route).toString(),
            tooltip: l10n.copyLink,
            copiedTooltip: l10n.copied,
          ),
      ],
    );
  }
}
