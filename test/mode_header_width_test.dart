// A browser test serves no asset to rootBundle, so the real Roboto in setUpAll loads on the VM only.
@TestOn('vm')
library;

import 'package:anthology/Testing/real_fonts.dart';
import 'package:anthology/Widgets/mode_header.dart';
import 'package:anthology/app_shell.dart' show kAppShellFontFamily;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(loadAnthologyFonts);

  testWidgets('a phone keeps each word of four modes on one line', (
    WidgetTester tester,
  ) async {
    const List<String> words = <String>[
      'Discussion',
      'Agent',
      'Fichiers',
      'Dictée',
    ];
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: kAppShellFontFamily),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ModeHeader<String>(
              title: 'Assistant',
              modes: <PageMode<String>>[
                for (final String word in words)
                  (value: word, icon: const Icon(Icons.chat), label: word),
              ],
              mode: words.first,
            ),
          ),
        ),
      ),
    );
    expect(<double>{
      for (final String word in words) tester.getSize(find.text(word)).height,
    }, hasLength(1));
  });
}
