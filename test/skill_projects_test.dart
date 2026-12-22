// A browser test serves no asset to rootBundle, so the real Roboto in setUpAll loads on the VM only.
@TestOn('vm')
library;

import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Testing/real_fonts.dart';
import 'package:anthology/Widgets/skill_chip.dart';
import 'package:anthology/Widgets/skill_table.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology/user_settings.dart';

/// Serves one skills JSON under any key.
class _SkillsBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(
    utf8.encode(
      jsonEncode(<String, List<String>>{
        'Languages': <String>['C++', 'Rust', 'Haskell'],
        'Other': <String>['jQuery', 'Express'],
      }),
    ),
  );
}

final List<String> _opened = <String>[];

List<SkillProject> _projectsOf(String skill) => <SkillProject>[
  for (final String name in switch (skill) {
    'C++' => <String>['Renderer', 'Engine'],
    'Rust' => <String>['Crab'],
    _ => <String>[],
  })
    SkillProject(
      name: name,
      description: 'All about $name',
      onOpen: () => _opened.add(name),
    ),
];

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(1000, 900),
  Locale locale = const Locale('en'),
  double textScale = 1,
  double left = 0,
  TargetPlatform platform = TargetPlatform.linux,
}) async {
  _opened.clear();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: anthologyLocalizationsDelegates,
      builder: anthologyMaterialBuilder,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      locale: locale,
      theme: ThemeData(
        fontFamily: 'packages/anthology/Roboto',
        platform: platform,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.only(left: left),
          child: Column(
            children: <Widget>[
              SkillTable(
                userSettings: UserSettings(
                  socialMediaLinksConfig: const {},
                  businessEmail: 'someone@example.org',
                  myQuotation: '',
                  firstName: 'Some',
                  lastName: 'One',
                  aboutMeFileDe: 'skills.json',
                  aboutMeFileEn: 'skills.json',
                  assetPathImgOfMe: '',
                ),
                aboutMeFile: 'skills.json',
                assetBundle: _SkillsBundle(),
                projectsOf: _projectsOf,
              ),
              const SizedBox(height: 1500),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final TestGesture mouse = await tester.createGesture(
    kind: PointerDeviceKind.mouse,
  );
  await mouse.addPointer(location: const Offset(990, 890));
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Rests the mouse at [at] for as long as a visitor would.
Future<void> _rest(WidgetTester tester, TestGesture mouse, Offset at) async {
  await mouse.moveTo(at);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAnthologyFonts);

  testWidgets('a resting mouse opens the card, and a click opens the project', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    expect(find.byIcon(Icons.arrow_outward), findsNWidgets(2));
    final TestGesture mouse = await _mouse(tester);

    await _rest(tester, mouse, tester.getCenter(find.text('C++')));
    expect(find.text('Projects with C++'), findsOneWidget);
    expect(find.text('All about Renderer'), findsOneWidget);
    expect(find.text('Engine'), findsOneWidget);

    // The way from the chip to the card crosses a gap, and the card stays.
    final double gap =
        tester.getTopLeft(find.text('Projects with C++')).dy - 12;
    await mouse.moveTo(Offset(tester.getCenter(find.text('C++')).dx, gap));
    await tester.pump(const Duration(milliseconds: 200));
    await _rest(tester, mouse, tester.getCenter(find.text('Engine')));
    expect(find.text('Projects with C++'), findsOneWidget);
    await mouse.down(tester.getCenter(find.text('Engine')));
    await mouse.up();
    // At once: a browser lets only the click itself open a new tab.
    expect(_opened, <String>['Engine']);
    await tester.pumpAndSettle();
    expect(find.text('Projects with C++'), findsNothing);
  });

  testWidgets('leaving closes the card, and the next skill replaces it', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final TestGesture mouse = await _mouse(tester);
    await _rest(tester, mouse, tester.getCenter(find.text('C++')));
    await mouse.moveTo(tester.getCenter(find.text('Rust')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('Projects with Rust'), findsOneWidget);
    // Sooner than leaving alone would close it, so two cards never overlap for long.
    await tester.pump(const Duration(milliseconds: 160));
    expect(find.text('Projects with C++'), findsNothing);
    await tester.pumpAndSettle();

    await _rest(tester, mouse, const Offset(990, 890));
    expect(find.text('Projects with Rust'), findsNothing);
  });

  testWidgets('a mouse that passes by opens nothing, nor does scrolling', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final TestGesture mouse = await _mouse(tester);
    final Offset chip = tester.getCenter(find.text('C++'));
    await mouse.moveTo(chip);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(find.text('Projects with C++'), findsNothing);
    await _rest(tester, mouse, const Offset(990, 890));
    expect(find.text('Projects with C++'), findsNothing);

    // The page scrolls the skill under a resting mouse.
    await _rest(tester, mouse, chip + const Offset(0, -40));
    final ScrollableState page = tester.state(find.byType(Scrollable).first);
    page.position.jumpTo(40);
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('C++')), chip + const Offset(0, -40));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Projects with C++'), findsNothing);
    await _rest(tester, mouse, chip + const Offset(2, -40));
    expect(find.text('Projects with C++'), findsOneWidget);
  });

  for (final (String where, Size size, double left)
      in const <(String, Size, double)>[
        ('on a phone', Size(360, 800), 0),
        ('at the right edge of a wide screen', Size(1000, 900), 740),
      ]) {
    testWidgets('$where the card stays under its skill, off the edge', (
      WidgetTester tester,
    ) async {
      await _pump(tester, size: size, left: left);
      await tester.tap(find.text('Rust'));
      await tester.pumpAndSettle();
      final Rect card = tester.getRect(
        find
            .ancestor(
              of: find.text('Projects with Rust'),
              matching: find.byType(Material),
            )
            .first,
      );
      final Rect skill = tester.getRect(find.text('Rust'));
      expect(card.right, size.width - 16);
      expect(card.left, greaterThanOrEqualTo(16));
      expect(card.left, lessThan(skill.left));
      expect(card.top, inInclusiveRange(skill.bottom, skill.bottom + 16));
    });
  }

  testWidgets('typing in the search closes the card, and it opens again', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final TestGesture mouse = await _mouse(tester);
    await _rest(tester, mouse, tester.getCenter(find.text('C++')));
    expect(find.text('Projects with C++'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'hask');
    await tester.pumpAndSettle();
    expect(find.text('Projects with C++'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await _rest(
      tester,
      mouse,
      tester.getCenter(find.text('C++')) + const Offset(3, 0),
    );
    expect(find.text('Projects with C++'), findsOneWidget);
  });

  testWidgets('a skill without a project stays a plain tag', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    final TestGesture mouse = await _mouse(tester);
    await _rest(tester, mouse, tester.getCenter(find.text('Haskell')));
    await tester.tap(find.text('Haskell'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Projects with'), findsNothing);
  });

  testWidgets('on a phone a tap opens the card and a second one closes it', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      size: const Size(360, 800),
      platform: TargetPlatform.android,
      textScale: 1.5,
    );
    await tester.tap(find.text('Rust'));
    await tester.pumpAndSettle();
    expect(find.text('Projects with Rust'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Rust'));
    await tester.pumpAndSettle();
    expect(find.text('Projects with Rust'), findsNothing);

    await tester.tap(find.text('Rust'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crab'));
    expect(_opened, <String>['Crab']);
  });

  testWidgets('the keyboard opens the card, walks its projects and leaves it', (
    WidgetTester tester,
  ) async {
    await _pump(tester);
    // The search field comes first.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Projects with C++'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_opened, <String>['Engine']);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Projects with C++'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Projects with C++'), findsNothing);
  });

  for (final (String code, String heading, String hint)
      in <(String, String, String)>[
        ('en', 'Projects with C++', '2 projects'),
        ('de', 'Projekte mit C++', '2 Projekte'),
        ('fr', 'Projets avec C++', '2 projets'),
      ]) {
    testWidgets('the card and its hint speak $code', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await _pump(tester, locale: Locale(code));
      expect(
        tester.getSemantics(find.text('C++')),
        isSemantics(
          label: 'C++',
          hint: hint,
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('C++'));
      await tester.pumpAndSettle();
      expect(find.text(heading), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Renderer')),
        isSemantics(isLink: true, hasTapAction: true),
      );
      semantics.dispose();
    });
  }

  for (final Brightness brightness in Brightness.values) {
    testWidgets('the linked skills meet the guidelines, ${brightness.name}', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _pump(tester, platform: TargetPlatform.android);
      await tester.tap(find.text('C++'));
      await tester.pumpAndSettle();
      for (final AccessibilityGuideline guideline in <AccessibilityGuideline>[
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
        textContrastGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(guideline));
      }
      semantics.dispose();
    });
  }
}
