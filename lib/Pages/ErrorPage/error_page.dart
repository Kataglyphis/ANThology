import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Pages/ErrorPage/error_page_widget.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/stateful_branch_info_provider.dart';
import 'package:anthology/Routing/closest_route.dart';
import 'package:anthology/Routing/screen_configurations.dart';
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
  /// The page a mistyped address probably meant, from the path the router's redirect passed on.
  String? _meantRoute(BuildContext context) {
    final String? missed;
    try {
      missed = GoRouterState.of(context).uri.queryParameters['from'];
    } on GoError {
      return null;
    }
    if (missed == null || missed.isEmpty) return null;
    final ScreenConfigurations screens =
        widget.appAttributes.screenConfigurations;
    final Set<String> errorRoutes = <String>{
      for (final StatefulBranchInfoProvider page
          in screens.getErrorPagesConfig())
        page.getRoutingName(),
    };
    return closestRoute(missed, <String>[
      for (final String route in screens.getAllValidRoutes())
        if (!errorRoutes.contains(route)) route,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    final String? meant = _meantRoute(context);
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
              if (meant != null)
                FilledButton.icon(
                  onPressed: () => context.go(meant),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(l10n.didYouMean(meant)),
                ),
              // With a suggestion it is the second choice, so it steps down a level.
              (meant == null ? FilledButton.new : FilledButton.tonal)(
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
