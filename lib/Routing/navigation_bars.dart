import 'package:anthology/Pages/Home/Widgets/page_bar.dart';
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
      child: PageBar(
        selectedIndex: currentNavBarIndex,
        onSelected: onSelected,
        destinations: screenConfigurations.getAppBarDestinations(context),
      ),
    );
  }
}
