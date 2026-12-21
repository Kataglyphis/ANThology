import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Media/Files/file_tile.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  double width, {
  double tileWidth = double.infinity,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: anthologyMaterialBuilder,
      localizationsDelegates: anthologyLocalizationsDelegates,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: tileWidth,
            child: FileTile(
              currentDocument: File(
                title: 'Thesis.PDF',
                additionalInfo: 'PDF, 47 MB',
                baseDir: 'assets/',
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  test('the icon follows the file type, case aside', () {
    expect(fileTypeIcon('a/Thesis.PDF'), Icons.picture_as_pdf_outlined);
    expect(fileTypeIcon('photo.jpeg'), Icons.image_outlined);
    expect(fileTypeIcon('notes.txt'), Icons.description_outlined);
  });

  testWidgets(
    'a wide row shows the type icon, a phone or a narrow card keeps the width for the label',
    (tester) async {
      await _pump(tester, 1024);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
      await _pump(tester, 390);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsNothing);
      expect(find.text('Thesis.PDF'), findsOneWidget);
      await _pump(tester, 1024, tileWidth: 320);
      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsNothing);
    },
  );
}
