import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Pages/ErrorPage/error_page_widget.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/app_attributes.dart';

/// Full page shown for an unroutable path: [ErrorPageWidget] under the app chrome.
class ErrorPage extends StatefulWidget {
  final AppAttributes appAttributes;
  final Footer footer;
  const ErrorPage({
    super.key,
    required this.appAttributes,
    required this.footer,
  });

  @override
  State<StatefulWidget> createState() => ErrorPageState();
}

class ErrorPageState extends State<ErrorPage> {
  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    return ContentPage(
      appAttributes: widget.appAttributes,
      footer: widget.footer,
      title: l10n.pageNotFound,
      intro: l10n.pageNotFoundHint,
      builder: (BuildContext context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              FilledButton(
                onPressed: () => context.go(
                  widget.appAttributes.screenConfigurations
                      .getNavRailPagesConfig()
                      .first
                      .getRoutingName(),
                ),
                child: Text(l10n.toStartPage),
              ),
              // A moved page is often one search away; only where the app has a palette to open.
              if (CommandPalette.isAvailable(context))
                OutlinedButton.icon(
                  onPressed: () => CommandPalette.open(context),
                  icon: const Icon(Icons.search),
                  label: Text(l10n.searchSite),
                ),
            ],
          ),
          const SizedBox(height: 32),
          const ErrorPageWidget(),
        ],
      ),
    );
  }
}
