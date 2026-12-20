import 'package:anthology/Widgets/Scroll/back_to_top.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(ScrollController controller, {bool still = false}) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AnthologyLocalizations.localizationsDelegates,
  supportedLocales: AnthologyLocalizations.supportedLocales,
  builder: (BuildContext context, Widget? child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: child!,
  ),
  home: Scaffold(
    body: BackToTop(
      child: ListView(
        controller: controller,
        children: <Widget>[
          for (int i = 0; i < 100; i++) SizedBox(height: 80, child: Text('$i')),
        ],
      ),
    ),
  ),
);

bool _visible(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity == 1;

void main() {
  testWidgets(
    'hidden at the start, shown past a screen, and it takes the reader back',
    (WidgetTester tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(controller));
      expect(_visible(tester), isFalse);
      expect(find.bySemanticsLabel('Back to top'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(_visible(tester), isFalse, reason: 'less than a screen down');

      await tester.drag(find.byType(ListView), const Offset(0, -1500));
      await tester.pumpAndSettle();
      expect(_visible(tester), isTrue);

      await tester.tap(find.byTooltip('Back to top'));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
      expect(_visible(tester), isFalse);
    },
  );

  testWidgets('a hidden button is no stop for the keyboard', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    final Finder button = find.byType(FloatingActionButton);
    final ExcludeFocus exclude = tester.widget<ExcludeFocus>(
      find.ancestor(of: button, matching: find.byType(ExcludeFocus)).first,
    );
    expect(exclude.excluding, isTrue);
  });

  testWidgets('jumps back at once when the system asks for less motion', (
    WidgetTester tester,
  ) async {
    final ScrollController controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller, still: true));
    controller.jumpTo(3000);
    await tester.pump();
    expect(_visible(tester), isTrue);
    await tester.tap(find.byTooltip('Back to top'));
    await tester.pump();
    expect(controller.offset, 0);
  });
}
