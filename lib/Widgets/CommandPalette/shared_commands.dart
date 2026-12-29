import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Url/browser_helper.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/locale_helpers.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The shell's theme and language switches, so the palette works them too; [languages] are language codes in the
/// shell's order, the index [setLanguage] takes.
typedef PaletteSwitches = ({
  bool useLightMode,
  void Function(bool useLightMode) setLightMode,
  List<String> languages,
  void Function(int index) setLanguage,
});

/// Each language under its own name, as a reader looking for it would write it.
const Map<String, String> _languageNames = <String, String>{
  'de': 'Deutsch',
  'en': 'English',
  'fr': 'Français',
};

/// The icon and extra search words of the footer pages both apps show.
const Map<String, (IconData, List<String>)> _footerPages =
    <String, (IconData, List<String>)>{
      '/imprint': (Icons.gavel_outlined, <String>['impressum']),
      '/contact': (Icons.mail_outline, <String>['mail']),
      '/privacyPolicy': (Icons.shield_outlined, <String>[]),
      '/openSourceLicenses': (
        Icons.balance_outlined,
        <String>['licenses', 'lizenzen'],
      ),
    };

/// The palette's texts in the current language.
PaletteTexts sharedPaletteTexts(BuildContext context) {
  final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
  return PaletteTexts(hint: l10n.paletteHint, noMatch: l10n.paletteNoMatch);
}

/// The switches [attributes] carry; null until the shell has handed them over.
PaletteSwitches? paletteSwitches(AppAttributes? attributes) {
  final void Function(bool)? brightness = attributes?.handleBrightnessChange;
  final void Function(int)? language = attributes?.handleLanguageSelect;
  if (attributes == null || brightness == null || language == null) {
    return null;
  }
  return (
    useLightMode: attributes.useLightMode,
    setLightMode: brightness,
    languages: attributes.appSettings.supportedLocales ?? const <String>[],
    setLanguage: language,
  );
}

/// Goes to one of the app's pages; the route is its second line and matches a search.
PaletteCommand pageCommand(
  GoRouter router,
  String title,
  IconData icon,
  String route, [
  List<String> keywords = const <String>[],
]) => openCommand(router.go, title, icon, route, keywords);

/// [pageCommand] for an app without a [GoRouter]: [open] gets the route.
PaletteCommand openCommand(
  ValueChanged<String> open,
  String title,
  IconData icon,
  String route, [
  List<String> keywords = const <String>[],
]) => PaletteCommand(
  title: title,
  icon: icon,
  detail: route,
  keywords: keywords,
  run: () => open(route),
);

/// One command per blog post, in the order of [entries].
List<PaletteCommand> blogCommands(
  BuildContext context,
  GoRouter router,
  List<BlogPageConfig> entries,
) {
  final bool german = isGermanLocale(context);
  return <PaletteCommand>[
    for (final BlogPageConfig entry in entries)
      pageCommand(
        router,
        german ? entry.shortDescriptionDE : entry.shortDescriptionEN,
        Icons.science_outlined,
        entry.getRoutingName(),
        <String>['blog', entry.githubRepo],
      ),
  ];
}

/// One command per footer page, such as the imprint and the licences.
List<PaletteCommand> footerCommands(
  BuildContext context,
  GoRouter router,
  List<FooterPageConfig> pages,
) => legalCommands(context, router.go, pages);

/// [footerCommands] for an app without a [GoRouter]: [open] gets the page's route.
List<PaletteCommand> legalCommands(
  BuildContext context,
  ValueChanged<String> open,
  List<FooterPageConfig> pages,
) => <PaletteCommand>[
  for (final FooterPageConfig page in pages)
    openCommand(
      open,
      page.getHeading(context),
      _footerPages[page.getRoutingName()]?.$1 ?? Icons.article_outlined,
      page.getRoutingName(),
      _footerPages[page.getRoutingName()]?.$2 ?? const <String>[],
    ),
];

/// Opens the app's documentation site at [url].
PaletteCommand docsCommand(BuildContext context, String url) {
  final Uri docs = Uri.parse(url);
  return PaletteCommand(
    title: AnthologyLocalizations.of(context)!.documentation,
    icon: Icons.menu_book_outlined,
    detail: docs.host,
    keywords: const <String>['docs', 'doku'],
    run: () => BrowserHelper.open(docs),
  );
}

/// The other brightness and the other languages.
List<PaletteCommand> appearanceCommands(
  BuildContext context,
  PaletteSwitches switches,
) {
  final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
  return <PaletteCommand>[
    PaletteCommand(
      title: switches.useLightMode
          ? l10n.paletteDarkMode
          : l10n.paletteLightMode,
      icon: switches.useLightMode
          ? Icons.dark_mode_outlined
          : Icons.light_mode_outlined,
      keywords: const <String>[
        'theme',
        'design',
        'dark',
        'light',
        'dunkel',
        'hell',
        'sombre',
        'clair',
      ],
      run: () => switches.setLightMode(!switches.useLightMode),
    ),
    for (final (int index, String code) in switches.languages.indexed)
      if (code != Localizations.localeOf(context).languageCode)
        PaletteCommand(
          title: _languageNames[code] ?? code.toUpperCase(),
          icon: Icons.translate,
          detail: l10n.paletteLanguage,
          keywords: <String>[code, 'language', 'sprache', 'langue'],
          run: () => switches.setLanguage(index),
        ),
  ];
}

/// One command per profile in [links], opened in the browser.
List<PaletteCommand> profileCommands(
  BuildContext context,
  Map<String, ExternalLinkConfig> links,
) {
  final AnthologyLocalizations l10n = AnthologyLocalizations.of(context)!;
  return <PaletteCommand>[
    for (final MapEntry<String, ExternalLinkConfig> link in links.entries)
      PaletteCommand(
        title: l10n.paletteOpenProfile(link.key),
        icon: Icons.open_in_new,
        detail:
            link.value.host +
            (link.value.path.startsWith('/') ? '' : '/') +
            link.value.path,
        keywords: <String>[link.key, 'link'],
        run: () => BrowserHelper.launchInBrowser(link.value),
      ),
  ];
}
