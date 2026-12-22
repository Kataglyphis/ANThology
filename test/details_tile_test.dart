import 'package:anthology/Theme/editorial_theme.dart';
import 'package:anthology/Widgets/Scroll/details_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A 600 px high window whose page ends in a closed tile with [height] of content.
Future<void> _pump(
  WidgetTester tester,
  double height, {
  bool still = false,
  bool open = false,
}) async {
  tester.view.physicalSize = const Size(400, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: editorialTheme(Brightness.light, Colors.green, 'Roboto'),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              const SizedBox(height: 540),
              DetailsTile(
                title: 'Settings',
                initiallyExpanded: open,
                children: <Widget>[
                  SizedBox(height: height, child: const Text('inside')),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a tile at the lower edge scrolls what it opened into view', (
    tester,
  ) async {
    await _pump(tester, 300);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(DetailsTile)).dy, 600);
    expect(find.text('Settings').hitTestable(), findsOneWidget);
  });

  testWidgets('a tile higher than the window keeps its title in it', (
    tester,
  ) async {
    await _pump(tester, 2000);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(DetailsTile)).dy, 0);
  });

  testWidgets('a tile open from the start leaves the page at its top', (
    tester,
  ) async {
    await _pump(tester, 300, open: true);
    await tester.pumpAndSettle();
    expect(find.text('inside'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(DetailsTile)).dy, 540);
    expect(
      tester.widget<ExpansionTile>(find.byType(ExpansionTile)).shape,
      Theme.of(tester.element(find.byType(DetailsTile))).cardTheme.shape,
      reason: 'open, it is outlined like a card',
    );
  });

  testWidgets('with reduced motion the page is there at once', (tester) async {
    await _pump(tester, 300, still: true);
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump();
    expect(tester.getBottomLeft(find.byType(DetailsTile)).dy, 600);
  });
}
