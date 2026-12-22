import 'package:anthology/Media/Image/sized_asset_image.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Pages/LandingPage/landing_page.dart';
import 'package:anthology/Pages/blog_dependent_screen_configurations.dart';
import 'package:anthology/Pages/navbar_page_config.dart';
import 'package:anthology/Pages/stateful_branch_info_provider.dart';
import 'package:anthology/Routing/screen_configurations.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/blog_dependent_app_attributes.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'support/blog_post.dart';
import 'support/test_app_attributes.dart';

class _Screens extends ScreenConfigurations
    with BlogDependentScreenConfigurations {
  @override
  List<BlogPageConfig> getBlogPagesConfig() => <BlogPageConfig>[
    for (final String title in const <String>['Rendering', 'Neurons'])
      blogPost(
        '/${title.toLowerCase()}',
        title,
        '22.12.2026',
        image: 'assets/images/logo.png',
      ),
  ];
  @override
  List<MyTwoCentsConfig> getMediaCriticsPagesConfig() => [];
  @override
  List<StatefulBranchInfoProvider> getDataPagesConfig() => [];
  @override
  List<StatefulBranchInfoProvider> getErrorPagesConfig() => [];
  @override
  List<NavBarPageConfig> getNavRailPagesConfig() => [];
  @override
  List<FooterPageConfig> getFooterPagesConfig() => [];
}

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(1200, 900),
  bool gitHub = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final AnimationController rail = AnimationController(vsync: tester);
  addTearDown(rail.dispose);
  final (attributes, footer) = testAppAttributes(rail);
  if (gitHub) {
    attributes.userSettings.socialMediaLinksConfig!['GitHub'] =
        ExternalLinkConfig(host: 'github.com', path: '/account/');
  }
  final screens = _Screens();
  final router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: LandingPage(
            appAttributes: attributes,
            footer: footer,
            blogDependentAppAttributes: BlogDependentAppAttributes(
              blogDependentScreenConfigurations: screens,
              twoCentsConfigs: [],
              blockSettings: screens.getBlogPagesConfig(),
            ),
          ),
        ),
      ),
      for (final String path in const ['/rendering', '/blockEntries'])
        GoRoute(
          path: path,
          builder: (context, state) => Scaffold(body: Text('page $path')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      builder: anthologyMaterialBuilder,
      localizationsDelegates: anthologyLocalizationsDelegates,
      supportedLocales: AnthologyLocalizations.supportedLocales,
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('a wide page sets a post beside its picture, a phone under it', (
    tester,
  ) async {
    await _pump(tester);
    final Finder picture = find.byType(SizedAssetImage).first;
    expect(
      tester.getTopLeft(find.text('Rendering')).dx,
      greaterThan(tester.getTopRight(picture).dx),
    );

    await _pump(tester, size: const Size(400, 900));
    expect(
      tester.getTopLeft(find.text('Rendering')).dy,
      greaterThan(tester.getBottomLeft(picture).dy),
    );
  });

  testWidgets('a card opens its post, the link the overview', (tester) async {
    await _pump(tester, size: const Size(1200, 1400));
    expect(find.text('post.pdf'), findsNWidgets(2));
    await tester.tap(find.text('Overview of all posts'));
    await tester.pumpAndSettle();
    expect(find.text('page /blockEntries'), findsOneWidget);

    await _pump(tester);
    await tester.tap(find.text('Read the post').first);
    await tester.pumpAndSettle();
    expect(find.text('page /rendering'), findsOneWidget);
  });

  testWidgets('the source button needs an account', (tester) async {
    await _pump(tester);
    expect(find.text('Source code'), findsWidgets);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await _pump(tester, gitHub: false);
    expect(find.text('Source code'), findsNothing);
  });
}
