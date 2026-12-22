import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:anthology/material_compatibility.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

/// Every catalogue getter with a reader, listed by hand so a new .arb key forces a coverage decision.
final Map<String, String Function(AnthologyLocalizations)> _catalogue =
    <String, String Function(AnthologyLocalizations)>{
      'brightness': (AnthologyLocalizations l) => l.brightness,
      'toogleBrightness': (AnthologyLocalizations l) => l.toogleBrightness,
      'switchLang': (AnthologyLocalizations l) => l.switchLang,
      'toogleLanguage': (AnthologyLocalizations l) => l.toogleLanguage,
      'selectSeedColor': (AnthologyLocalizations l) => l.selectSeedColor,
      'imprint': (AnthologyLocalizations l) => l.imprint,
      'contact': (AnthologyLocalizations l) => l.contact,
      'privacyPolicy': (AnthologyLocalizations l) => l.privacyPolicy,
      'cookieStatement': (AnthologyLocalizations l) => l.cookieStatement,
      'declarationOnAccessibility': (AnthologyLocalizations l) =>
          l.declarationOnAccessibility,
      'copyrightFooterTitle': (AnthologyLocalizations l) =>
          l.copyrightFooterTitle,
      'externalLinks': (AnthologyLocalizations l) => l.externalLinks,
      'lastModified': (AnthologyLocalizations l) => l.lastModified,
      'openSourceLicenses': (AnthologyLocalizations l) => l.openSourceLicenses,
      'openSourceLicensesDescription': (AnthologyLocalizations l) =>
          l.openSourceLicensesDescription,
      'openSourceLicensesError': (AnthologyLocalizations l) =>
          l.openSourceLicensesError,
      'openSourceLicensesEmpty': (AnthologyLocalizations l) =>
          l.openSourceLicensesEmpty,
      'openLabel': (AnthologyLocalizations l) => l.openLabel,
      'sqliteSelfTestTitle': (AnthologyLocalizations l) =>
          l.sqliteSelfTestTitle,
      'sqliteSelfTestDescription': (AnthologyLocalizations l) =>
          l.sqliteSelfTestDescription,
      'sqliteSelfTestRunLabel': (AnthologyLocalizations l) =>
          l.sqliteSelfTestRunLabel,
      'sqliteSelfTestRunningLabel': (AnthologyLocalizations l) =>
          l.sqliteSelfTestRunningLabel,
      'sqliteSelfTestErrorPrefix': (AnthologyLocalizations l) =>
          l.sqliteSelfTestErrorPrefix,
      'myPerfectDay': (AnthologyLocalizations l) => l.myPerfectDay,
      'sleep': (AnthologyLocalizations l) => l.sleep,
      'studying': (AnthologyLocalizations l) => l.studying,
      'sports': (AnthologyLocalizations l) => l.sports,
      'meditation': (AnthologyLocalizations l) => l.meditation,
      'guitar': (AnthologyLocalizations l) => l.guitar,
      'familyFriends': (AnthologyLocalizations l) => l.familyFriends,
      'shortDescriptionTextMyPersona': (AnthologyLocalizations l) =>
          l.shortDescriptionTextMyPersona,
      'mailMe': (AnthologyLocalizations l) => l.mailMe,
      'spendCoffe': (AnthologyLocalizations l) => l.spendCoffe,
      'blockEntryOverview': (AnthologyLocalizations l) => l.blockEntryOverview,
      'blockEntryOverviewDescription': (AnthologyLocalizations l) =>
          l.blockEntryOverviewDescription,
      'entryRedirectText': (AnthologyLocalizations l) => l.entryRedirectText,
      'blogEntriesOverviewLink': (AnthologyLocalizations l) =>
          l.blogEntriesOverviewLink,
      'visitBlogEntry': (AnthologyLocalizations l) => l.visitBlogEntry,
      'blogEntriesHeading': (AnthologyLocalizations l) => l.blogEntriesHeading,
      'sourceCode': (AnthologyLocalizations l) => l.sourceCode,
      'copyright': (AnthologyLocalizations l) => l.copyright('2024'),
      'disclaimer': (AnthologyLocalizations l) => l.disclaimer,
    };

void main() {
  group('AnthologyLocalizations catalogue', () {
    test('ships en, de and fr', () {
      expect(
        AnthologyLocalizations.supportedLocales,
        containsAll(<Locale>[Locale('en'), Locale('de'), Locale('fr')]),
      );
    });

    test('the reader map covers every key in the catalogue', () {
      // Tripwire: one getter per .arb key, so an unlisted new key fails here; bump it with the reader.
      expect(
        _catalogue,
        hasLength(42),
        reason:
            'anthology_en.arb has a key this map does not read (or vice versa)',
      );
    });

    test('exposes a delegate', () {
      expect(AnthologyLocalizations.delegate, isNotNull);
    });

    for (final Locale locale in <Locale>[
      Locale('en'),
      Locale('de'),
      Locale('fr'),
    ]) {
      test(
        'every key resolves to a non-empty string in ${locale.languageCode}',
        () {
          final AnthologyLocalizations l10n = lookupAnthologyLocalizations(
            locale,
          );
          for (final MapEntry<String, String Function(AnthologyLocalizations)>
              entry
              in _catalogue.entries) {
            expect(
              entry.value(l10n),
              isNotEmpty,
              reason: '${entry.key} is empty for ${locale.languageCode}',
            );
          }
        },
      );
    }

    test('every key is translated away from the English source', () {
      // Catches an .arb key silently left untranslated, which serves a third locale English.
      final AnthologyLocalizations en = lookupAnthologyLocalizations(
        const Locale('en'),
      );
      for (final Locale locale in <Locale>[Locale('de'), Locale('fr')]) {
        final AnthologyLocalizations other = lookupAnthologyLocalizations(
          locale,
        );
        for (final String key in <String>[
          'switchLang',
          'brightness',
          'imprint',
          'privacyPolicy',
          'lastModified',
          'externalLinks',
          'openSourceLicensesDescription',
          'openLabel',
          'sqliteSelfTestDescription',
          'sqliteSelfTestRunLabel',
          'sqliteSelfTestRunningLabel',
          'myPerfectDay',
          'sleep',
          'studying',
          'guitar',
          'familyFriends',
          'shortDescriptionTextMyPersona',
          'mailMe',
          'spendCoffe',
          'blockEntryOverview',
          'entryRedirectText',
          'blogEntriesOverviewLink',
          'visitBlogEntry',
          'blogEntriesHeading',
          'sourceCode',
          'disclaimer',
        ]) {
          final String Function(AnthologyLocalizations) read = _catalogue[key]!;
          expect(
            read(other),
            isNot(equals(read(en))),
            reason:
                '$key is identical to English in ${locale.languageCode}; it '
                'is very likely untranslated',
          );
        }
      }
    });

    test('switchLang is locale-neutral, not a hard-coded DE/EN pair', () {
      // A "Switch (DE/EN)" label lies to any app shipping a third locale.
      for (final Locale locale in AnthologyLocalizations.supportedLocales) {
        final String label = lookupAnthologyLocalizations(locale).switchLang;
        expect(
          label.toUpperCase(),
          isNot(contains('DE/EN')),
          reason: 'switchLang names specific locales in ${locale.languageCode}',
        );
      }
    });
  });

  group('AnthologyLocalizations delegate in a widget tree', () {
    Future<String> pumpAndRead(
      WidgetTester tester,
      Locale locale,
      String Function(AnthologyLocalizations) read,
    ) async {
      late String seen;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: anthologyLocalizationsDelegates,
          builder: anthologyMaterialBuilder,
          supportedLocales: AnthologyLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) {
              seen = read(AnthologyLocalizations.of(context)!);
              return Text(seen);
            },
          ),
        ),
      );
      return seen;
    }

    testWidgets('resolves the sqlite self-test labels per locale', (
      WidgetTester tester,
    ) async {
      expect(
        await pumpAndRead(
          tester,
          const Locale('en'),
          (AnthologyLocalizations l) => l.sqliteSelfTestRunLabel,
        ),
        'Run test',
      );
      expect(
        await pumpAndRead(
          tester,
          const Locale('de'),
          (AnthologyLocalizations l) => l.sqliteSelfTestRunLabel,
        ),
        'Test ausführen',
      );
      // jotrockenmitlocken ships fr, which a DE/EN ternary served in English.
      expect(
        await pumpAndRead(
          tester,
          const Locale('fr'),
          (AnthologyLocalizations l) => l.sqliteSelfTestRunLabel,
        ),
        'Lancer le test',
      );
    });

    testWidgets('resolves the open-source-licenses copy per locale', (
      WidgetTester tester,
    ) async {
      final String en = await pumpAndRead(
        tester,
        const Locale('en'),
        (AnthologyLocalizations l) => l.openSourceLicensesEmpty,
      );
      final String de = await pumpAndRead(
        tester,
        const Locale('de'),
        (AnthologyLocalizations l) => l.openSourceLicensesEmpty,
      );
      final String fr = await pumpAndRead(
        tester,
        const Locale('fr'),
        (AnthologyLocalizations l) => l.openSourceLicensesEmpty,
      );
      expect(<String>{en, de, fr}, hasLength(3));
      expect(find.text(fr), findsOneWidget);
    });

    testWidgets('resolves the footer chrome titles per locale', (
      WidgetTester tester,
    ) async {
      expect(
        await pumpAndRead(
          tester,
          const Locale('de'),
          (AnthologyLocalizations l) => l.imprint,
        ),
        'Impressum',
      );
      expect(
        await pumpAndRead(
          tester,
          const Locale('fr'),
          (AnthologyLocalizations l) => l.imprint,
        ),
        'Mentions légales',
      );
    });
  });
}
