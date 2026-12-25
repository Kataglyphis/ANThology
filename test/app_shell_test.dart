import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:anthology/Pages/Footer/default_footer_config.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Pages/Home/default_home_config.dart';
import 'package:anthology/Pages/navbar_page_config.dart';
import 'package:anthology/Pages/stateful_branch_info_provider.dart';
import 'package:anthology/Routing/router_creater.dart';
import 'package:anthology/Routing/screen_configurations.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/app_attributes_scope.dart';
import 'package:anthology/app_settings.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/constants.dart';
import 'package:anthology/user_settings.dart';

/// One page that doubles as the error page, so [RoutesCreator]'s redirect has a target.
class _FakeScreenConfigurations extends ScreenConfigurations {
  static const StatefulBranchInfoProvider _home = _FakeBranchInfo();

  @override
  List<StatefulBranchInfoProvider> getAllPagesConfigs() =>
      <StatefulBranchInfoProvider>[_home];

  @override
  List<StatefulBranchInfoProvider> getErrorPagesConfig() =>
      <StatefulBranchInfoProvider>[_home];

  @override
  List<NavBarPageConfig> getNavRailPagesConfig() => <NavBarPageConfig>[];

  @override
  List<FooterPageConfig> getFooterPagesConfig() => <FooterPageConfig>[];
}

class _FakeBranchInfo extends StatefulBranchInfoProvider {
  const _FakeBranchInfo();

  @override
  String getRoutingName() => '/';
}

/// A one-route [GoRouter] whose page reports the locale the shell resolved, skipping `Home`.
class _FakeRoutesCreator extends RoutesCreator {
  @override
  List<(Widget, StatefulBranchInfoProvider)> getAllPagesWithConfigs(
    AppAttributes appAttributes,
  ) => <(Widget, StatefulBranchInfoProvider)>[
    (const SizedBox.shrink(), const _FakeBranchInfo()),
  ];

  @override
  Footer getFooter(AppAttributes appAttributes) =>
      throw UnimplementedError('the fake router never builds a footer');

  /// Routers made so far, across instances: each new one drops every page's state.
  static int routersBuilt = 0;

  @override
  GoRouter getRouterConfig(
    AppAttributes appAttributes,
    AnimationController controller,
    void Function(int value) handleChangedPageIndex,
    int currentPageIndex,
  ) {
    routersBuilt++;
    return GoRouter(
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) => Material(
            child: Column(
              children: [
                Text('locale=${Localizations.localeOf(context)}'),
                Text(
                  'seed=${AppAttributesScope.maybeOf(context)?.colorSelected.name}',
                ),
                const TextField(key: ValueKey('draft')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

AppSettings _appSettings({List<String>? supportedLocales}) {
  return AppSettings.fromJsonFile(<String, dynamic>{
    'appNameDe': 'AppDe',
    'appNameEn': 'AppEn',
    'appTitleDe': 'TitelDe',
    'appTitleEn': 'TitleEn',
    'disableFooter': false,
    'supportedLocales': ?supportedLocales,
  });
}

UserSettings _userSettings() {
  return UserSettings(
    socialMediaLinksConfig: const {},
    businessEmail: 'someone@example.com',
    myQuotation: 'quote',
    firstName: 'First',
    lastName: 'Last',
    aboutMeFileDe: 'de.md',
    aboutMeFileEn: 'en.md',
    assetPathImgOfMe: 'me.png',
  );
}

/// Builds a shell and captures its runtime, so a test can drive `handle*` like the real UI.
KataglyphisAppShell<(AppSettings, UserSettings)> _shell(
  Future<(AppSettings, UserSettings)> Function() load, {
  void Function(KataglyphisAppShellRuntime runtime)? onRuntime,
  List<Locale> fallbackLocales = const <Locale>[Locale('en')],
  Locale? initialLocale,
  List<Locale> preferredLocales = const <Locale>[],
  AppShellThemeBuilder? themeBuilder,
  AppShellOverlayBuilder? overlayBuilder,
  ThemeMode initialThemeMode = ThemeMode.dark,
}) {
  return KataglyphisAppShell<(AppSettings, UserSettings)>(
    loadBootstrapData: load,
    initialThemeMode: initialThemeMode,
    themeBuilder: themeBuilder,
    overlayBuilder: overlayBuilder,
    fallbackLocales: fallbackLocales,
    initialLocale: initialLocale,
    preferredLocales: preferredLocales,
    buildBinding:
        ((AppSettings, UserSettings) data, KataglyphisAppShellRuntime runtime) {
          onRuntime?.call(runtime);
          return KataglyphisAppShellBinding(
            appAttributes: runtime.buildAppAttributes(
              footerConfig: DefaultFooterConfig(),
              homeConfig: DefaultHomeConfig(),
              appSettings: data.$1,
              userSettings: data.$2,
              screenConfigurations: _FakeScreenConfigurations(),
            ),
            routesCreator: _FakeRoutesCreator(),
          );
        },
  );
}

void main() {
  testWidgets(
    'appearance changes keep a routed form and publish current attributes',
    (tester) async {
      late KataglyphisAppShellRuntime runtime;
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _shell(
          () async =>
              (_appSettings(supportedLocales: ['en', 'de']), _userSettings()),
          onRuntime: (value) => runtime = value,
        ),
      );
      await tester.pumpAndSettle();
      final router = GoRouter.of(
        tester.element(find.byKey(const ValueKey('draft'))),
      );
      final state = tester.state(find.byType(EditableText));
      await tester.enterText(find.byType(TextField), 'unsaved camera name');
      runtime.handleBrightnessChange(true);
      await tester.pumpAndSettle();
      runtime.handleColorSelect(ColorSeed.pink.index);
      await tester.pumpAndSettle();
      runtime.handleLanguageSelect(1);
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(1600, 900);
      await tester.pumpAndSettle();
      expect(GoRouter.of(tester.element(find.byType(TextField))), same(router));
      expect(tester.state(find.byType(EditableText)), same(state));
      expect(find.text('unsaved camera name'), findsOneWidget);
      expect(find.text('locale=de'), findsOneWidget);
      expect(find.text('seed=pink'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'crossing a breakpoint keeps the theme, so nothing animates between equal themes',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1100, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      int built = 0;
      ThemeData builder(Brightness brightness, Color seed, String font) {
        built++;
        // A closure, as real themes hold: no two calls give equal themes.
        return ThemeData(
          brightness: brightness,
          colorSchemeSeed: seed,
          scrollbarTheme: ScrollbarThemeData(
            thickness: WidgetStateProperty.resolveWith((_) => 4),
          ),
        );
      }

      await tester.pumpWidget(
        _shell(
          () async =>
              (_appSettings(supportedLocales: <String>['en']), _userSettings()),
          themeBuilder: builder,
        ),
      );
      await tester.pumpAndSettle();
      final int builtBefore = built;
      ThemeData seen() => Theme.of(tester.element(find.byType(Navigator).last));
      final ThemeData before = seen();

      tester.view.physicalSize = const Size(500, 700);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      expect(built, builtBefore);
      // Mid-way through a theme animation a page would see a blend, not the theme it had.
      expect(seen(), same(before));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'a resize within a breakpoint or an open keyboard keeps the router and its pages',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1100, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _shell(
          () async =>
              (_appSettings(supportedLocales: <String>['en']), _userSettings()),
        ),
      );
      await tester.pumpAndSettle();
      final int before = _FakeRoutesCreator.routersBuilt;

      tester.view.physicalSize = const Size(1180, 640);
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(_FakeRoutesCreator.routersBuilt, before);

      // The layout updates without discarding routed page state.
      tester.view.physicalSize = const Size(1600, 700);
      await tester.pumpAndSettle();
      expect(_FakeRoutesCreator.routersBuilt, before);
    },
  );

  testWidgets('a themeBuilder replaces both seeded themes', (
    WidgetTester tester,
  ) async {
    final List<(Brightness, Color, String)> calls = [];
    await tester.pumpWidget(
      _shell(
        () async =>
            (_appSettings(supportedLocales: <String>['en']), _userSettings()),
        themeBuilder: (Brightness brightness, Color seed, String fontFamily) {
          calls.add((brightness, seed, fontFamily));
          return ThemeData(
            brightness: brightness,
            scaffoldBackgroundColor: const Color(0xFF123456),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.theme?.scaffoldBackgroundColor, const Color(0xFF123456));
    expect(app.darkTheme?.scaffoldBackgroundColor, const Color(0xFF123456));
    expect(
      calls.map(((Brightness, Color, String) c) => c.$1).toSet(),
      <Brightness>{Brightness.light, Brightness.dark},
    );
    expect(calls.first.$2, ColorSeed.baseColor.color);
    expect(calls.first.$3, kAppShellFontFamily);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'on ThemeMode.system the shell answers for a system that switches',
    (WidgetTester tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      late KataglyphisAppShellRuntime runtime;
      await tester.pumpWidget(
        _shell(
          () async =>
              (_appSettings(supportedLocales: <String>['en']), _userSettings()),
          onRuntime: (KataglyphisAppShellRuntime next) => runtime = next,
          initialThemeMode: ThemeMode.system,
        ),
      );
      await tester.pumpAndSettle();
      expect(runtime.useLightMode, isFalse);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(runtime.useLightMode, isTrue);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('an overlayBuilder wraps every page and gets the router', (
    WidgetTester tester,
  ) async {
    GoRouter? seen;
    await tester.pumpWidget(
      _shell(
        () async =>
            (_appSettings(supportedLocales: <String>['en']), _userSettings()),
        overlayBuilder: (BuildContext context, Widget child, GoRouter router) {
          seen = router;
          return Stack(
            textDirection: TextDirection.ltr,
            children: <Widget>[
              child,
              Text(
                'overlay ${Localizations.localeOf(context)}',
                textDirection: TextDirection.ltr,
              ),
            ],
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('overlay en'), findsOneWidget);
    expect(find.text('locale=en'), findsOneWidget);
    expect(
      seen,
      same(GoRouter.of(tester.element(find.byKey(const ValueKey('draft'))))),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows the progress indicator until the loader completes', (
    WidgetTester tester,
  ) async {
    final Completer<(AppSettings, UserSettings)> completer = Completer();

    await tester.pumpWidget(_shell(() => completer.future));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(MaterialApp), findsNothing);

    completer.complete((
      _appSettings(supportedLocales: <String>['en', 'de']),
      _userSettings(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('locale=en'), findsOneWidget);
  });

  testWidgets('initialLocale picks the starting language, matched by its code', (
    WidgetTester tester,
  ) async {
    Future<(AppSettings, UserSettings)> load() async =>
        (_appSettings(supportedLocales: <String>['de', 'en']), _userSettings());
    late KataglyphisAppShellRuntime runtime;
    await tester.pumpWidget(
      _shell(
        load,
        initialLocale: const Locale('en', 'US'),
        onRuntime: (KataglyphisAppShellRuntime r) => runtime = r,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('locale=en'), findsOneWidget);
    // The language menu reads the same index, so it shows the language on screen.
    expect(runtime.currentLanguageIndex, 1);

    // Only the start: the user's later choice wins.
    runtime.handleLanguageSelect(0);
    await tester.pumpAndSettle();
    expect(find.text('locale=de'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an initialLocale the app does not support keeps the first', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _shell(
        () async => (
          _appSettings(supportedLocales: <String>['de', 'en']),
          _userSettings(),
        ),
        initialLocale: const Locale('fr'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('locale=de'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('preferredLocales start the app on the first supported one', (
    WidgetTester tester,
  ) async {
    late KataglyphisAppShellRuntime runtime;
    await tester.pumpWidget(
      _shell(
        () async => (
          _appSettings(supportedLocales: <String>['en', 'de']),
          _userSettings(),
        ),
        preferredLocales: const <Locale>[
          Locale('fr', 'FR'),
          Locale('de', 'AT'),
        ],
        onRuntime: (KataglyphisAppShellRuntime r) => runtime = r,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('locale=de'), findsOneWidget);
    expect(runtime.currentLanguageIndex, 1);

    // Only the start: the user's later choice wins.
    runtime.handleLanguageSelect(0);
    await tester.pumpAndSettle();
    expect(find.text('locale=en'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a supported initialLocale wins over preferredLocales', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _shell(
        () async => (
          _appSettings(supportedLocales: <String>['en', 'de']),
          _userSettings(),
        ),
        initialLocale: const Locale('en'),
        preferredLocales: const <Locale>[Locale('de')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('locale=en'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'an unsupported initialLocale falls through to preferredLocales',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _shell(
          () async => (
            _appSettings(supportedLocales: <String>['en', 'de']),
            _userSettings(),
          ),
          initialLocale: const Locale('fr'),
          preferredLocales: const <Locale>[Locale('de', 'DE')],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('locale=de'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('no supported preferred locale keeps the first', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _shell(
        () async => (
          _appSettings(supportedLocales: <String>['en', 'de']),
          _userSettings(),
        ),
        preferredLocales: const <Locale>[Locale('fr'), Locale('ja')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('locale=en'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the loader runs exactly once across rebuilds', (
    WidgetTester tester,
  ) async {
    int calls = 0;
    late KataglyphisAppShellRuntime seen;
    Future<(AppSettings, UserSettings)> load() async {
      calls++;
      return (
        _appSettings(supportedLocales: <String>['en', 'de']),
        _userSettings(),
      );
    }

    await tester.pumpWidget(
      _shell(load, onRuntime: (KataglyphisAppShellRuntime r) => seen = r),
    );
    await tester.pumpAndSettle();
    expect(calls, 1);

    // A setState rebuilds the FutureBuilder; a future recreated in build() would restart the load.
    seen.handleColorSelect(ColorSeed.pink.index);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  // An app saves the choice as an index, so a colour that moves would change what a visitor chose.
  test('each colour a visitor chooses from keeps its place', () {
    const List<String> places = <String>[
      'baseColor',
      'indigo',
      'blue',
      'green',
      'yellow',
      'orange',
      'deepOrange',
      'pink',
    ];
    for (final (int index, String name) in places.indexed) {
      expect(ColorSeed.values[index].name, name);
    }
  });

  testWidgets('handleLanguageSelect moves MaterialApp.locale', (
    WidgetTester tester,
  ) async {
    late KataglyphisAppShellRuntime seen;

    await tester.pumpWidget(
      _shell(
        () async => (
          _appSettings(supportedLocales: <String>['en', 'de']),
          _userSettings(),
        ),
        onRuntime: (KataglyphisAppShellRuntime runtime) => seen = runtime,
      ),
    );
    await tester.pumpAndSettle();

    MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('en'));
    expect(find.text('locale=en'), findsOneWidget);

    // Was ineffective while OmniAccelerANT pinned `locale: supportedLanguages[0]`.
    seen.handleLanguageSelect(1);
    await tester.pumpAndSettle();

    app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('de'));
    expect(find.text('locale=de'), findsOneWidget);
    // onGenerateTitle follows the same locale, which is what the pin broke.
    expect(
      app.onGenerateTitle!(tester.element(find.text('locale=de'))),
      'TitelDe',
    );
  });

  testWidgets('a German locale with a country gets the German title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _shell(
        () async => (_appSettings(), _userSettings()),
        fallbackLocales: const <Locale>[Locale('de', 'AT')],
      ),
    );
    await tester.pumpAndSettle();
    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(
      app.onGenerateTitle!(tester.element(find.text('locale=de_AT'))),
      'TitelDe',
    );
  });

  testWidgets('a missing supportedLocales falls back instead of crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _shell(() async => (_appSettings(), _userSettings())),
    );
    await tester.pumpAndSettle();

    final MaterialApp app = tester.widget<MaterialApp>(
      find.byType(MaterialApp),
    );
    expect(app.supportedLocales, const <Locale>[Locale('en')]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the failure screen renders the error and does not throw', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _shell(() async => throw const FormatException('bad settings json')),
    );
    await tester.pumpAndSettle();

    // A bare Material here has no Directionality ancestor and would throw while reporting.
    expect(tester.takeException(), isNull);
    expect(find.text('Failed to load application settings'), findsOneWidget);
    expect(find.textContaining('bad settings json'), findsOneWidget);
  });

  testWidgets('the width breakpoints drive the layout flags it hands over', (
    WidgetTester tester,
  ) async {
    late KataglyphisAppShellRuntime seen;
    Widget shell() => _shell(
      () async =>
          (_appSettings(supportedLocales: <String>['en']), _userSettings()),
      onRuntime: (KataglyphisAppShellRuntime runtime) => seen = runtime,
    );

    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(shell());
    await tester.pumpAndSettle();
    expect(seen.showMediumSizeLayout, isFalse);
    expect(seen.showLargeSizeLayout, isFalse);

    tester.view.physicalSize = const Size(1200, 600);
    await tester.pumpAndSettle();
    expect(seen.showMediumSizeLayout, isTrue);
    expect(seen.showLargeSizeLayout, isFalse);

    tester.view.physicalSize = const Size(1600, 600);
    await tester.pumpAndSettle();
    expect(seen.showMediumSizeLayout, isFalse);
    expect(seen.showLargeSizeLayout, isTrue);
  });

  testWidgets('the shell lists the Roboto licence its fonts ship with', (
    WidgetTester tester,
  ) async {
    LicenseRegistry.reset();
    resetAnthologyLicenseRegistration();
    addTearDown(LicenseRegistry.reset);
    final List<String> asked = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (ByteData? message) async {
        final String key = utf8.decode(message!.buffer.asUint8List());
        asked.add(key);
        return ByteData.sublistView(utf8.encode('Apache License'));
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );

    await tester.pumpWidget(
      _shell(
        () async =>
            (_appSettings(supportedLocales: <String>['en']), _userSettings()),
      ),
    );
    await tester.pumpAndSettle();
    final LicenseEntry? roboto = await tester.runAsync(
      () => LicenseRegistry.licenses.firstWhere(
        (LicenseEntry entry) => entry.packages.contains('Roboto'),
      ),
    );
    expect(roboto!.paragraphs.single.text, 'Apache License');
    expect(asked, contains(robotoLicenseAsset));
    await tester.pumpWidget(const SizedBox());
  });
}
