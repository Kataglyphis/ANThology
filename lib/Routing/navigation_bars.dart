import 'package:material_ui/material_ui.dart';
import 'package:anthology/Routing/screen_configurations.dart';

class NavigationBars extends StatelessWidget {
  const NavigationBars({
    super.key,
    required this.currentNavBarIndex,
    required this.onSelected,
    required this.screenConfigurations,
  });

  final int currentNavBarIndex;
  final ValueChanged<int> onSelected;
  final ScreenConfigurations screenConfigurations;

  @override
  Widget build(BuildContext context) {
    // App NavigationBar should get first focus.
    return Focus(
      autofocus: true,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: currentNavBarIndex,
          onDestinationSelected: onSelected,
          destinations: screenConfigurations.getAppBarDestinations(context),
        ),
      ),
    );
  }
}
