import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:flet/flet.dart';
import 'package:flet_anthology/flet_anthology.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

FletBackend _backend() => FletBackend(
  pageUri: Uri.parse('http://localhost'),
  assetsDir: '',
  extensions: [],
  multiView: false,
);

Control _control(
  String type,
  Map<String, dynamic> properties,
  FletBackend backend,
) => Control(id: 1, type: type, properties: properties, backend: backend);

void main() {
  testWidgets('the extension builds AnthologyMarkdown and no other type', (
    tester,
  ) async {
    final backend = _backend();
    addTearDown(backend.dispose);
    final extension = Extension();
    expect(
      extension.createWidget(null, _control('AnthologyMarkdown', {}, backend)),
      isNotNull,
    );
    expect(
      extension.createWidget(null, _control('Markdown', {}, backend)),
      isNull,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'AnthologyMarkdown shows its value without HTML comments under material_ui ($brightness)',
      (tester) async {
        final backend = _backend();
        addTearDown(backend.dispose);
        final control = _control('AnthologyMarkdown', {
          'value':
              '# Title\n\n<!-- hidden -->\n\nBody text\n\n'
              '[the docs](https://example.invalid) ![logo](assets/images/logo.png)',
        }, backend);
        // Flet's own app: material_ui's MaterialApp with the Material localizations it installs.
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: ThemeData(brightness: brightness),
            home: Scaffold(body: Extension().createWidget(null, control)!),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(AnthologyMarkdownView), findsOneWidget);
        final data = tester
            .widget<MarkdownWidget>(find.byType(MarkdownWidget))
            .data;
        expect(data, isNot(contains('<!--')));
        expect(data, contains('Body text'));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }
}
