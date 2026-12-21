import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Media/Image/sized_asset_image.dart';

void main() {
  testWidgets('reduced motion holds an animated image still', (
    WidgetTester tester,
  ) async {
    for (final bool reduce in <bool>[false, true]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: SizedAssetImage('missing.gif', excludeFromSemantics: true),
          ),
        ),
      );
      expect(
        TickerMode.valuesOf(tester.element(find.byType(Image))).enabled,
        !reduce,
        reason: 'disableAnimations: $reduce',
      );
    }
  });
}
