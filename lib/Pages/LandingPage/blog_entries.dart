import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Decoration/hover_card.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_tile.dart';
import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Pages/post_meta.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/Widgets/Motion/hover_zoom.dart';
import 'package:anthology/Widgets/Scroll/load_when_near.dart';
import 'package:anthology/Widgets/Scroll/on_screen_tickers.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/locale_helpers.dart';

/// The blog's posts one under the other, each a card with its picture, its date and reading time, its source and its file.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp].
class BlogEntries extends StatelessWidget {
  const BlogEntries({
    super.key,
    required this.entries,
    required this.wide,
    this.gitHub,
  });

  final List<BlogPageConfig> entries;

  /// The picture beside the text instead of above it.
  final bool wide;

  /// The account the posts' repositories belong to; without one the cards have no source button.
  final ExternalLinkConfig? gitHub;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 20,
    children: <Widget>[
      for (final BlogPageConfig entry in entries)
        _BlogEntry(
          entry: entry,
          wide: wide,
          repo: switch (gitHub) {
            final ExternalLinkConfig account => ExternalLinkConfig(
              host: account.host,
              path: account.path + entry.githubRepo,
            ),
            null => null,
          },
        ),
    ],
  );
}

class _BlogEntry extends StatelessWidget {
  const _BlogEntry({required this.entry, required this.wide, this.repo});

  final BlogPageConfig entry;
  final bool wide;
  final ExternalLinkConfig? repo;

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String label = localizedValue(
      context,
      de: entry.shortDescriptionDE,
      en: entry.shortDescriptionEN,
    );
    final Widget image = ClipRRect(
      borderRadius: kataglyphisCorners,
      child: AspectRatio(
        aspectRatio: 16 / 10,
        // An animated entry just below a laptop's screen kept the page drawing 13 frames a second.
        child: OnScreenTickers(
          // Most of the first visit's pictures by weight; fetched when the reader nears them.
          child: LoadWhenNear(
            child: HoverZoom(
              child: SizedAssetImage(
                entry.landingPageEntryImagePath,
                fit: BoxFit.cover,
                semanticLabel: entry.landingPageEntryImageCaptioning,
              ),
            ),
          ),
        ),
      ),
    );
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          onTap: () => context.go(entry.getRoutingName()),
          borderRadius: kataglyphisCorners,
          // With the text 48 px and more: the smallest target a finger hits.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(label, style: text.headlineMedium),
          ),
        ),
        PostMeta(lastModified: entry.lastModified, filePath: entry.filePath),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.tonalIcon(
              onPressed: () => context.go(entry.getRoutingName()),
              icon: const Icon(Icons.arrow_forward, size: 18),
              iconAlignment: IconAlignment.end,
              label: Text(l10n.visitBlogEntry),
            ),
            if (repo case final ExternalLinkConfig repo)
              TextButton.icon(
                onPressed: () => BrowserHelper.launchInBrowser(repo),
                icon: const FaIcon(FontAwesomeIcons.github, size: 18),
                label: Text(l10n.sourceCode),
              ),
          ],
        ),
        const SizedBox(height: 8),
        // Its own row, at most 320 wide: in the Wrap a fixed width overflowed a phone at double text size.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: FileTile(
            currentDocument: File(
              title: entry.fileTitle,
              additionalInfo: entry.fileAdditionalInfo,
              baseDir: entry.fileBaseDir,
            ),
          ),
        ),
        if (entry.landingPageEntryImageCaptioning case final String source)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              source,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
    return HoverCard(
      padding: EdgeInsets.all(wide ? 28 : 16),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(width: 320, child: image),
                const SizedBox(width: 40),
                Expanded(child: details),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[image, const SizedBox(height: 16), details],
            ),
    );
  }
}
