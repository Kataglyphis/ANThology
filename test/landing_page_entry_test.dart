import 'package:anthology/Pages/LandingPage/landing_page_entry.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a landing card lays out, its file row included', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: anthologyLocalizationsDelegates,
        builder: anthologyMaterialBuilder,
        supportedLocales: AnthologyLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: LandingPageEntry(
              label: 'Label',
              routerPath: '/post',
              headline: 'Headline',
              imagePath: 'assets/images/logo.png',
              description: 'Description',
              lastModified: '2026-12-22',
              fileTitle: 'paper.pdf',
              fileAdditionalInfo: '1 MB',
              fileBaseDir: 'assets/documents/',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('paper.pdf'), findsOneWidget);
  });
}
