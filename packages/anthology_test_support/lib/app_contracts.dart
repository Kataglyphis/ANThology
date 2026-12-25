import 'package:anthology/Media/Markdown/markdown_page.dart' show bundledAssets;
import 'package:anthology/Pages/ErrorPage/error_page.dart';
import 'package:anthology/Pages/Home/Widgets/brightness_button.dart';
import 'package:anthology/Testing/real_fonts.dart';
import 'package:anthology_test_support/text_contrast.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const List<(Size, double)> appLayoutCases = <(Size, double)>[
  (Size(360, 800), 1),
  (Size(800, 1000), 1),
  (Size(1280, 900), 1),
  (Size(360, 800), 1.5),
  (Size(360, 800), 2),
  (Size(1280, 900), 2),
];

/// Frames and real time in turn: a file loads only in real time, and the frame that shows it asks for its pictures.
Future<void> _waitForAssets(WidgetTester tester) async {
  for (int i = 0; i < 5; i++) {
    await tester.pump(_step);
    await tester.runAsync(() => Future<void>.delayed(_step));
  }
  await tester.pump();
}

/// Scrolls every vertical scrollable on screen to its end, so what lies below the fold, the footer too, is built and
/// laid out at this size.
Future<void> _scrollToEnd(WidgetTester tester) async {
  // A lazy list learns its true end only as it builds, so jump until the end stops moving.
  for (int round = 0; round < 20; round++) {
    bool moved = false;
    // The default finder skips the page on screen too; the shell's hidden branches have their tickers off.
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable, skipOffstage: false),
    )) {
      if (!state.mounted) continue;
      final position = state.position;
      if (TickerMode.valuesOf(state.context).enabled &&
          state.axisDirection == AxisDirection.down &&
          position.hasContentDimensions &&
          position.pixels < position.maxScrollExtent) {
        position.jumpTo(position.maxScrollExtent);
        moved = true;
      }
    }
    await tester.pump();
    if (!moved) break;
  }
  await _waitForAssets(tester);
}

Future<void> _mount(WidgetTester tester, Widget Function() app) async {
  // A file read under an earlier test's clock never arrives in this one, and its page would stay a spinner.
  rootBundle.clear();
  await tester.runAsync(() async {
    await bundledAssets();
    await tester.pumpWidget(app());
    await Future<void>.delayed(const Duration(seconds: 1));
  });
  await _waitForAssets(tester);
  expect(find.byType(Scaffold), findsWidgets);
}

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first));

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  // The cache's keep-alive listener would keep an animated image scheduling frames after unmount.
  imageCache
    ..clear()
    ..clearLiveImages();
  // Markdown visibility detectors and a GIF's frame timer (up to seconds) lapse meanwhile.
  await _pumpFor(tester, const Duration(seconds: 6));
}

/// Small steps, not one long pump: an animated image times its next frame from the last frame it was shown in.
Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  for (var left = duration; left > Duration.zero; left -= _step) {
    await tester.pump(_step);
  }
}

const Duration _step = Duration(milliseconds: 100);

/// The guidelines both themes must meet on every route.
final List<AccessibilityGuideline> appGuidelines = <AccessibilityGuideline>[
  androidTapTargetGuideline,
  iOSTapTargetGuideline,
  labeledTapTargetGuideline,
  const TextContrastGuideline(),
];

/// The shell's own button, as a visitor would switch; an app may start in either scheme.
Future<void> _switchBrightness(WidgetTester tester) async {
  await tester.tap(find.byType(BrightnessButton).hitTestable().first);
  await _waitForAssets(tester);
}

Future<void> _useTheme(WidgetTester tester, Brightness brightness) async {
  Brightness shown() =>
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
  if (shown() != brightness) await _switchBrightness(tester);
  expect(shown(), brightness);
}

/// Registers the same route, width and text-scale contract for each consumer; with [guidelines], every route also
/// meets [appGuidelines] in the light and the dark theme.
void registerAppLayoutTests({
  required Widget Function() app,
  required List<String> routes,
  List<(Size, double)> cases = appLayoutCases,
  bool guidelines = false,
}) {
  setUpAll(loadAnthologyFonts);
  if (guidelines) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'every main page meets the guidelines in the ${brightness.name} theme',
        (tester) async {
          tester.view.physicalSize = const Size(1280, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final semantics = tester.ensureSemantics();
          await _mount(tester, app);
          await _useTheme(tester, brightness);
          for (final route in routes) {
            _router(tester).go(route);
            await _waitForAssets(tester);
            // Entrance animations scale their buttons; the guidelines judge the page at rest.
            await _pumpFor(tester, const Duration(seconds: 3));
            for (final guideline in appGuidelines) {
              await expectLater(
                tester,
                meetsGuideline(guideline),
                reason: route,
              );
            }
          }
          await _unmount(tester);
          semantics.dispose();
        },
      );
    }
  }
  for (final (size, textScale) in cases) {
    testWidgets(
      'every main page lays out at ${size.width.toInt()}x${size.height.toInt()}, text x$textScale',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        addTearDown(tester.view.reset);
        await _mount(tester, app);
        for (final route in routes) {
          final router = _router(tester)..go(route);
          await _waitForAssets(tester);
          expect(tester.takeException(), isNull, reason: route);
          await _scrollToEnd(tester);
          expect(
            tester.takeException(),
            isNull,
            reason: '$route, scrolled to its end',
          );
          expect(router.routerDelegate.currentConfiguration.uri.path, route);
          expect(find.byType(ErrorPage), findsNothing, reason: route);
        }
        await _unmount(tester);
      },
    );
  }
}

/// Exercises real navigation and appearance buttons without replacing the router.
void registerAppNavigationContract({
  required Widget Function() app,
  required int navigationIndex,
  required String route,
}) {
  testWidgets(
    'bottom navigation survives theme, language and breakpoint changes',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _mount(tester, app);
      final router = _router(tester);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      final destination =
          bar.destinations[navigationIndex] as NavigationDestination;
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(destination.label),
        ),
      );
      await _waitForAssets(tester);
      expect(router.routerDelegate.currentConfiguration.uri.path, route);

      final beforeTheme = tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .themeMode;
      await _switchBrightness(tester);
      expect(identical(_router(tester), router), isTrue);
      expect(router.routerDelegate.currentConfiguration.uri.path, route);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        isNot(beforeTheme),
      );

      final beforeLanguage = tester.widget<MaterialApp>(
        find.byType(MaterialApp),
      );
      final nextLocale = beforeLanguage.supportedLocales.firstWhere(
        (locale) => locale.languageCode != beforeLanguage.locale!.languageCode,
      );
      await tester.tap(find.byIcon(Icons.translate).hitTestable().first);
      // Animated page content can keep scheduling frames while the menu is usable.
      await _waitForAssets(tester);
      await tester.tap(
        find.text(nextLocale.languageCode.toUpperCase()).hitTestable().last,
      );
      await _waitForAssets(tester);
      expect(identical(_router(tester), router), isTrue);
      expect(router.routerDelegate.currentConfiguration.uri.path, route);
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.locale, nextLocale);

      tester.view.physicalSize = const Size(1600, 900);
      await _waitForAssets(tester);
      expect(identical(_router(tester), router), isTrue);
      expect(router.routerDelegate.currentConfiguration.uri.path, route);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    },
  );
}
