import 'package:anthology/Theme/kataglyphis_brand.dart';
import 'package:material_ui/material_ui.dart';

/// A flat card with a hairline; under a mouse it takes the tint and its edge the primary colour.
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

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool lit = _hovered || _focused;
    final VoidCallback? onTap = widget.onTap;
    // The content is drawn once; the hover animates only the ground and the edge.
    final Widget content = RepaintBoundary(child: widget.child);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: onTap == null ? widget.padding : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: lit
              ? scheme.surfaceContainerHighest
              : scheme.surfaceContainerLow,
          borderRadius: kataglyphisCorners,
          border: Border.all(
            color: lit ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: onTap == null
            ? content
            : Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  onFocusChange: (bool focused) =>
                      setState(() => _focused = focused),
                  borderRadius: kataglyphisCorners,
                  child: Padding(padding: widget.padding, child: content),
                ),
              ),
      ),
    );
  }
}
