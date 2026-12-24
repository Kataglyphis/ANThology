@TestOn('vm')
library;

import 'dart:io';

import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:anthology/Theme/kataglyphis_theme.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/app_shell.dart';
import 'package:anthology/constants.dart';
import 'package:flutter_test/flutter_test.dart';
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
        expect(s.secondaryContainer, isNot(s.surfaceContainerHighest));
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

      test('every part is square and lies flat', () {
        final ThemeData theme = _theme(brightness);
        final Set<WidgetState> idle = <WidgetState>{};
        final List<ShapeBorder?> shapes = <ShapeBorder?>[
          theme.cardTheme.shape,
          theme.chipTheme.shape,
          theme.dialogTheme.shape,
          theme.listTileTheme.shape,
          theme.popupMenuTheme.shape,
          theme.snackBarTheme.shape,
          theme.navigationBarTheme.indicatorShape,
          theme.navigationRailTheme.indicatorShape,
          theme.elevatedButtonTheme.style?.shape?.resolve(idle),
          theme.filledButtonTheme.style?.shape?.resolve(idle),
          theme.iconButtonTheme.style?.shape?.resolve(idle),
          theme.outlinedButtonTheme.style?.shape?.resolve(idle),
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
        expect(theme.cardTheme.elevation, 0);
        expect(theme.appBarTheme.elevation, 0);
      });
    });
  }
}
