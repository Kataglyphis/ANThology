import 'package:anthology/Layout/ResponsiveDesign/single_page.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_attributes.dart';

void main() {
  late AppAttributes appAttributes;
  late Footer footer;
  late AnimationController animationController;

  setUp(() {
    animationController = AnimationController(vsync: const TestVSync());
    (appAttributes, footer) = testAppAttributes(animationController);
  });

  tearDown(() {
    animationController.dispose();
  });

  Future<void> pumpPage(WidgetTester tester, int blocks) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: anthologyLocalizationsDelegates,
      builder: anthologyMaterialBuilder,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: SinglePage(
          appAttributes: appAttributes,
          footer: footer,
          showMediumSizeLayout: false,
          showLargeSizeLayout: false,
          children: <Widget>[
            for (int i = 0; i < blocks; i++)
              SizedBox(height: 100, width: 100, child: Text('block $i')),
          ],
        ),
      ),
    ),
  );

  testWidgets('a long page offers the way back to its top', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester, 60);
    expect(find.byTooltip('Back to top').hitTestable(), findsNothing);

    await tester.drag(find.text('block 2'), const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back to top'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('block 0')).dy, 0);
  });

  testWidgets('a page of narrow blocks still fills the width', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester, 1);
    final double screen =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(tester.getSize(find.byType(SingleChildScrollView)).width, screen);
  });
}
