// A browser test serves no asset to rootBundle, so the real Roboto in setUpAll loads on the VM only.
@TestOn('vm')
library;

import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Pages/Home/default_home_config.dart';
import 'package:anthology/Pages/navbar_page_config.dart';
import 'package:anthology/Pages/simple_page_config.dart';
import 'package:anthology/Pages/stateful_branch_info_provider.dart';
import 'package:anthology/Routing/router_creater.dart';
import 'package:anthology/Routing/screen_configurations.dart';
import 'package:anthology/Testing/real_fonts.dart';
import 'package:anthology/Theme/editorial_theme.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_attributes.dart';

class _RailPage extends NavBarPageConfig {
  _RailPage(this.route, this.label);

  final String route;
  final String label;

  @override
  String getRoutingName() => route;

  @override
  NavigationDestination getNavigationDestination(BuildContext context) =>
      NavigationDestination(
        icon: Icon(Icons.star, key: Key(label)),
        label: label,
      );
}

/// Two pages on the rail and two that only a page links to, one of which says where it belongs.
class _Screens extends ScreenConfigurations {
  @override
  List<StatefulBranchInfoProvider> getAllPagesConfigs() => [
    ...getNavRailPagesConfig(),
    const SimplePageConfig('/detail'),
    const SimplePageConfig('/images', railRoute: '/ai'),
  ];
  @override
  List<StatefulBranchInfoProvider> getErrorPagesConfig() => [
    const SimplePageConfig('/error'),
  ];
  @override
  List<NavBarPageConfig> getNavRailPagesConfig() => [
    _RailPage('/stream', 'Stream'),
    _RailPage('/ai', 'AI'),
  ];
  @override
  List<FooterPageConfig> getFooterPagesConfig() => [];
}

class _Routes extends RoutesCreator {
  @override
  List<(Widget, StatefulBranchInfoProvider)> getAllPagesWithConfigs(
    AppAttributes appAttributes,
  ) => [
    for (final config
        in appAttributes.screenConfigurations.getAllPagesConfigs())
      (Center(child: Text('page ${config.getRoutingName()}')), config),
  ];
}

Future<GoRouter> _pumpFrame(
  WidgetTester tester, {
  Size size = const Size(1000, 700),
  String? docsUrl,
  int first = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bool phone = size.width < 450;
  final controller = AnimationController(vsync: tester, value: phone ? 0 : 1);
  addTearDown(controller.dispose);
  final (AppAttributes attributes, _) = testAppAttributes(controller);
  attributes
    ..screenConfigurations = _Screens()
    ..homeConfig = DefaultHomeConfig()
    ..showMediumSizeLayout = !phone && size.width < 1500
    ..showLargeSizeLayout = size.width >= 1500;
  attributes.appSettings
    ..docsUrl = docsUrl
    ..disableFooter = true;
  final router = _Routes().getRouterConfig(
    attributes,
    controller,
    (_) {},
    first,
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      theme: editorialTheme(
        Brightness.light,
        Colors.greenAccent,
        kAppShellFontFamily,
      ),
      routerConfig: router,
      builder: anthologyMaterialBuilder,
      localizationsDelegates: anthologyLocalizationsDelegates,
      supportedLocales: AnthologyLocalizations.supportedLocales,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

NavigationRail _rail(WidgetTester tester) =>
    tester.widget<NavigationRail>(find.byType(NavigationRail));

/// [text] on the rail or the bottom bar; the frame keeps both and shows one.
Finder _entry(Type bar, String text) =>
    find.descendant(of: find.byType(bar), matching: find.text(text));

void main() {
  setUpAll(loadAnthologyFonts);

  testWidgets('a tablet names each page under its icon', (tester) async {
    await _pumpFrame(tester);
    final Finder label = _entry(NavigationRail, 'AI').hitTestable();
    expect(label, findsOneWidget);
    final Finder icon = find.descendant(
      of: find.byType(NavigationRail),
      matching: find.byKey(const Key('AI')),
    );
    expect(
      tester.getTopLeft(label).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(icon).dy),
    );
  });

  testWidgets('a page off the rail keeps the entry it was opened from', (
    tester,
  ) async {
    final router = await _pumpFrame(tester);
    await tester.tap(_entry(NavigationRail, 'AI'));
    await tester.pumpAndSettle();
    router.go('/detail');
    await tester.pumpAndSettle();
    expect(find.text('page /detail'), findsOneWidget);
    expect(_rail(tester).selectedIndex, 1);
  });

  testWidgets('a page off the rail opened first marks no entry', (
    tester,
  ) async {
    await _pumpFrame(tester, first: 2);
    expect(find.text('page /detail'), findsOneWidget);
    expect(_rail(tester).selectedIndex, isNull);
  });

  testWidgets('a page that names its rail page marks that entry', (
    tester,
  ) async {
    final router = await _pumpFrame(tester);
    expect(_rail(tester).selectedIndex, 0);
    router.go('/images');
    await tester.pumpAndSettle();
    expect(_rail(tester).selectedIndex, 1);

    // Opened first on a phone, whose bar has to mark one.
    await _pumpFrame(tester, size: const Size(400, 800), first: 3);
    expect(find.text('page /images'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('the rail fits a low window, its actions in reach', (
    tester,
  ) async {
    for (final size in const [Size(1000, 260), Size(1600, 260)]) {
      await _pumpFrame(tester, size: size);
      expect(tester.takeException(), isNull, reason: '$size');
      expect(
        _entry(NavigationRail, 'Stream').hitTestable(),
        findsOneWidget,
        reason: '$size',
      );
    }
  });

  testWidgets('the bottom bar opens a page once', (tester) async {
    final router = await _pumpFrame(tester, size: const Size(400, 800));
    await tester.tap(_entry(NavigationBar, 'AI'));
    await tester.pumpAndSettle();
    expect(find.text('page /ai'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/ai');
  });

  for (final (Size size, Finder button) in [
    (const Size(1000, 700), find.text('Documentation')),
    (const Size(400, 800), find.byTooltip('Documentation')),
  ]) {
    testWidgets(
      'the app bar opens the documentation, ${size.width.toInt()} px',
      (tester) async {
        final List<String> opened = [];
        const channel = MethodChannel('plugins.flutter.io/url_launcher');
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(channel, (call) async {
          opened.add((call.arguments as Map)['url'] as String);
          return true;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        await _pumpFrame(
          tester,
          size: size,
          docsUrl: 'https://docs.example.com/start/',
        );
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(opened, ['https://docs.example.com/start/']);
      },
    );
  }

  testWidgets('an app without a documentation site shows no such button', (
    tester,
  ) async {
    await _pumpFrame(tester);
    expect(find.text('Documentation'), findsNothing);
  });
}
