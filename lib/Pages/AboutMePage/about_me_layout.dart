import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/AboutMePage/Widgets/about_me_table.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/user_settings.dart';

/// Who runs an app: the portrait and the contact beside [facts], above them on a narrow screen.
/// Requires [AnthologyLocalizations.delegate] on the enclosing [MaterialApp].
class AboutMeLayout extends StatelessWidget {
  const AboutMeLayout({
    super.key,
    required this.appAttributes,
    required this.footer,
    required this.facts,
    this.links = const <Widget>[],
  });

  final AppAttributes appAttributes;
  final Footer footer;

  /// What the app tells about the person, one under the other: skills, charts.
  final List<Widget> facts;

  /// What stands beside the mail button, such as a button to the person's blog.
  final List<Widget> links;

  @override
  Widget build(BuildContext context) => ContentPage(
    appAttributes: appAttributes,
    footer: footer,
    builder: (BuildContext context, bool wide) => AboutMeColumns(
      userSettings: appAttributes.userSettings,
      wide: wide,
      facts: facts,
      links: links,
    ),
  );
}

/// What [AboutMeLayout] puts on its page, for an app that brings a page of its own.
class AboutMeColumns extends StatelessWidget {
  const AboutMeColumns({
    super.key,
    required this.userSettings,
    required this.wide,
    required this.facts,
    this.links = const <Widget>[],
  });

  final UserSettings userSettings;

  /// Whether [facts] stand beside the person instead of below.
  final bool wide;

  /// What the app tells about the person, one under the other: skills, charts.
  final List<Widget> facts;

  /// What stands beside the mail button, such as a button to the person's blog.
  final List<Widget> links;

  @override
  Widget build(BuildContext context) {
    final Widget person = AboutMeTable(
      userSettings: userSettings,
      links: links,
    );
    final Widget facts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 40,
      children: this.facts,
    );
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 2, child: person),
              const SizedBox(width: 64),
              Expanded(flex: 3, child: facts),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[person, const SizedBox(height: 48), facts],
          );
  }
}
