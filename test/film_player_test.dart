import 'package:anthology/Media/Files/file_actions.dart';
import 'package:anthology/Media/Film/film_player.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology_test_support/fake_file_actions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<FakeFileActions> pump(WidgetTester tester) async {
    final FakeFileActions files = FakeFileActions();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: anthologyLocalizationsDelegates,
        supportedLocales: AnthologyLocalizations.supportedLocales,
        home: FileActionsScope(
          actions: files,
          child: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 640,
                child: FilmPlayer(
                  film: 'assets/cat.mp4',
                  still: 'packages/anthology/assets/images/cats/cat.png',
                  title: 'A cat walks by',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // The test bundle has no such picture; only the film matters here.
    tester.takeException();
    return files;
  }

  testWidgets('shows a named button on a 16:9 still, and no player yet', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final FakeFileActions files = await pump(tester);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Play film: A cat walks by')),
      isSemantics(isButton: true, hasTapAction: true, isFocusable: true),
    );
    expect(tester.getSize(find.byType(FilmPlayer)), const Size(640, 360));
    expect(find.byType(HtmlElementView), findsNothing);
    expect(files.opened, isEmpty);
    handle.dispose();
  });

  testWidgets('the keyboard starts it: in the page on the web, else outside', (
    WidgetTester tester,
  ) async {
    final FakeFileActions files = await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    tester.takeException();
    expect(
      find.byType(HtmlElementView),
      kIsWeb ? findsOneWidget : findsNothing,
    );
    expect(files.opened, kIsWeb ? isEmpty : <String>['assets/cat.mp4']);
  });
}
