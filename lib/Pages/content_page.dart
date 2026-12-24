import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Widgets/Scroll/back_to_top.dart';
import 'package:anthology/Widgets/Scroll/reading_progress.dart';
import 'package:anthology/app_attributes.dart';
import 'package:material_ui/material_ui.dart';

/// A scrolling page of an app's own content: a title, an introduction, then whatever [builder] returns.
///
/// On a phone the [footer] ends the page; on wider screens the shell shows it under every page instead. A long page
/// offers a way [BackToTop].
class ContentPage extends StatelessWidget {
  const ContentPage({
    super.key,
    required this.appAttributes,
    required this.footer,
    required this.builder,
    this.title,
    this.intro,
    this.note,
    this.maxWidth = 1100,
    this.showProgress = false,
  });

  /// From this width on the page is wide: larger margins, and [builder] may put things side by side.
  static const double wideFrom = 900;

  final AppAttributes appAttributes;
  final Footer footer;

  /// Left out when what [builder] returns brings its own [PageHeader].
  final String? title;

  /// A short text under the title, kept to a readable line length.
  final String? intro;

  /// A quieter line under the introduction, such as the date of the data.
  final String? note;

  /// The widest the content gets; it stays at the leading edge.
  final double maxWidth;

  /// A bar along the top that shows how far down a long page the reader is; for articles.
  final bool showProgress;

  final Widget Function(BuildContext context, bool wide) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= wideFrom;
        final Widget page = BackToTop(
          child: ListView(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 56 : 24,
                  vertical: wide ? 48 : 28,
                ),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (title case final String title)
                          PageHeader(title: title, intro: intro, note: note),
                        builder(context, wide),
                      ],
                    ),
                  ),
                ),
              ),
              if (!appAttributes.appSettings.disableFooter &&
                  !appAttributes.showMediumSizeLayout &&
                  !appAttributes.showLargeSizeLayout)
                footer,
            ],
          ),
        );
        return showProgress ? ReadingProgress(child: page) : page;
      },
    );
  }
}

/// Whether a page's title takes the smaller size: a long German word in a display size is wider than a phone.
bool isNarrowForTitles(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 600;

/// What every page opens with: its title, a short introduction and a quieter note, then room for the content.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.intro, this.note});

  final String title;
  final String? intro;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme text = theme.textTheme;
    final bool narrow = isNarrowForTitles(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          // Its own node: merged into the page's text, it would not be a heading.
          container: true,
          header: true,
          child: Text(
            title,
            style: narrow ? text.headlineMedium : text.displayMedium,
          ),
        ),
        if (intro case final String intro) ...<Widget>[
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(intro, style: text.bodyLarge?.copyWith(height: 1.55)),
          ),
        ],
        if (note case final String note) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            note,
            style: text.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}
