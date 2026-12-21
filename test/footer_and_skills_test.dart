// A browser test serves no asset to rootBundle, so the real Roboto in setUpAll loads on the VM only.
@TestOn('vm')
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:anthology/material_compatibility.dart';
import 'package:anthology/Pages/Footer/default_footer_config.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/SocialMedia/Settings/social_media_settings.dart';
import 'package:anthology/Widgets/skill_table.dart';
import 'package:anthology/user_settings.dart';

/// Serves one skills JSON under any key, so SkillTable reads it without the real asset bundle.
class _SkillsBundle extends CachingAssetBundle {
  _SkillsBundle(this.json);

  final String json;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(utf8.encode(json));
}

UserSettings _user() => UserSettings(
  socialMediaLinksConfig: const {},
  businessEmail: 'someone@example.org',
  myQuotation: '',
  firstName: 'Some',
  lastName: 'One',
  aboutMeFileDe: 'skills.json',
  aboutMeFileEn: 'skills.json',
  assetPathImgOfMe: '',
);

/// A footer page with only a heading, enough for the footer to lay out its links.
class _FooterPage extends FooterPageConfig {
  _FooterPage(this.heading);

  final String heading;

  @override
  String getHeading(BuildContext context) => heading;

  @override
  String getFilePathEn() => '';

  @override
  String getFilePathDe() => '';

  @override
  String getRoutingName() => '/${heading.hashCode}';
}

/// OmniAccelerANT's seven footer pages, German being the longest; four rows on a desktop.
final List<FooterPageConfig> _footerPages = <FooterPageConfig>[
  for (final String heading in <String>[
    'Impressum',
    'Kontakt',
    'Datenschutz',
    'Cookie Erklärung',
    'Erklärung zur Barrierefreiheit',
    'Urheberrecht',
    'Open-Source-Lizenzen',
  ])
    _FooterPage(heading),
];

/// The real Roboto, so text measures as in an app: the test font's square glyphs overflow rows real text fits.
Future<void> _loadRoboto() async {
  final FontLoader roboto = FontLoader('Roboto');
  for (final String face in <String>['Regular', 'Medium', 'Bold']) {
    roboto.addFont(rootBundle.load('assets/fonts/Roboto/Roboto-$face.ttf'));
  }
  await roboto.load();
}

UserSettings _userWithLinks() => UserSettings(
  socialMediaLinksConfig: <String, ExternalLinkConfig>{
    'GitHub': ExternalLinkConfig(host: 'github.com', path: '/Kataglyphis'),
    'X': ExternalLinkConfig(host: 'x.com', path: '/someone'),
  },
  businessEmail: 'someone@example.org',
  myQuotation: '',
  firstName: 'Some',
  lastName: 'One',
  aboutMeFileDe: 'skills.json',
  aboutMeFileEn: 'skills.json',
  assetPathImgOfMe: '',
);

Future<void> _pumpSkills(
  WidgetTester tester,
  double width, {
  Map<String, List<String>> skills = const <String, List<String>>{
    'Programmiersprachen (umfangreiche Erfahrung in Projekten)': <String>[
      'C++',
      'Rust',
    ],
  },
}) async {
  tester.view.physicalSize = Size(width, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SkillTable(
            userSettings: _user(),
            aboutMeFile: 'skills.json',
            assetBundle: _SkillsBundle(jsonEncode(skills)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadRoboto);

  testWidgets(
    'the skill search keeps matching skills, or a matching group whole',
    (WidgetTester tester) async {
      await _pumpSkills(
        tester,
        1000,
        skills: <String, List<String>>{
          'Programmiersprachen': <String>['C++', 'Rust'],
          'Datenbanken': <String>['MySQL', 'SQLite', 'MongoDB'],
        },
      );
      await tester.enterText(find.byType(TextField), 'sql');
      await tester.pump();
      expect(find.text('MySQL'), findsOneWidget);
      expect(find.text('SQLite'), findsOneWidget);
      expect(find.text('MongoDB'), findsNothing);
      expect(find.text('Programmiersprachen'), findsNothing);

      await tester.enterText(find.byType(TextField), 'daten');
      await tester.pump();
      expect(find.text('MongoDB'), findsOneWidget);
      expect(find.text('Rust'), findsNothing);

      await tester.enterText(find.byType(TextField), 'cobol');
      await tester.pump();
      expect(find.text('Nothing matches.'), findsOneWidget);
    },
  );

  test('the copyright runs from 2024 to the current year', () {
    expect(copyrightYears(DateTime(2024, 6)), '2024');
    expect(copyrightYears(DateTime(2026, 10, 12)), '2024–2026');
  });

  test('the social icons stay a const map', () {
    // Icon tree shaking keeps only glyphs it finds in constants: as a final map, six of the seven were stripped.
    expect(
      () => socialMediaIcons['X'] = FontAwesomeIcons.github,
      throwsUnsupportedError,
    );
  });

  // The desktop footer puts this section in a Row of unbounded width, where a Flexible cannot lay out; 200 % text makes that row wider than a desktop, 150 % a phone's links.
  for (final (double width, double textScale) in <(double, double)>[
    (1280, 1),
    (1280, 2),
    (360, 1),
    (360, 1.5),
  ]) {
    testWidgets(
      'the footer lays out at $width px, text x$textScale, icons and liability text included',
      (WidgetTester tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: anthologyLocalizationsDelegates,
            builder: anthologyMaterialBuilder,
            supportedLocales: AnthologyLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Footer(
                  footerPagesConfigs: _footerPages,
                  userSettings: _userWithLinks(),
                  footerConfig: DefaultFooterConfig(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(FaIcon), findsNWidgets(2));
        expect(find.textContaining('Copyright © '), findsOneWidget);
        expect(find.text('Open-Source-Lizenzen'), findsOneWidget);
      },
    );
  }

  // The wide footer is the bottom bar under a scrolled page, so a line of text is often cut at its top edge.
  for (final Brightness brightness in Brightness.values) {
    for (final (String name, double fontSize, double lineHeight)
        in <(String, double, double)>[
          ('body', 14, 1.43),
          ('quotation', 16, 1.55),
        ]) {
      testWidgets(
        'the wide footer meets the tap-target and contrast guidelines under a $name line cut at its edge, ${brightness.name}',
        (WidgetTester tester) async {
          tester.view.physicalSize = const Size(1280, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final SemanticsHandle semantics = tester.ensureSemantics();
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: anthologyLocalizationsDelegates,
              builder: anthologyMaterialBuilder,
              supportedLocales: AnthologyLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: ThemeData(brightness: brightness, fontFamily: 'Roboto'),
              home: Scaffold(
                bottomNavigationBar: Footer(
                  footerPagesConfigs: _footerPages,
                  userSettings: _userWithLinks(),
                  footerConfig: DefaultFooterConfig(),
                ),
                body: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints page) =>
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            // The line's centre one pixel above the footer, so it still counts as on screen.
                            SizedBox(
                              height:
                                  page.maxHeight -
                                  fontSize * lineHeight / 2 -
                                  1,
                            ),
                            Text(
                              'basic knowledge and personal experience in projects',
                              style: TextStyle(
                                fontSize: fontSize,
                                height: lineHeight,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 400),
                          ],
                        ),
                      ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final AccessibilityGuideline guideline
              in <AccessibilityGuideline>[
                androidTapTargetGuideline,
                iOSTapTargetGuideline,
                labeledTapTargetGuideline,
                textContrastGuideline,
              ]) {
            await expectLater(tester, meetsGuideline(guideline));
          }
          semantics.dispose();
        },
      );
    }
  }

  testWidgets('on a phone each skill title stacks above its list', (
    WidgetTester tester,
  ) async {
    await _pumpSkills(tester, 360);
    expect(find.text('Programmiersprachen'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('C++')).dy,
      greaterThan(tester.getBottomLeft(find.text('Programmiersprachen')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a wide screen the skills stand beside their title', (
    WidgetTester tester,
  ) async {
    await _pumpSkills(tester, 1200);
    expect(
      tester.getTopLeft(find.text('C++')).dx,
      greaterThan(tester.getTopRight(find.text('Programmiersprachen')).dx),
    );
  });
}
