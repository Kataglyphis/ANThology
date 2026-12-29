import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/Pages/Footer/default_footer_pages.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Pages/Footer/open_source_licenses_page.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// One of the footer's legal texts by its route, in the page's language.
class LegalTextControl extends StatelessWidget {
  const LegalTextControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) {
    final String? route = control.getString('route');
    final FooterPageConfig? page = defaultFooterPageConfigs()
        .where((FooterPageConfig one) => one.getRoutingName() == route)
        .firstOrNull;
    return LayoutControl(
      control: control,
      child: switch (page) {
        _ when route == openSourceLicensesRoute => _licenses(context),
        final FooterPageConfig page => MarkdownFilePage(
          currentLocale: Localizations.localeOf(context),
          filePathDe: page.getFilePathDe(),
          filePathEn: page.getFilePathEn(),
          useLightMode: Theme.of(context).brightness == Brightness.light,
        ),
        null => const SizedBox.shrink(),
      },
    );
  }

  static Widget _licenses(BuildContext context) {
    final AnthologyLocalizations words = AnthologyLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PageHeader(
          title: words.openSourceLicenses,
          intro: words.openSourceLicensesDescription,
        ),
        const LicenseList(),
      ],
    );
  }
}
