import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

const _markdown = '# Title\n\n<!-- hidden -->\n\nBody text';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'the view shows its markdown without HTML comments (dark: $dark)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
            localizationsDelegates: anthologyLocalizationsDelegates,
            builder: anthologyMaterialBuilder,
            home: const Scaffold(
              body: AnthologyMarkdownView(markdown: _markdown),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        final data = tester
            .widget<MarkdownWidget>(find.byType(MarkdownWidget))
            .data;
        expect(data, isNot(contains('<!--')));
        expect(data, contains('Body text'));
        // Timers the markdown starts outlive the test unless the tree is torn down and pumped.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }
}
