import 'package:anthology/Media/Download/download_file_icon.dart';
import 'package:anthology/Media/Files/file.dart';
import 'package:anthology/Pages/Home/Widgets/brightness_button.dart';
import 'package:anthology/Pages/Home/Widgets/language_button.dart';
import 'package:anthology/SocialMedia/social_media_widgets.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {Brightness brightness = Brightness.dark}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      builder: anthologyMaterialBuilder,
      localizationsDelegates: anthologyLocalizationsDelegates,
      supportedLocales: AnthologyLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'the shell, footer and file buttons name themselves and keep a 48 px target (${brightness.name})',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            brightness: brightness,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrightnessButton(
                  handleBrightnessChange: (_) {},
                  message: 'Theme',
                ),
                LanguageButton(
                  supportedLocales: const ['en', 'de'],
                  currentLanguageIndex: 0,
                  handleLanguageSelect: (_) {},
                  title: 'Language',
                ),
                LanguageButton(
                  supportedLocales: const ['en', 'de'],
                  currentLanguageIndex: 0,
                  handleLanguageSelect: (_) {},
                  title: 'Language',
                  compact: false,
                ),
                SocialMediaWidgets(
                  socialMediaLinksConfig: {
                    'GitHub': ExternalLinkConfig(
                      host: 'github.com',
                      path: '/x',
                    ),
                  },
                ),
                SizedBox(
                  width: 300,
                  child: ListTile(
                    dense: true,
                    leading: FileDownloadIcon(
                      document: File(
                        title: 'a.pdf',
                        additionalInfo: '',
                        baseDir: 'assets/',
                      ),
                    ),
                    title: const Text('a.pdf'),
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        expect(find.byTooltip('Theme'), findsOneWidget);
        expect(find.byTooltip('Language'), findsNWidgets(2));
        expect(find.byTooltip('GitHub'), findsOneWidget);
        expect(find.byTooltip('Download'), findsOneWidget);
        semantics.dispose();
      },
    );
  }
}
