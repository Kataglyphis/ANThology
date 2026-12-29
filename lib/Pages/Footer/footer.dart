import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:anthology/Decoration/row_divider.dart';
import 'package:anthology/Pages/Footer/footer_config.dart';
import 'package:anthology/Pages/Footer/Sections/footer_external_links.dart';
import 'package:anthology/Pages/Footer/Sections/footer_pages_text_buttons.dart';
import 'package:anthology/Pages/Footer/Sections/footer_social_icons_and_liability.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/SocialMedia/social_media_widgets.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/constants.dart';
import 'package:anthology/user_settings.dart';

class Footer extends StatefulWidget {
  const Footer({
    super.key,
    required this.footerPagesConfigs,
    required this.userSettings,
    required this.footerConfig,
    this.onOpenPage,
  });

  final List<FooterPageConfig> footerPagesConfigs;
  final FooterConfig footerConfig;
  final UserSettings userSettings;

  /// Opens a legal page by its route; the app's router does when null.
  final ValueChanged<String>? onOpenPage;

  @override
  State<StatefulWidget> createState() => FooterState();
}

class FooterState extends State<Footer> {
  @override
  Widget build(BuildContext context) {
    var currentWidth = MediaQuery.of(context).size.width;
    if (currentWidth < mediumWidthBreakpoint) {
      return Column(
        children: [
          rowDivider,
          FooterPagesTextButtons(
            footerPagesConfig: widget.footerPagesConfigs,
            onOpenPage: widget.onOpenPage,
          ),
          rowDivider,
          FooterSocialIconsAndLiability(
            footerConfig: widget.footerConfig,
            userSettings: widget.userSettings,
          ),
          rowDivider,
          FooterExternalLinks(
            footerConfig: widget.footerConfig,
            userSettings: widget.userSettings,
          ),
          rowDivider,
        ],
      );
    } else {
      return _WideFooter(footer: widget);
    }
  }
}

/// Two quiet lines: the footer is the Scaffold's bottom bar here and stays in view under every page.
class _WideFooter extends StatelessWidget {
  const _WideFooter({required this.footer});

  final Footer footer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ButtonStyle link = TextButton.styleFrom(
      minimumSize: const Size(0, 32),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      // The link looks 32 px tall, but a finger needs 48 px: padded adds the rest as hit area.
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );
    final String liability = footer.footerConfig
        .getLiabilityText(context)
        .replaceAll(RegExp(r'\s*\n\s*'), ' ');
    // A text line cut at this edge reaches half its height lower: on the rule, the contrast check takes the rule for the text.
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Padding(
          // The padded tap targets already give 8 px above and below each link.
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      children: <Widget>[
                        for (final FooterPageConfig page
                            in footer.footerPagesConfigs)
                          TextButton(
                            style: link,
                            onPressed: () => (footer.onOpenPage ?? context.go)(
                              page.getRoutingName(),
                            ),
                            child: Text(page.getHeading(context)),
                          ),
                      ],
                    ),
                  ),
                  SocialMediaWidgets(
                    size: 18,
                    socialMediaLinksConfig:
                        footer.userSettings.socialMediaLinksConfig!,
                  ),
                ],
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        liability,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  for (final ExternalLinkConfig site
                      in footer.footerConfig.getExternalLinks(context))
                    TextButton(
                      style: link,
                      onPressed: () => BrowserHelper.launchInBrowser(site),
                      child: Text(site.host),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
