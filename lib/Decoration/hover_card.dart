import 'package:material_ui/material_ui.dart';

/// A soft card on the low container with a hairline; under a mouse it lifts a little and its edge takes the primary colour.
///
/// With [onTap] the whole card is one button: it shows the click cursor, takes keyboard focus (lit like a hover) and
/// answers Enter and Space.
class HoverCard extends StatefulWidget {
  const HoverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;
  bool _focused = false;

  static final BorderRadius _radius = BorderRadius.circular(20);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool lit = _hovered || _focused;
    final bool lift = lit && !MediaQuery.disableAnimationsOf(context);
    final VoidCallback? onTap = widget.onTap;
    // The content is drawn once; the hover animates only the edge, the shadow and the lift.
    final Widget content = RepaintBoundary(child: widget.child);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, lift ? -3 : 0, 0),
        padding: onTap == null ? widget.padding : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: _radius,
          border: Border.all(
            color: lit
                ? scheme.primary.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.6),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(alpha: lift ? 0.18 : 0),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: onTap == null
            ? content
            : Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  onFocusChange: (bool focused) =>
                      setState(() => _focused = focused),
                  borderRadius: _radius,
                  child: Padding(padding: widget.padding, child: content),
                ),
              ),
      ),
    );
  }
}
