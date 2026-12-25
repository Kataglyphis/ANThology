@TestOn('vm')
library;

import 'dart:io';

import 'package:anthology/Decoration/hover_card.dart';
import 'package:anthology/Media/Markdown/markdown_page.dart';
import 'package:anthology/Pages/content_page.dart';
import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:anthology/Theme/kataglyphis_theme.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/constants.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:markdown_widget/markdown_widget.dart' show PreConfig;
import 'package:material_ui/material_ui.dart';

const String _brandCss = 'third_party/ANTfrastructure/shared/web/css/brand.css';

ThemeData _theme(Brightness brightness, [Color? seed]) => kataglyphisTheme(
  brightness,
  seed ?? ColorSeed.baseColor.color,
  kAppShellFontFamily,
);

/// WCAG's contrast of [a] on [b].
double _contrast(Color a, Color b) {
  final double x = a.computeLuminance() + 0.05;
  final double y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

Map<String, Color> _roles(KataglyphisColors c) => <String, Color>{
  'page': c.page,
  'panel': c.panel,
  'tint': c.tint,
  'line': c.line,
  'text': c.text,
  'text-muted': c.textMuted,
  'accent': c.accent,
  'on-accent': c.onAccent,
  'link': c.link,
  'warning': c.warning,
  'danger': c.danger,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The real Roboto: the test font's square glyphs make every title too wide.
  setUpAll(() async {
    final FontLoader roboto = FontLoader(kAppShellFontFamily)
      ..addFont(rootBundle.load('assets/fonts/Roboto/Roboto-Bold.ttf'));
    await roboto.load();
  });

  test('the colours are the ones in the hub\'s brand.css', () {
    final String css = File(_brandCss).readAsStringSync();
    Color hex(String value) => Color(0xff000000 | int.parse(value, radix: 16));
    for (final String role in _roles(KataglyphisColors.light).keys) {
      final RegExpMatch? pair = RegExp(
        '--kg-$role: light-dark\\(#([0-9a-f]{6}), #([0-9a-f]{6})\\);',
      ).firstMatch(css);
      expect(pair, isNotNull, reason: '--kg-$role is gone from $_brandCss');
      expect(_roles(KataglyphisColors.light)[role], hex(pair![1]!));
      expect(_roles(KataglyphisColors.dark)[role], hex(pair[2]!));
    }
  });

  for (final Brightness brightness in Brightness.values) {
    group(brightness.name, () {
      test(
        'the shell\'s default seed gives the brand, another one Material',
        () {
          final KataglyphisColors brand = KataglyphisColors.of(brightness);
          final ColorScheme own = _theme(brightness).colorScheme;
          expect(own.primary, brand.accent);
          expect(own.surface, brand.page);
          expect(own.surfaceContainerLow, brand.panel);
          final ThemeData picked = _theme(brightness, Colors.indigo);
          expect(
            picked.colorScheme.primary,
            ColorScheme.fromSeed(
              seedColor: Colors.indigo,
              brightness: brightness,
            ).primary,
          );
          expect(picked.extension<StatusColors>(), isNull);
        },
      );

      test('every text colour reads on every surface it stands on', () {
        final ThemeData theme = _theme(brightness);
        final ColorScheme s = theme.colorScheme;
        final StatusColors status = theme.extension<StatusColors>()!;
        final List<Color> surfaces = <Color>[
          s.surface,
          s.surfaceContainerLow,
          s.surfaceContainerHigh,
          s.surfaceContainerHighest,
        ];
        final List<(String, Color, Color)> pairs = <(String, Color, Color)>[
          for (final Color surface in surfaces) ...<(String, Color, Color)>[
            ('onSurface', s.onSurface, surface),
            ('onSurfaceVariant', s.onSurfaceVariant, surface),
            ('primary', s.primary, surface),
            ('tertiary', s.tertiary, surface),
            ('error', s.error, surface),
          ],
          ('onPrimary', s.onPrimary, s.primary),
          ('onPrimaryContainer', s.onPrimaryContainer, s.primaryContainer),
          (
            'onSecondaryContainer',
            s.onSecondaryContainer,
            s.secondaryContainer,
          ),
          ('onTertiary', s.onTertiary, s.tertiary),
          ('onTertiaryContainer', s.onTertiaryContainer, s.tertiaryContainer),
          ('onError', s.onError, s.error),
          ('onErrorContainer', s.onErrorContainer, s.errorContainer),
          ('onInverseSurface', s.onInverseSurface, s.inverseSurface),
          ('inversePrimary', s.inversePrimary, s.inverseSurface),
          for (final StatusToneColors tone in <StatusToneColors>[
            status.success,
            status.warning,
          ]) ...<(String, Color, Color)>[
            ('onStatus', tone.onContainer, tone.container),
          ],
        ];
        for (final (String name, Color front, Color back) in pairs) {
          expect(
            _contrast(front, back),
            greaterThanOrEqualTo(4.5),
            reason: '$name $front on $back',
          );
        }
        // The icon of a notice, not a text: 3 to 1.
        for (final (Color icon, Color ground) in <(Color, Color)>[
          (status.success.foreground, status.success.container),
          (status.warning.foreground, status.warning.container),
          (s.error, s.errorContainer),
        ]) {
          expect(_contrast(icon, ground), greaterThanOrEqualTo(3));
        }
      });

      test('a filled part shows on the page, a control shows its edge', () {
        final ThemeData theme = _theme(brightness);
        final ColorScheme s = theme.colorScheme;
        for (final Color fill in <Color>[
          s.surfaceContainerHigh,
          s.surfaceContainerHighest,
          s.secondaryContainer,
        ]) {
          expect(fill, isNot(s.surface));
          expect(fill, isNot(s.surfaceContainerLow));
        }
        expect(
          <Color>{s.primary, s.secondary, s.tertiary, s.error},
          hasLength(4),
          reason: 'a colour that tells two things apart',
        );
        expect(
          <Color>{
            s.surfaceContainerHigh,
            s.primaryContainer,
            s.secondaryContainer,
            s.tertiaryContainer,
            s.errorContainer,
          },
          hasLength(5),
          reason: 'a ground that tells two things apart',
        );
        for (final Color? track in <Color?>[
          theme.sliderTheme.inactiveTrackColor,
          theme.progressIndicatorTheme.linearTrackColor,
        ]) {
          for (final Color ground in <Color>[
            s.surface,
            s.surfaceContainerLow,
            s.surfaceContainerHigh,
          ]) {
            expect(
              _contrast(Color.alphaBlend(track!, ground), ground),
              greaterThan(1.5),
            );
          }
        }
        final InputBorder field = theme.inputDecorationTheme.enabledBorder!;
        final BorderSide button = theme.outlinedButtonTheme.style!.side!
            .resolve(<WidgetState>{})!;
        for (final BorderSide edge in <BorderSide>[field.borderSide, button]) {
          for (final Color ground in <Color>[
            s.surface,
            s.surfaceContainerLow,
            s.surfaceContainerHighest,
          ]) {
            expect(_contrast(edge.color, ground), greaterThanOrEqualTo(3));
          }
        }
      });

      for (final Color? seed in <Color?>[null, Colors.indigo]) {
        test('every part is square and lies flat, ${seed ?? 'the brand'}', () {
          final ThemeData theme = _theme(brightness, seed);
          final Set<WidgetState> idle = <WidgetState>{};
          final InputDecorationThemeData field = theme.inputDecorationTheme;
          final List<ShapeBorder?> shapes = <ShapeBorder?>[
            theme.cardTheme.shape,
            theme.chipTheme.shape,
            theme.dialogTheme.shape,
            theme.floatingActionButtonTheme.shape,
            theme.listTileTheme.shape,
            theme.menuTheme.style?.shape?.resolve(idle),
            theme.popupMenuTheme.shape,
            theme.snackBarTheme.shape,
            theme.navigationBarTheme.indicatorShape,
            theme.navigationRailTheme.indicatorShape,
            theme.elevatedButtonTheme.style?.shape?.resolve(idle),
            theme.filledButtonTheme.style?.shape?.resolve(idle),
            theme.iconButtonTheme.style?.shape?.resolve(idle),
            theme.outlinedButtonTheme.style?.shape?.resolve(idle),
            theme.segmentedButtonTheme.style?.shape?.resolve(idle),
            theme.textButtonTheme.style?.shape?.resolve(idle),
          ];
          for (final ShapeBorder? shape in shapes) {
            expect(
              shape,
              isA<RoundedRectangleBorder>().having(
                (RoundedRectangleBorder s) => s.borderRadius,
                'corners',
                BorderRadius.zero,
              ),
            );
          }
          for (final InputBorder? border in <InputBorder?>[
            field.border,
            field.enabledBorder,
            field.disabledBorder,
            field.errorBorder,
            field.focusedErrorBorder,
            field.focusedBorder,
          ]) {
            expect(
              border,
              isA<OutlineInputBorder>().having(
                (OutlineInputBorder b) => b.borderRadius,
                'corners',
                BorderRadius.zero,
              ),
            );
            expect(border!.borderSide.style, BorderStyle.solid);
          }
          expect(
            (theme.tooltipTheme.decoration! as BoxDecoration).borderRadius,
            BorderRadius.zero,
          );
          expect(theme.scrollbarTheme.radius, Radius.zero);
          expect(theme.cardTheme.elevation, 0);
          expect(theme.appBarTheme.elevation, 0);
          expect(theme.floatingActionButtonTheme.elevation, 0);
        });
      }

      testWidgets('a hovered card takes the tint and stays where it is', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: _theme(brightness),
            home: const Center(
              child: HoverCard(child: SizedBox(width: 120, height: 60)),
            ),
          ),
        );
        AnimatedContainer card() =>
            tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
        BoxDecoration box() => card().decoration! as BoxDecoration;
        final ColorScheme s = _theme(brightness).colorScheme;
        expect(box().color, s.surfaceContainerLow);
        final TestGesture mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.byType(HoverCard)));
        await tester.pumpAndSettle();
        expect(box().color, s.surfaceContainerHighest);
        expect(box().borderRadius, BorderRadius.zero);
        expect(box().boxShadow, isNull);
        expect(card().transform, isNull);
      });

      testWidgets(
        'a disabled outlined button steps back, a focused one stands out',
        (WidgetTester tester) async {
          final ThemeData theme = _theme(brightness);
          BorderSide side(Set<WidgetState> states) =>
              theme.outlinedButtonTheme.style!.side!.resolve(states)!;
          expect(
            side(<WidgetState>{WidgetState.disabled}).color,
            theme.colorScheme.outlineVariant,
          );
          expect(
            side(<WidgetState>{WidgetState.focused}).color,
            theme.colorScheme.primary,
          );
        },
      );
    });
  }

  test('titles are larger than Material\'s, and bold', () {
    final TextTheme own = _theme(Brightness.light).textTheme;
    final TextTheme material = Typography.englishLike2021;
    for (final (TextStyle? mine, TextStyle? theirs)
        in <(TextStyle?, TextStyle?)>[
          (own.displayLarge, material.displayLarge),
          (own.displayMedium, material.displayMedium),
          (own.displaySmall, material.displaySmall),
          (own.headlineLarge, material.headlineLarge),
          (own.headlineMedium, material.headlineMedium),
          (own.headlineSmall, material.headlineSmall),
        ]) {
      expect(mine!.fontSize, greaterThan(theirs!.fontSize!));
      expect(mine.fontWeight, FontWeight.w700);
    }
  });

  testWidgets('a long German title stays on one line on a phone', (
    WidgetTester tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 780);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(Brightness.light),
        home: const Material(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: PageHeader(title: 'Datenschutzerklärung'),
          ),
        ),
      ),
    );
    const String title = 'Datenschutzerklärung';
    final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
      find.text(title),
    );
    expect(
      paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: title.length),
      ),
      hasLength(1),
    );
  });

  test('a code block is square on a light page and on a dark one', () {
    for (final bool dark in <bool>[false, true]) {
      final BoxDecoration box =
          codeBlocks(dark: dark).decoration as BoxDecoration;
      expect(box.borderRadius, BorderRadius.zero);
    }
  });

  test('every colour of a code block reads on its ground, light and dark', () {
    for (final bool dark in <bool>[false, true]) {
      final PreConfig block = codeBlocks(dark: dark);
      final Color ground = (block.decoration as BoxDecoration).color!;
      for (final MapEntry<String, TextStyle> token in block.theme.entries) {
        if (token.value.color case final Color color) {
          expect(
            _contrast(color, ground),
            greaterThanOrEqualTo(4.5),
            reason: '${token.key}, dark: $dark',
          );
        }
      }
    }
  });

  test('the old name gives the same theme', () {
    final ThemeData old = editorialTheme(
      Brightness.light,
      ColorSeed.baseColor.color,
      kAppShellFontFamily,
    );
    expect(old.colorScheme, _theme(Brightness.light).colorScheme);
    expect(old.textTheme, _theme(Brightness.light).textTheme);
  });
}
