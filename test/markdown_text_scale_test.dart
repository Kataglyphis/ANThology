// The shipped pages are listed off disk.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/Media/copy_text_button.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/Footer/footer_page.dart';
import 'package:anthology/Testing/real_fonts.dart';
import 'package:anthology/Theme/kataglyphis_theme.dart';
import 'package:anthology/Widgets/Chat/agent_run_view.dart';
import 'package:anthology/Widgets/Chat/chat_panel.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/constants.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_attributes.dart';

/// One word for every place a page can hold text, so each is found by itself.
const String _sample = '''
# Title

Paragraph

- One
  - Two
    - Three

7. First
   8. Second
      9. Third

> Quote

| Head |
| :--- |
| Cell |

```dart
Code
```
''';

/// Text of the paragraph's size, whatever holds it.
const List<String> _body = <String>[
  'Paragraph',
  'One',
  'Two',
  'Three',
  'First',
  'Second',
  'Third',
  '7.',
  '8.',
  '9.',
  'Quote',
  'Cell',
];

const List<String> _all = <String>[..._body, 'Title', 'Head', 'Code'];

class _SampleBundle extends CachingAssetBundle {
  _SampleBundle([this.markdown = _sample]);

  final String markdown;

  @override
  Future<ByteData> load(String key) => key == 'sample.md'
      ? Future<ByteData>.value(ByteData.sublistView(utf8.encode(markdown)))
      : rootBundle.load(key);
}

/// Enlarges small text more than large text, as Android 14 does.
class _NonLinearScaler extends TextScaler {
  const _NonLinearScaler();

  @override
  double scale(double fontSize) =>
      fontSize <= 14 ? 2 * fontSize : 28 + 0.75 * (fontSize - 14);

  @override
  double get textScaleFactor => 2;
}

/// Shows [body] on a phone, high enough to paint all of it: an overflow is reported by the paint.
Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  double textScale = 1,
  TextScaler? textScaler,
  Locale locale = const Locale('de'),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 200000);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  rootBundle.clear();
  await tester.runAsync(() async {
    await bundledAssets();
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        theme: kataglyphisTheme(
          Brightness.light,
          ColorSeed.baseColor.color,
          'packages/anthology/Roboto',
        ),
        localizationsDelegates: anthologyLocalizationsDelegates,
        builder: anthologyMaterialBuilder,
        supportedLocales: AnthologyLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: Scaffold(body: body),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pump();
}

/// Lets markdown_widget's visibility timers lapse.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

/// How high the letters of [text] stand on the screen: at their size, their paragraph's scale and that of every span around it.
double _height(WidgetTester tester, String text) {
  final RenderParagraph paragraph = tester.renderObject(
    find.byWidgetPredicate(
      (Widget w) => w is RichText && w.text.toPlainText().contains(text),
    ),
  );
  final int start = paragraph.text.toPlainText().indexOf(text);
  final Rect letter = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + 1),
      )
      .first
      .toRect();
  return MatrixUtils.transformRect(
    paragraph.getTransformTo(null),
    letter,
  ).height;
}

/// The [_height] of every text of the sample that [body] shows.
Future<Map<String, double>> _heights(
  WidgetTester tester,
  Widget body,
  double textScale, [
  TextScaler? textScaler,
]) async {
  await _pump(tester, body, textScale: textScale, textScaler: textScaler);
  final Map<String, double> heights = <String, double>{
    for (final String text in _all) text: _height(tester, text),
  };
  await _unmount(tester);
  return heights;
}

Widget _page(String path, [AssetBundle? bundle]) => SingleChildScrollView(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: MarkdownFilePage(
      currentLocale: const Locale('de'),
      filePathDe: path,
      filePathEn: '',
      useLightMode: true,
      assetBundle: bundle,
    ),
  ),
);

void main() {
  setUpAll(loadAnthologyFonts);

  testWidgets('the German contact page fits a phone with text x2', (
    WidgetTester tester,
  ) async {
    final AnimationController animation = AnimationController(
      vsync: const TestVSync(),
    );
    addTearDown(animation.dispose);
    final (AppAttributes attributes, Footer footer) = testAppAttributes(
      animation,
    );
    await _pump(
      tester,
      FooterPage(
        appAttributes: attributes,
        footer: footer,
        filePathDe: 'assets/documents/footer/contactDe.md',
        filePathEn: 'assets/documents/footer/contactEn.md',
      ),
      textScale: 2,
    );
    expect(
      find.textContaining('respektvollen Umgang', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await _unmount(tester);
  });

  final List<String> pages = <String>[
    for (final FileSystemEntity f in Directory(
      'assets/documents',
    ).listSync(recursive: true))
      if (f.path.endsWith('.md')) f.path.replaceAll(r'\', '/'),
  ]..sort();
  for (final String page in pages) {
    testWidgets('$page fits a phone with text x2', (WidgetTester tester) async {
      await _pump(tester, _page(page), textScale: 2);
      expect(find.byType(RichText), findsWidgets);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  for (final double textScale in <double>[1, 2]) {
    testWidgets(
      'list text of every depth has the size of the page text, text x$textScale',
      (WidgetTester tester) async {
        final Map<String, double> heights = await _heights(
          tester,
          _page('sample.md', _SampleBundle()),
          textScale,
        );
        for (final String text in _body) {
          expect(
            heights[text],
            closeTo(heights['Paragraph']!, 1),
            reason: text,
          );
        }
      },
    );
  }

  for (final (String name, Widget body) in <(String, Widget)>[
    ('a page', _page('sample.md', _SampleBundle())),
    (
      'a chat answer',
      const ChatBubble(
        entry: ChatEntry(role: ChatRole.assistant, text: _sample),
      ),
    ),
    (
      "an agent's step",
      AgentStepTile(step: AgentStepView(index: 0)..text.write(_sample)),
    ),
  ]) {
    testWidgets('text x2 doubles every text of $name once', (
      WidgetTester tester,
    ) async {
      final Map<String, double> normal = await _heights(tester, body, 1);
      final Map<String, double> large = await _heights(tester, body, 2);
      for (final String text in _all) {
        expect(large[text], closeTo(2 * normal[text]!, 2), reason: text);
      }
    });
  }

  testWidgets('a non-linear text scale sizes every text by its own font size', (
    WidgetTester tester,
  ) async {
    const TextScaler scaler = _NonLinearScaler();
    final Widget page = _page('sample.md', _SampleBundle());
    final Map<String, double> normal = await _heights(tester, page, 1);
    final Map<String, double> large = await _heights(tester, page, 1, scaler);
    final double titleSize = kataglyphisTheme(
      Brightness.light,
      ColorSeed.baseColor.color,
      'packages/anthology/Roboto',
    ).textTheme.headlineMedium!.fontSize!;
    for (final String text in _all) {
      final double size = switch (text) {
        'Title' => titleSize,
        // The highlighter leaves a plain word at the default size.
        'Code' => kDefaultFontSize,
        _ => 16,
      };
      expect(
        large[text],
        closeTo(normal[text]! * scaler.scale(size) / size, 1),
        reason: text,
      );
    }
  });

  for (final (String marker, String name) in <(String, String)>[
    ('-', 'bulleted'),
    ('1.', 'numbered'),
  ]) {
    testWidgets('a $name list of depth 5 fits a phone with text x2', (
      WidgetTester tester,
    ) async {
      final String list = <String>[
        for (int depth = 0; depth < 5; depth++)
          '${' ' * (marker.length + 1) * depth}$marker Item$depth',
      ].join('\n');
      await _pump(
        tester,
        _page('sample.md', _SampleBundle(list)),
        textScale: 2,
      );
      expect(find.textContaining('Item4', findRichText: true), findsWidgets);
      expect(tester.takeException(), isNull);
      await _unmount(tester);
    });
  }

  for (final double textScale in <double>[1, 1.3, 2, 3]) {
    testWidgets('a two-digit list number stays on one line, text x$textScale', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        _page('sample.md', _SampleBundle('9. Nine\n10. Ten')),
        textScale: textScale,
      );
      double height(String number) =>
          tester.getSize(find.text(number, findRichText: true)).height;
      expect(height('10.'), height('9.'));
      await _unmount(tester);
    });
  }

  testWidgets('the tooltip follows a text size that changes on an open page', (
    WidgetTester tester,
  ) async {
    Future<double> shown(double before, double after) async {
      await _pump(
        tester,
        _page('sample.md', _SampleBundle()),
        textScale: before,
      );
      tester.platformDispatcher.textScaleFactorTestValue = after;
      await tester.pump();
      await tester.longPress(find.byType(CopyTextButton));
      await tester.pump(const Duration(seconds: 1));
      final double height = _height(tester, 'Code kopieren');
      await _unmount(tester);
      return height;
    }

    final double normal = await shown(1, 1);
    expect(await shown(1, 2), closeTo(2 * normal, 2));
    expect(await shown(2, 1), closeTo(normal, 1));
    expect(await shown(2, 3), closeTo(3 * normal, 2));
  });

  testWidgets("text x2 doubles the tooltip of a code block's button", (
    WidgetTester tester,
  ) async {
    const String tooltip = 'Code kopieren';
    Future<double> shown(double textScale) async {
      await _pump(
        tester,
        _page('sample.md', _SampleBundle()),
        textScale: textScale,
      );
      await tester.longPress(find.byType(CopyTextButton));
      await tester.pump(const Duration(seconds: 1));
      final double height = _height(tester, tooltip);
      await _unmount(tester);
      return height;
    }

    final double normal = await shown(1);
    expect(await shown(2), closeTo(2 * normal, 2));
  });
}
