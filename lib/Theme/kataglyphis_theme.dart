import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:anthology/Widgets/Status/status_widgets.dart';
import 'package:anthology/constants.dart';
import 'package:material_ui/material_ui.dart';

/// The old name, until both apps use [kataglyphisTheme].
ThemeData editorialTheme(Brightness brightness, Color seed, String font) =>
    kataglyphisTheme(brightness, seed, font);

/// The family's look for `KataglyphisAppShell.themeBuilder`: the brand's colours, flat square parts, large titles.
///
/// Another [seed] than the shell's default keeps the shapes and takes Material's colours for that seed.
ThemeData kataglyphisTheme(
  Brightness brightness,
  Color seed,
  String fontFamily,
) {
  final KataglyphisColors brand = KataglyphisColors.of(brightness);
  final bool own = seed == ColorSeed.baseColor.color;
  final ColorScheme picked = own
      ? _brandScheme(brightness, brand)
      : ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  // A tint instead of Material's solid red: an error says what to do next, it does not shout.
  final ColorScheme scheme = picked.copyWith(
    errorContainer: Color.alphaBlend(
      picked.error.withValues(alpha: 0.14),
      picked.surface,
    ),
    onErrorContainer: picked.onSurface,
  );
  final ThemeData base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: fontFamily,
    // Web on a desktop defaults to compact density, which shrinks buttons under a finger's size.
    visualDensity: VisualDensity.standard,
  );
  // ThemeData's own text theme carries no sizes until Theme.of adds them; component styles copied from it need them now.
  final TextTheme text = _textTheme(
    Typography.englishLike2021.merge(base.textTheme),
    scheme,
  );
  const RoundedRectangleBorder square = RoundedRectangleBorder(
    borderRadius: kataglyphisCorners,
  );
  // A shadow does not show on the dark page, so a layer above it needs an edge.
  final RoundedRectangleBorder layer = square.copyWith(
    side: BorderSide(color: scheme.outlineVariant),
  );
  // At least 44 logical pixels high: the smallest target a thumb hits reliably.
  const Size touch = Size(64, 44);
  const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 12,
  );
  final TextStyle? buttonLabel = text.labelLarge?.copyWith(
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  final Color track = scheme.outline.withValues(alpha: 0.4);
  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: kataglyphisCorners,
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    textTheme: text,
    extensions: <ThemeExtension<dynamic>>[if (own) _statusColors(brand)],
    scaffoldBackgroundColor: scheme.surface,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 20,
      titleTextStyle: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: scheme.onSurface,
      ),
      shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.secondaryContainer,
      indicatorShape: square,
      selectedIconTheme: IconThemeData(color: scheme.onSecondaryContainer),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      selectedLabelTextStyle: text.labelLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: text.labelLarge?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: scheme.secondaryContainer,
      indicatorShape: square,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      labelTextStyle: WidgetStateProperty.resolveWith(
        // 11 px: six destinations leave a 390 px phone about 65 px for "Dokumente" or "Startseite".
        (Set<WidgetState> states) => text.labelSmall?.copyWith(
          letterSpacing: 0,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: touch,
        padding: buttonPadding,
        shape: square,
        textStyle: buttonLabel,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
            minimumSize: touch,
            padding: buttonPadding,
            shape: square,
            textStyle: buttonLabel,
          ).copyWith(
            // The hairline of the cards is too faint to show where a control ends.
            side: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) => states.contains(WidgetState.disabled)
                  ? BorderSide(color: scheme.outlineVariant)
                  : states.contains(WidgetState.focused)
                  ? BorderSide(color: scheme.primary, width: 2)
                  : BorderSide(color: scheme.outline),
            ),
          ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 40),
        shape: square,
        textStyle: buttonLabel,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: touch,
        padding: buttonPadding,
        shape: square,
        textStyle: buttonLabel,
        elevation: 0,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(shape: square),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      foregroundColor: scheme.primary,
      shape: square.copyWith(side: BorderSide(color: scheme.outline)),
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: square,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: kataglyphisCorners,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    // Material rules a line above and below an open tile, darker than every other line here.
    expansionTileTheme: const ExpansionTileThemeData(shape: Border()),
    listTileTheme: ListTileThemeData(
      shape: square,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    chipTheme: ChipThemeData(
      shape: square,
      side: BorderSide(color: scheme.outlineVariant),
      labelStyle: text.labelLarge,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: field(scheme.outline),
      enabledBorder: field(scheme.outline),
      disabledBorder: field(scheme.outlineVariant),
      errorBorder: field(scheme.error),
      focusedErrorBorder: field(scheme.error, 2),
      focusedBorder: field(scheme.primary, 2),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: layer,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: layer,
      elevation: 3,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(shape: WidgetStatePropertyAll<OutlinedBorder>(layer)),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: kataglyphisCorners,
      ),
      textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: square,
    ),
    sliderTheme: SliderThemeData(trackHeight: 4, inactiveTrackColor: track),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) =>
            states.contains(WidgetState.hovered) ? 8 : 5,
      ),
      radius: Radius.zero,
      thumbColor: WidgetStatePropertyAll<Color>(
        scheme.onSurfaceVariant.withValues(alpha: 0.35),
      ),
      crossAxisMargin: 2,
      mainAxisMargin: 4,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: track,
    ),
  );
}

/// Large, tight titles as on the slides; body text with room between the lines.
TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
  TextStyle? title(TextStyle? s, double size, double tracking) => s?.copyWith(
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: tracking,
    height: 1.1,
    color: scheme.onSurface,
  );
  return base.copyWith(
    displayLarge: title(base.displayLarge, 64, -1.5),
    displayMedium: title(base.displayMedium, 52, -1.0),
    displaySmall: title(base.displaySmall, 44, -0.8),
    headlineLarge: title(base.headlineLarge, 36, -0.6),
    headlineMedium: title(base.headlineMedium, 30, -0.4),
    headlineSmall: title(base.headlineSmall, 25, -0.2),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    // Material spaces body text out for small screens; at reading sizes it looks loose.
    bodyLarge: base.bodyLarge?.copyWith(height: 1.6, letterSpacing: 0),
    bodyMedium: base.bodyMedium?.copyWith(height: 1.55, letterSpacing: 0),
    bodySmall: base.bodySmall?.copyWith(height: 1.5, letterSpacing: 0.1),
    labelMedium: base.labelMedium?.copyWith(letterSpacing: 0.1),
    labelSmall: base.labelSmall?.copyWith(letterSpacing: 0.2),
  );
}

/// Material's roles in the brand's colours. The surfaces take two steps only: a panel on the page, and a tint.
ColorScheme _brandScheme(Brightness brightness, KataglyphisColors brand) {
  final KataglyphisColors other = KataglyphisColors.of(
    brightness == Brightness.dark ? Brightness.light : Brightness.dark,
  );
  return ColorScheme(
    brightness: brightness,
    primary: brand.accent,
    onPrimary: brand.onAccent,
    primaryContainer: _soft(brand.accent, brand),
    onPrimaryContainer: brand.text,
    // Apart from the accent, as the gold is on the slides.
    secondary: brand.warning,
    onSecondary: brand.onAccent,
    // One step past the tint: a chosen button has to show on a page and on a tinted card.
    secondaryContainer: brand.line,
    onSecondaryContainer: brand.text,
    tertiary: brand.link,
    onTertiary: brand.onAccent,
    tertiaryContainer: _soft(brand.link, brand),
    onTertiaryContainer: brand.text,
    error: brand.danger,
    onError: brand.onAccent,
    surface: brand.page,
    onSurface: brand.text,
    onSurfaceVariant: brand.textMuted,
    surfaceDim: brand.page,
    surfaceBright: brand.panel,
    surfaceContainerLowest: brand.panel,
    surfaceContainerLow: brand.panel,
    surfaceContainer: brand.panel,
    surfaceContainerHigh: brand.tint,
    surfaceContainerHighest: brand.tint,
    outline: brand.textMuted,
    outlineVariant: brand.line,
    inverseSurface: other.page,
    onInverseSurface: other.text,
    inversePrimary: other.accent,
    surfaceTint: Colors.transparent,
  );
}

/// A ground in [color] that text reads on.
Color _soft(Color color, KataglyphisColors brand) =>
    Color.alphaBlend(color.withValues(alpha: 0.14), brand.page);

StatusColors _statusColors(KataglyphisColors brand) {
  StatusToneColors tone(Color foreground) => StatusToneColors(
    foreground: foreground,
    container: _soft(foreground, brand),
    onContainer: brand.text,
  );
  return StatusColors(
    success: tone(brand.accent),
    warning: tone(brand.warning),
  );
}
