import 'package:material_ui/material_ui.dart';

/// The pages beside each other on the left, with [trailing] at the lower end; its labels stand beside the icons when [extended].
class PageRail extends StatelessWidget {
  const PageRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.trailing,
    this.extended = false,
  });

  final List<NavigationRailDestination> destinations;

  /// Null marks none.
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget trailing;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final NavigationRailThemeData theme = NavigationRailTheme.of(context);
    // Under an icon the label is a caption, beside it a line of its own.
    TextStyle? caption(TextStyle? style) =>
        extended ? style : style?.copyWith(fontSize: 12);
    return NavigationRail(
      extended: extended,
      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      selectedLabelTextStyle: caption(theme.selectedLabelTextStyle),
      unselectedLabelTextStyle: caption(theme.unselectedLabelTextStyle),
      // In a low window the pages scroll and the actions stay in reach.
      scrollable: true,
      trailingAtBottom: true,
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height / 2,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: trailing,
        ),
      ),
    );
  }
}
