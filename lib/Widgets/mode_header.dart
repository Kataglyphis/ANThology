import 'package:material_ui/material_ui.dart';

/// The widest column of a page's heading and of what stands below it.
const double pageColumnWidth = 900;

/// About how tall a page's main card can be: the window without the bars and the heading. A `PageStage` measures it.
double pageStageHeight(BuildContext context) =>
    (MediaQuery.sizeOf(context).height - 300).clamp(420, 760);

/// One entry of a [ModeHeader]'s switch, such as Live or Photo.
typedef PageMode<T> = ({T value, Widget icon, String label});

/// A page's heading and the switch between its modes: one line on a wide window, two on a phone.
class ModeHeader<T extends Object> extends StatelessWidget {
  const ModeHeader({
    super.key,
    required this.title,
    this.modes = const <Never>[],
    this.mode,
    this.onSelected,
    this.switchKey,
  });

  /// The page's name, the same word as on the rail.
  final String title;

  /// The modes in the order the switch shows them; a single one needs no switch.
  final List<PageMode<T>> modes;

  /// The mode that is open.
  final T? mode;
  final ValueChanged<T>? onSelected;
  final Key? switchKey;

  /// From this window width on the switch has room for icons.
  static const double _iconsFrom = 480;

  /// Below this window width, or with more modes than [_roomy], the switch of a phone gives up most of its padding, so
  /// that no word breaks.
  static const double _smallPhone = 350;
  static const int _roomy = 3;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool icons = width >= _iconsFrom;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        if (modes.length > 1)
          SegmentedButton<T>(
            key: switchKey,
            showSelectedIcon: false,
            // Material's 12 px would break "Einstellungen" inside the word beside two other modes on a phone.
            style: icons
                ? null
                : SegmentedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: width < _smallPhone || modes.length > _roomy
                          ? 3
                          : 8,
                    ),
                  ),
            segments: <ButtonSegment<T>>[
              for (final PageMode<T> one in modes)
                ButtonSegment<T>(
                  value: one.value,
                  icon: icons ? one.icon : null,
                  label: Text(one.label),
                ),
            ],
            selected: <T>{mode ?? modes.first.value},
            onSelectionChanged: (Set<T> next) => onSelected?.call(next.single),
          ),
      ],
    );
  }
}
