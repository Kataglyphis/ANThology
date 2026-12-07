import 'package:material_ui/material_ui.dart';

class BrightnessButton extends StatelessWidget {
  const BrightnessButton({
    super.key,
    required this.handleBrightnessChange,
    this.showTooltipBelow = true,
    required this.message,
  });

  final Function handleBrightnessChange;
  final bool showTooltipBelow;
  final String message;

  @override
  Widget build(BuildContext context) {
    final isBright = Theme.of(context).brightness == Brightness.light;
    // The button's own tooltip, so a screen reader names it; the theme keeps where it shows.
    return TooltipTheme(
      data: TooltipTheme.of(context).copyWith(preferBelow: showTooltipBelow),
      child: IconButton(
        tooltip: message,
        icon: isBright
            ? const Icon(Icons.dark_mode_outlined)
            : const Icon(Icons.light_mode_outlined),
        onPressed: () => handleBrightnessChange(!isBright),
      ),
    );
  }
}
