import 'package:anthology/Widgets/Scroll/in_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final Axis axis in Axis.values) {
    testWidgets('a box is in view while some of it shows, ${axis.name}', (
      WidgetTester tester,
    ) async {
      final ScrollController scroll = ScrollController();
      addTearDown(scroll.dispose);
      const Key box = Key('box');
      // The view is 400 along the axis; the box lies from 1000 to 1100.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox.square(
              dimension: 400,
              child: SingleChildScrollView(
                controller: scroll,
                scrollDirection: axis,
                child: Flex(
                  direction: axis,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const SizedBox.square(dimension: 1000),
                    SizedBox(
                      key: box,
                      width: axis == Axis.horizontal ? 100 : 10,
                      height: axis == Axis.vertical ? 100 : 10,
                    ),
                    const SizedBox.square(dimension: 1000),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      bool? at(double pixels, {double margin = 0}) {
        scroll.jumpTo(pixels);
        return isInView(
          tester.element(find.byKey(box, skipOffstage: false)),
          scroll.position,
          margin: margin,
        );
      }

      expect(at(600), isFalse);
      expect(at(601), isTrue);
      expect(at(1099), isTrue);
      expect(at(1100), isFalse);
      // A quarter of the view on both sides.
      expect(at(501, margin: 0.25), isTrue);
      expect(at(500, margin: 0.25), isFalse);
      expect(at(1199, margin: 0.25), isTrue);
      expect(at(1200, margin: 0.25), isFalse);
    });
  }

  testWidgets('without a scrollable there is no answer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    expect(isInView(tester.element(find.byType(SizedBox)), null), isNull);
  });
}
