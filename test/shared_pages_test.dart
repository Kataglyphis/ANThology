import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:anthology/material_compatibility.dart';
import 'package:anthology/Pages/AboutMePage/Widgets/perfect_day_chart.dart';
import 'package:anthology/Pages/DataPage/BlockOverviewPage/block_entry.dart';
import 'package:anthology/Pages/ErrorPage/error_page_stateful_branch_info_provider.dart';
import 'package:anthology/Pages/ErrorPage/error_page_widget.dart';
import 'package:anthology/Pages/Footer/default_footer_config.dart';
import 'package:anthology/Pages/Footer/generic_footer_page_config.dart';
import 'package:anthology/Pages/Home/default_home_config.dart';
import 'package:anthology/Pages/Sqlite/sqlite_test_page_config.dart';
import 'package:anthology/Pages/generic_navbar_page_config.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// Pumps [read] inside a real Localizations scope for [locale].
Future<T> _pumpAndRead<T>(
  WidgetTester tester,
  Locale locale,
  T Function(BuildContext context) read,
) async {
  late T seen;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: anthologyLocalizationsDelegates,
      builder: anthologyMaterialBuilder,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      home: Builder(
        builder: (BuildContext context) {
          seen = read(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return seen;
}

String _imprint(BuildContext context) =>
    AnthologyLocalizations.of(context)!.imprint;

void main() {
  group('BlockEntry', () {
    test('renders its cells in table order', () {
      final BlockEntry entry = BlockEntry(title: 'T', date: 'D', comment: 'C');

      expect(entry.getCells(), <String>['T', 'D', 'C']);
    });
  });

  group('ErrorPage routing', () {
    test('the branch provider names the error route', () {
      expect(
        ErrorPageStatefulBranchInfoProvider().getRoutingName(),
        '/errorPage',
      );
    });

    test('the error widget is stateless', () {
      // Pins out the stateless-in-disguise StatefulWidget variant.
      expect(const ErrorPageWidget(), isA<StatelessWidget>());
    });
  });

  test('the SQLite self-test names its route', () {
    expect(const SqliteTestPageConfig().getRoutingName(), '/sqliteTest');
  });

  testWidgets('a rail page brings its icons, its route and a label', (
    WidgetTester tester,
  ) async {
    final GenericNavBarPageConfig config = GenericNavBarPageConfig(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      labelBuilder: _imprint,
      routingName: '/home',
    );
    final NavigationDestination destination = await _pumpAndRead(
      tester,
      const Locale('de'),
      config.getNavigationDestination,
    );
    expect(destination.label, 'Impressum');
    expect((destination.icon as Icon).icon, Icons.home_outlined);
    expect((destination.selectedIcon! as Icon).icon, Icons.home);
    expect(config.getRoutingName(), '/home');
  });

  testWidgets('a footer page brings its heading, its route and both texts', (
    WidgetTester tester,
  ) async {
    final GenericFooterPageConfig config = GenericFooterPageConfig(
      headingBuilder: _imprint,
      routingName: '/imprint',
      filePathDe: 'de.md',
      filePathEn: 'en.md',
    );
    expect(
      await _pumpAndRead(tester, const Locale('de'), config.getHeading),
      'Impressum',
    );
    expect(config.getRoutingName(), '/imprint');
    expect(config.getFilePathDe(), 'de.md');
    expect(config.getFilePathEn(), 'en.md');
  });

  testWidgets('the perfect day fills exactly 24 hours, the longest first', (
    WidgetTester tester,
  ) async {
    final List<(String, int)> day = await _pumpAndRead(
      tester,
      const Locale('en'),
      (BuildContext context) =>
          PerfectDay.activities(AnthologyLocalizations.of(context)!),
    );
    final List<int> hours = <int>[for (final (_, int h) in day) h];
    expect(hours.reduce((int a, int b) => a + b), 24);
    expect(hours, List<int>.of(hours)..sort((int a, int b) => b - a));
  });

  group('DefaultHomeConfig', () {
    testWidgets('labels the chrome buttons from the shared catalogue', (
      WidgetTester tester,
    ) async {
      final DefaultHomeConfig config = DefaultHomeConfig();

      final List<String?> de = await _pumpAndRead(tester, const Locale('de'), (
        BuildContext context,
      ) {
        final names = config.getButtonNames(context);
        return <String?>[names.brightness, names.language];
      });
      final List<String?> fr = await _pumpAndRead(tester, const Locale('fr'), (
        BuildContext context,
      ) {
        final names = config.getButtonNames(context);
        return <String?>[names.brightness, names.language];
      });

      expect(de[0], 'Wechsel Helligkeit');
      expect(de[1], 'Sprache');
      expect(fr[1], 'Langue');
      expect(fr[0], isNot(equals(de[0])));
    });
  });

  group('DefaultFooterConfig', () {
    testWidgets('builds the liability text out of the shared catalogue', (
      WidgetTester tester,
    ) async {
      final DefaultFooterConfig config = DefaultFooterConfig();

      final String fr = await _pumpAndRead(
        tester,
        const Locale('fr'),
        (BuildContext context) => config.getLiabilityText(context),
      );
      final String en = await _pumpAndRead(
        tester,
        const Locale('en'),
        (BuildContext context) => config.getLiabilityText(context),
      );

      expect(fr, contains('Avertissement'));
      expect(fr, contains('Jonas Heinle'));
      expect(en, contains('Copyright © ${copyrightYears(DateTime.now())} '));
      expect(en, isNot(equals(fr)));
      expect(fr.split('\n'), hasLength(greaterThan(1)));
    });

    testWidgets('external links default, but a consumer can replace them', (
      WidgetTester tester,
    ) async {
      final List<ExternalLinkConfig> mine = <ExternalLinkConfig>[
        ExternalLinkConfig(host: 'example.org', path: '/x'),
      ];

      final List<String> defaults = await _pumpAndRead(
        tester,
        const Locale('en'),
        (BuildContext context) => DefaultFooterConfig()
            .getExternalLinks(context)
            .map((ExternalLinkConfig l) => l.host)
            .toList(),
      );
      final List<String> overridden = await _pumpAndRead(
        tester,
        const Locale('en'),
        (BuildContext context) => DefaultFooterConfig(externalLinks: mine)
            .getExternalLinks(context)
            .map((ExternalLinkConfig l) => l.host)
            .toList(),
      );

      expect(defaults, hasLength(2));
      expect(overridden, <String>['example.org']);
    });
  });
}
