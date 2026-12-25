import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Widgets/Scroll/on_screen_tickers.dart';
import 'package:anthology/Decoration/hover_card.dart';
import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/locale_helpers.dart';

/// The orders the overview offers.
enum BlogOrder { newest, title }

/// Page listing every configured blog post as a card that opens it, newest first or by title.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp].
class BlockOverviewPage extends StatefulWidget {
  final AppAttributes appAttributes;
  final BlogDependentAppAttributes blogDependentAppAttributes;
  final Footer footer;
  const BlockOverviewPage({
    super.key,
    required this.appAttributes,
    required this.footer,
    required this.blogDependentAppAttributes,
  });

  /// A `dd.MM.yyyy` date as written in the blog settings, or null when it is not one.
  static DateTime? parseDate(String text) {
    final List<String> parts = text.trim().split('.');
    if (parts.length != 3) return null;
    final int? day = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  /// [posts] in [order]; for equal dates the settings' order stays, and an unreadable date goes last.
  static List<BlogPageConfig> sorted(
    List<BlogPageConfig> posts,
    BlogOrder order,
    String Function(BlogPageConfig) title,
  ) {
    final List<(int, BlogPageConfig)> indexed = <(int, BlogPageConfig)>[
      for (int i = 0; i < posts.length; i++) (i, posts[i]),
    ];
    int compare((int, BlogPageConfig) a, (int, BlogPageConfig) b) {
      final int by = switch (order) {
        BlogOrder.title => title(
          a.$2,
        ).toLowerCase().compareTo(title(b.$2).toLowerCase()),
        BlogOrder.newest => () {
          final DateTime? da = parseDate(a.$2.lastModified);
          final DateTime? db = parseDate(b.$2.lastModified);
          if (da == null || db == null) {
            return (da == null ? 1 : 0) - (db == null ? 1 : 0);
          }
          return db.compareTo(da);
        }(),
      };
      return by != 0 ? by : a.$1.compareTo(b.$1);
    }

    return (indexed..sort(compare))
        .map(((int, BlogPageConfig) e) => e.$2)
        .toList();
  }

  @override
  State<StatefulWidget> createState() => BlockOverviewPageState();
}

class BlockOverviewPageState extends State<BlockOverviewPage> {
  BlogOrder _order = BlogOrder.newest;

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final bool german = isGermanLocale(context);
    String title(BlogPageConfig c) =>
        german ? c.shortDescriptionDE : c.shortDescriptionEN;
    final List<BlogPageConfig> posts = BlockOverviewPage.sorted(
      widget.blogDependentAppAttributes.blockSettings,
      _order,
      title,
    );
    return ContentPage(
      appAttributes: widget.appAttributes,
      footer: widget.footer,
      title: l10n.blockEntryOverview,
      intro: '${l10n.blockEntryOverviewDescription} 😺',
      builder: (BuildContext context, bool wide) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SegmentedButton<BlogOrder>(
            showSelectedIcon: false,
            segments: <ButtonSegment<BlogOrder>>[
              ButtonSegment<BlogOrder>(
                value: BlogOrder.newest,
                label: Text(l10n.sortNewest),
                icon: const Icon(Icons.schedule),
              ),
              ButtonSegment<BlogOrder>(
                value: BlogOrder.title,
                label: Text(l10n.sortByTitle),
                icon: const Icon(Icons.sort_by_alpha),
              ),
            ],
            selected: <BlogOrder>{_order},
            onSelectionChanged: (Set<BlogOrder> s) =>
                setState(() => _order = s.first),
          ),
          const SizedBox(height: 24),
          for (final BlogPageConfig post in posts) ...<Widget>[
            _PostCard(
              key: ValueKey<String>(post.routingName),
              post: post,
              title: title(post),
              readMore: l10n.entryRedirectText,
              wide: wide,
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    super.key,
    required this.post,
    required this.title,
    required this.readMore,
    required this.wide,
  });

  final BlogPageConfig post;
  final String title;
  final String readMore;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget picture = ClipRRect(
      borderRadius: kataglyphisCorners,
      // Several thumbnails are animated: one built below the screen would keep the page drawing.
      child: OnScreenTickers(
        child: SizedAssetImage(
          post.landingPageEntryImagePath,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    );
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          post.lastModified,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              readMore,
              style: text.labelLarge?.copyWith(color: scheme.primary),
            ),
            const SizedBox(width: 6),
            Icon(Icons.arrow_forward, size: 18, color: scheme.primary),
          ],
        ),
      ],
    );
    return HoverCard(
      padding: const EdgeInsets.all(16),
      onTap: () => context.go(post.routingName),
      child: Semantics(
        link: true,
        child: wide
            ? Row(
                children: <Widget>[
                  SizedBox(width: 200, height: 120, child: picture),
                  const SizedBox(width: 24),
                  Expanded(child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AspectRatio(aspectRatio: 16 / 9, child: picture),
                  const SizedBox(height: 16),
                  details,
                ],
              ),
      ),
    );
  }
}
