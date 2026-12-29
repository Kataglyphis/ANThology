import 'package:anthology/Media/copy_text_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// What lands on the clipboard from here on.
List<String?> _clipboard(WidgetTester tester) {
  final List<String?> copied = <String?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (MethodCall call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add(
          (call.arguments as Map<dynamic, dynamic>)['text'] as String?,
        );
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
  return copied;
}

void main() {
  testWidgets('copies the text, ticks, then offers to copy again', (
    WidgetTester tester,
  ) async {
    final List<String?> copied = _clipboard(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CopyTextButton(
            text: 'hello@example.org',
            tooltip: 'Copy the address',
            copiedTooltip: 'Copied',
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.content_copy), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(copied, <String>['hello@example.org']);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byTooltip('Copied'), findsOneWidget);

    await tester.pump(CopyTextButton.confirmation);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.content_copy), findsOneWidget);
    expect(find.byTooltip('Copy the address'), findsOneWidget);
  });

  testWidgets('labelled, it says what it does and that it is done', (
    WidgetTester tester,
  ) async {
    final List<String?> copied = _clipboard(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CopyTextButton(
            text: 'hello@example.org',
            tooltip: 'Copy the address',
            copiedTooltip: 'Copied',
            labelled: true,
          ),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Copy the address'));
    await tester.pumpAndSettle();
    expect(copied, <String>['hello@example.org']);
    expect(find.widgetWithText(FilledButton, 'Copied'), findsOneWidget);
    await tester.pump(CopyTextButton.confirmation);
    await tester.pumpAndSettle();
    expect(find.text('Copy the address'), findsOneWidget);
  });

  testWidgets('is large enough to tap', (WidgetTester tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CopyTextButton(
              text: 'hello@example.org',
              tooltip: 'Copy the address',
              copiedTooltip: 'Copied',
            ),
          ),
        ),
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
