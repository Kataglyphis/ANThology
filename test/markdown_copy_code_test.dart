import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a code block copies its code as written, and only its code', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: anthologyMaterialBuilder,
        localizationsDelegates: anthologyLocalizationsDelegates,
        supportedLocales: AnthologyLocalizations.supportedLocales,
        home: Scaffold(
          body: MarkdownWidget(
            data: 'Some text.\n\n```c\nint x = 1;\nreturn x;\n```\n',
            config: MarkdownConfig(
              configs: <WidgetConfig>[
                PreConfig(wrapper: copyableCode('Copy the code', 'Copied')),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(CopyTextButton), findsOneWidget);
    await tester.tap(find.byTooltip('Copy the code'));
    await tester.pump();
    expect(copied, 'int x = 1;\nreturn x;');
    await tester.pump(CopyTextButton.confirmation);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
