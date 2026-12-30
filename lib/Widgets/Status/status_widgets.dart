import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';

/// What a status says; its colour comes from the theme, never a fixed one, so it reads in both brightnesses.
enum StatusTone {
  /// A plain state, in the surface's variant text colour.
  neutral,

  /// Something works: connected, found, done.
  success,

  /// Something needs a look but still runs: unreachable for now, too dark.
  warning,

  /// Something failed, in the scheme's own error roles.
  error,
}

/// One tone's colours: [foreground] on the surface, and [onContainer] on [container].
@immutable
class StatusToneColors {
  const StatusToneColors({
    required this.foreground,
    required this.container,
    required this.onContainer,
  });

  final Color foreground;
  final Color container;
  final Color onContainer;

  /// Between [a] and [b], as a theme animates.
  static StatusToneColors lerp(
    StatusToneColors a,
    StatusToneColors b,
    double t,
  ) => StatusToneColors(
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
    container: Color.lerp(a.container, b.container, t)!,
    onContainer: Color.lerp(a.onContainer, b.onContainer, t)!,
  );
}

/// The success and warning colours an app may set as a theme extension; without one they come from green and amber
/// tonal palettes at the theme's brightness, whose roles keep Material's contrast as the error roles do.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({required this.success, required this.warning});

  /// The default for [brightness]: Material tonal palettes seeded green and amber.
  factory StatusColors.fallback(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;

  StatusColors._seeded(Brightness brightness)
    : success = _fromSeed(const Color(0xff2e7d32), brightness),
      warning = _fromSeed(const Color(0xffb26a00), brightness);

  static final StatusColors _light = StatusColors._seeded(Brightness.light);
  static final StatusColors _dark = StatusColors._seeded(Brightness.dark);

  static StatusToneColors _fromSeed(Color seed, Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return StatusToneColors(
      foreground: scheme.primary,
      container: scheme.primaryContainer,
      onContainer: scheme.onPrimaryContainer,
    );
  }

  final StatusToneColors success;
  final StatusToneColors warning;

  @override
  StatusColors copyWith({
    StatusToneColors? success,
    StatusToneColors? warning,
  }) => StatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
  );

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) =>
      other is StatusColors
      ? StatusColors(
          success: StatusToneColors.lerp(success, other.success, t),
          warning: StatusToneColors.lerp(warning, other.warning, t),
        )
      : this;
}

/// [tone]'s colours in [context]'s theme.
StatusToneColors statusColors(BuildContext context, StatusTone tone) {
  final ThemeData theme = Theme.of(context);
  final ColorScheme scheme = theme.colorScheme;
  final StatusColors set =
      theme.extension<StatusColors>() ??
      StatusColors.fallback(theme.brightness);
  return switch (tone) {
    StatusTone.neutral => StatusToneColors(
      foreground: scheme.onSurfaceVariant,
      container: scheme.surfaceContainerHighest,
      onContainer: scheme.onSurface,
    ),
    StatusTone.success => set.success,
    StatusTone.warning => set.warning,
    StatusTone.error => StatusToneColors(
      foreground: scheme.error,
      container: scheme.errorContainer,
      onContainer: scheme.onErrorContainer,
    ),
  };
}

/// An icon in [tone]'s colour beside [text], or beside [child] when the line is more than text.
class StatusLine extends StatelessWidget {
  const StatusLine({
    super.key,
    required this.tone,
    this.icon,
    this.text,
    this.child,
    this.colorText = false,
  }) : assert(
         (text == null) != (child == null),
         'a status line has text or a child',
       );

  final StatusTone tone;
  final IconData? icon;
  final String? text;
  final Widget? child;

  /// Whether [text] takes the tone too; otherwise the icon alone carries it.
  final bool colorText;

  @override
  Widget build(BuildContext context) {
    final Color color = statusColors(context, tone).foreground;
    final Widget body =
        child ?? Text(text!, style: colorText ? TextStyle(color: color) : null);
    final IconData? glyph = icon;
    if (glyph == null) return body;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: <Widget>[
        Icon(glyph, size: 18, color: color),
        Flexible(child: body),
      ],
    );
  }
}

/// A boxed status: [lines] on [tone]'s container with an optional [icon], and a small [detail] for whoever looks into
/// it; an error is announced as it appears, any other with [live].
class StatusNotice extends StatelessWidget {
  const StatusNotice({
    super.key,
    required this.tone,
    required this.lines,
    this.icon,
    this.detail,
    this.live = false,
  });

  /// One line on the error container, the commonest notice.
  StatusNotice.error(String message, {Key? key, IconData? icon, String? detail})
    : this(
        key: key,
        tone: StatusTone.error,
        lines: <String>[message],
        icon: icon,
        detail: detail,
      );

  final StatusTone tone;
  final List<String> lines;
  final IconData? icon;

  /// The technical side of it, such as an exception's own words.
  final String? detail;

  /// For the answer to a tap, which somebody who does not see it has to hear.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final StatusToneColors colors = statusColors(context, tone);
    final TextStyle style = TextStyle(color: colors.onContainer);
    final String? small = detail;
    final Widget text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: <Widget>[
        for (final String line in lines) Text(line, style: style),
        if (small != null)
          Text(
            small,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onContainer),
          ),
      ],
    );
    final IconData? glyph = icon;
    return Semantics(
      container: true,
      liveRegion: live || tone == StatusTone.error,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.container,
          borderRadius: kataglyphisCorners,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: glyph == null
              ? text
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: <Widget>[
                    Icon(glyph, size: 20, color: colors.foreground),
                    Expanded(child: text),
                  ],
                ),
        ),
      ),
    );
  }
}
