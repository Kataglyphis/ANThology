import 'package:anthology/Pages/Footer/default_footer_pages.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/CommandPalette/shared_commands.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'support/url_launches.dart';

void main() {
  late GoRouter router;
  late BuildContext context;

  Future<void> pump(WidgetTester tester, String language) async {
    router = GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext c, _) {
            context = c;
            return const SizedBox();
          },
        ),
        GoRoute(path: '/imprint', builder: (_, _) => const Text('imprint')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: Locale(language),
        localizationsDelegates: anthologyLocalizationsDelegates,
        supportedLocales: AnthologyLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the footer pages are found by name and open', (tester) async {
    await pump(tester, 'de');
    final List<PaletteCommand> commands = footerCommands(
      context,
      router,
      defaultFooterPageConfigs(),
    );
    expect(commands.map((c) => c.detail), <String>[
      for (final page in defaultFooterPageConfigs()) page.getRoutingName(),
    ]);
    filterCommands(commands, 'impressum').first.run();
    await tester.pumpAndSettle();
    expect(find.text('imprint'), findsOneWidget);
  });

  testWidgets('the documentation opens at its whole address', (tester) async {
    final List<String> opened = recordUrlLaunches(tester);
    await pump(tester, 'en');
    const String url = 'https://docs.example.com/start/?v=2#first';
    final PaletteCommand docs = docsCommand(context, url);
    expect(docs.detail, 'docs.example.com');
    docs.run();
    await tester.pumpAndSettle();
    expect(opened, <String>[url]);
  });

  testWidgets('the switches offer the other brightness and languages', (
    tester,
  ) async {
    await pump(tester, 'en');
    for (final (bool light, String title) in <(bool, String)>[
      (true, 'Switch to dark mode'),
      (false, 'Switch to light mode'),
    ]) {
      final List<Object> calls = <Object>[];
      final List<PaletteCommand> commands = appearanceCommands(context, (
        useLightMode: light,
        setLightMode: calls.add,
        languages: const <String>['de', 'en', 'fr'],
        setLanguage: calls.add,
      ));
      expect(commands.map((c) => c.title), <String>[
        title,
        'Deutsch',
        'Français',
      ]);
      commands.first.run();
      commands.last.run();
      expect(calls, <Object>[!light, 2]);
    }
    expect(paletteSwitches(null), isNull);
  });

  testWidgets(
    'a profile shows its address, and the texts follow the language',
    (tester) async {
      await pump(tester, 'de');
      final PaletteCommand profile = profileCommands(
        context,
        <String, ExternalLinkConfig>{
          'GitHub': ExternalLinkConfig(host: 'github.com', path: 'Kataglyphis'),
        },
      ).single;
      expect(profile.title, 'GitHub öffnen');
      expect(profile.detail, 'github.com/Kataglyphis');
      expect(sharedPaletteTexts(context).noMatch('x'), 'Nichts passt zu „x“.');
    },
  );
}
