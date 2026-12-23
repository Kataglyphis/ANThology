import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('palette search', () {
    final List<String> ran = <String>[];
    PaletteCommand c(String title, [List<String> keywords = const []]) =>
        PaletteCommand(
          title: title,
          icon: Icons.circle,
          keywords: keywords,
          run: () => ran.add(title),
        );
    final List<PaletteCommand> all = <PaletteCommand>[
      c('Über mich', <String>['about', 'whoami']),
      c('Dokumente', <String>['cv', 'lebenslauf']),
      c('Bücher'),
      c('AI Spielwiese', <String>['blog']),
    ];

    test('an empty query keeps every command in order', () {
      expect(filterCommands(all, '  '), all);
    });

    test('every word must match title or keywords, any case', () {
      expect(filterCommands(all, 'CV').map((e) => e.title), <String>[
        'Dokumente',
      ]);
      expect(filterCommands(all, 'blog spiel').single.title, 'AI Spielwiese');
      expect(filterCommands(all, 'blog cv'), isEmpty);
    });

    test('a title that starts with the query comes first', () {
      final List<PaletteCommand> cmds = <PaletteCommand>[
        c('Lizenzen', <String>['bücher']),
        c('Bücher'),
      ];
      expect(filterCommands(cmds, 'bü').first.title, 'Bücher');
    });

    testWidgets('Escape closes it above the navigator, where apps put it', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (_, Widget? child) => CommandPalette(
            commands: (_) => all,
            texts: (_) => PaletteTexts(hint: 'Go to', noMatch: (q) => q),
            child: child!,
          ),
          home: const Text('page'),
        ),
      );
      CommandPalette.open(tester.element(find.text('page')));
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Go to'), findsNothing);
    });

    testWidgets('Ctrl+K opens it, typing filters, Enter runs, Escape closes', (
      WidgetTester tester,
    ) async {
      ran.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandPalette(
              commands: (_) => all,
              texts: (_) =>
                  PaletteTexts(hint: 'Go to', noMatch: (q) => 'none: $q'),
              child: const Text('page'),
            ),
          ),
        ),
      );
      expect(find.text('Go to'), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsOneWidget);
      expect(find.text('Bücher'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pump();
      expect(find.text('none: xyz'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'lebenslauf');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(ran, <String>['Dokumente']);
      expect(find.text('Go to'), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsNothing);
      expect(find.text('page'), findsOneWidget);
    });

    testWidgets('typing filters where apps put it: above the navigator', (
      WidgetTester tester,
    ) async {
      // MaterialApp.builder sits above the navigator's overlay, which the field's selection handles need.
      await tester.pumpWidget(
        MaterialApp(
          builder: (BuildContext context, Widget? child) => CommandPalette(
            commands: (_) => all,
            texts: (_) =>
                PaletteTexts(hint: 'Go to', noMatch: (q) => 'none: $q'),
            child: child!,
          ),
          home: const Text('page'),
        ),
      );
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'cv');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Dokumente'), findsOneWidget);
      expect(find.text('Bücher'), findsNothing);
    });

    testWidgets('a button below the palette can tell it is there and open it', (
      WidgetTester tester,
    ) async {
      final List<bool> available = <bool>[];
      Widget probe() => Builder(
        builder: (BuildContext context) {
          available.add(CommandPalette.isAvailable(context));
          return TextButton(
            onPressed: () => CommandPalette.open(context),
            child: const Text('search'),
          );
        },
      );
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: probe())));
      expect(available.last, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandPalette(
              commands: (_) => all,
              texts: (_) =>
                  PaletteTexts(hint: 'Go to', noMatch: (q) => 'none: $q'),
              child: probe(),
            ),
          ),
        ),
      );
      expect(available.last, isTrue);
      await tester.tap(find.text('search'));
      await tester.pumpAndSettle();
      expect(find.text('Go to'), findsOneWidget);
    });

    testWidgets('arrow keys move the selection that Enter runs', (
      WidgetTester tester,
    ) async {
      ran.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandPalette(
              commands: (_) => all,
              texts: (_) => PaletteTexts(hint: 'Go to', noMatch: (q) => q),
              child: Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => CommandPalette.open(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(ran, <String>['Bücher']);
    });
  });
}
