import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_table.dart';
import 'package:anthology/Media/Files/file_tile.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, FileTable table) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('en'),
    builder: anthologyMaterialBuilder,
    localizationsDelegates: anthologyLocalizationsDelegates,
    supportedLocales: AnthologyLocalizations.supportedLocales,
    home: Scaffold(body: table),
  ),
);

void main() {
  final List<File> docs = <File>[
    for (final String title in <String>['b.pdf', 'a.pdf', 'c.zip'])
      File(baseDir: 'files/', title: title, additionalInfo: '1 MB'),
  ];

  testWidgets('each file gets a row to open, in the order given', (
    WidgetTester tester,
  ) async {
    await _pump(tester, FileTable(docs: docs, title: 'Documents'));
    expect(find.text('Documents'), findsOneWidget);
    expect(
      tester
          .widgetList<FileTile>(find.byType(FileTile))
          .map((FileTile tile) => tile.currentDocument),
      docs,
    );
    expect(find.text('Open'), findsNWidgets(3));
  });

  testWidgets('without files there is no title either', (
    WidgetTester tester,
  ) async {
    await _pump(tester, const FileTable(docs: <File>[], title: 'Documents'));
    expect(find.text('Documents'), findsNothing);
  });
}
