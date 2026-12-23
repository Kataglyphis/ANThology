import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the command palette from the app bar, for a visitor who does not know its keys or has none.
class PaletteButton extends StatelessWidget {
  const PaletteButton({super.key});

  @override
  Widget build(BuildContext context) {
    // The palette answers both; a Mac's keyboard says ⌘.
    final String keys = switch (Theme.of(context).platform) {
      TargetPlatform.macOS || TargetPlatform.iOS => '⌘ K',
      _ => 'Ctrl K',
    };
    return IconButton(
      tooltip: '${AnthologyLocalizations.of(context)!.paletteHint} ($keys)',
      onPressed: () => CommandPalette.open(context),
      icon: const Icon(Icons.search),
    );
  }
}
