import 'package:anthology/Widgets/page_stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Key _card = ValueKey<String>('card');

/// A page of [view] with a margin of 16: [above], the card with a text field at its lower edge, and a line below it.
Widget _page({
  double view = 600,
  List<double> above = const <double>[100],
  bool nested = false,
  bool stage = true,
}) {
  final List<Widget> content = <Widget>[
    for (final double height in above) SizedBox(height: height),
    if (stage)
      const PageStage(
        key: _card,
        child: Column(
          children: <Widget>[
            Spacer(),
            Material(child: TextField()),
          ],
        ),
      ),
    const SizedBox(height: 50, child: Text('below')),
  ];
  return MaterialApp(
    home: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: view,
        child: SingleChildScrollView(
          child: StageRoom(
            end: view - 16,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                spacing: 10,
                children: nested
                    ? <Widget>[
                        const SizedBox(height: 30),
                        Column(spacing: 10, children: content),
                      ]
                    : content,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  Rect card(WidgetTester tester) => tester.getRect(find.byKey(_card));

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(page);
  }

  testWidgets('the card ends at the margin, whatever stands above it', (
    WidgetTester tester,
  ) async {
    await open(tester, _page());
    expect(card(tester), const Rect.fromLTRB(16, 126, 784, 584));
    await tester.pumpWidget(_page(above: const <double>[100, 60]));
    expect(card(tester).top, 196);
    expect(card(tester).bottom, 584, reason: 'in the frame of the notice');
    await tester.pumpWidget(_page(above: const <double>[]));
    expect((card(tester).top, card(tester).bottom), (16, 584));
    await tester.pumpWidget(_page(nested: true));
    expect((card(tester).top, card(tester).bottom), (166, 584));
  });

  testWidgets('the card follows the window', (WidgetTester tester) async {
    await open(tester, _page());
    await tester.pumpWidget(_page(view: 700));
    expect(card(tester).bottom, 684);
    await tester.pumpWidget(_page(view: 1800));
    expect(card(tester).height, PageStage.most);
    expect(find.text('below').hitTestable(), findsOneWidget);
  });

  testWidgets('a low window scrolls to a card that keeps its least height', (
    WidgetTester tester,
  ) async {
    await open(tester, _page(view: 300));
    expect(card(tester).height, PageStage.least);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(card(tester).height, PageStage.least);
    expect(find.text('below').hitTestable(), findsOneWidget);
  });

  testWidgets('a scrolled page measures from its top, not from the window', (
    WidgetTester tester,
  ) async {
    await open(tester, _page());
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -40));
    await tester.pumpAndSettle();
    final double height = card(tester).height;
    await tester.pumpWidget(_page(above: const <double>[90]));
    expect(card(tester).height, height + 10);
  });

  testWidgets('the card may go and come back, and stand alone', (
    WidgetTester tester,
  ) async {
    await open(tester, _page());
    await tester.pumpWidget(_page(stage: false));
    expect(tester.getTopLeft(find.text('below')).dy, 126);
    await tester.pumpWidget(_page());
    expect(card(tester).bottom, 584);
    await tester.pumpWidget(
      const Align(
        child: PageStage(key: _card, child: SizedBox()),
      ),
    );
    expect(card(tester).height, PageStage.least);
  });

  testWidgets('a notice that comes and goes leaves the field its words', (
    WidgetTester tester,
  ) async {
    await open(tester, _page());
    await tester.enterText(find.byType(TextField), 'half a que');
    final State<StatefulWidget> field = tester.state(find.byType(EditableText));
    for (final List<double> above in const <List<double>>[
      <double>[100, 60],
      <double>[100],
    ]) {
      await tester.pumpWidget(_page(above: above));
      expect(tester.state(find.byType(EditableText)), same(field));
      expect(tester.testTextInput.hasAnyClients, isTrue);
      expect(find.text('half a que'), findsOneWidget);
    }
  });
}
