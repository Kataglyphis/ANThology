import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/LandingPage/blog_entries.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// The app's posts as [BlogEntries], then the way to the overview that sorts them.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp].
class LandingPage extends StatelessWidget {
  const LandingPage({
    super.key,
    required this.appAttributes,
    required this.footer,
    required this.blogDependentAppAttributes,
  });

  final AppAttributes appAttributes;
  final BlogDependentAppAttributes blogDependentAppAttributes;
  final Footer footer;

  @override
  Widget build(BuildContext context) {
    final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
    return ContentPage(
      appAttributes: appAttributes,
      footer: footer,
      title: l10n.blogEntriesHeading,
      builder: (BuildContext context, bool wide) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: <Widget>[
          BlogEntries(
            entries: blogDependentAppAttributes
                .blogDependentScreenConfigurations
                .getBlogPagesConfig(),
            wide: wide,
            gitHub:
                appAttributes.userSettings.socialMediaLinksConfig?['GitHub'],
          ),
          TextButton(
            onPressed: () => context.go('/blockEntries'),
            child: Text(l10n.blogEntriesOverviewLink),
          ),
        ],
      ),
    );
  }
}
