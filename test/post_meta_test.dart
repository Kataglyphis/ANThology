import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/post_meta.dart';
import 'package:anthology/l10n/anthology_localizations.dart';

void main() {
  testWidgets('the line shows the date and, once read, the reading time', (
    WidgetTester tester,
  ) async {
    final String prose = List<String>.filled(450, 'Wort').join(' ');
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (ByteData? message) async =>
          ByteData.sublistView(Uint8List.fromList(prose.codeUnits)),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AnthologyLocalizations.localizationsDelegates,
        supportedLocales: AnthologyLocalizations.supportedLocales,
        home: Scaffold(
          body: PostMeta(
            lastModified: '03.04.2024',
            filePath: 'post_meta_test.md',
            route: '/aiBlog',
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text('Last modified 03.04.2024 · 3 min read'), findsOneWidget);
  });
}
