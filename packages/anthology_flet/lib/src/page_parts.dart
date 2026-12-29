import 'package:anthology/Widgets/Scroll/back_to_top.dart';
import 'package:anthology/Widgets/Scroll/details_tile.dart';
import 'package:anthology/Widgets/mode_header.dart';
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// One readable column that scrolls between the bar and the footer.
class PageColumnControl extends StatelessWidget {
  const PageColumnControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: BackToTop(
      child: SingleChildScrollView(
        primary: true,
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: control.getDouble('max_width', pageColumnWidth)!,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: control.buildWidgets('controls'),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The page's heading, and the switch between its modes.
class ModeHeaderControl extends StatelessWidget {
  const ModeHeaderControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: ModeHeader<int>(
      title: control.getString('title', '')!,
      mode: control.getInt('selected_index', 0),
      modes: <PageMode<int>>[
        for (final (int i, Control one) in control.children('modes').indexed)
          (
            value: i,
            icon: one.buildIconOrWidget('icon') ?? const SizedBox.shrink(),
            label: one.getString('label', '')!,
          ),
      ],
      onSelected: (int index) {
        control.updateProperties(<String, dynamic>{
          'selected_index': index,
        }, notify: true);
        control.triggerEvent('change', index);
      },
    ),
  );
}

/// The page's main card, as tall as the window leaves it, with a line about it at its lower edge.
class StageCardControl extends StatelessWidget {
  const StageCardControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: SizedBox(
      height: pageStageHeight(context),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: <Widget>[
              Expanded(
                child:
                    control.buildWidget('content') ?? const SizedBox.shrink(),
              ),
              ?control.buildWidget('status'),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A tile that opens to show its controls.
class DetailsTileControl extends StatelessWidget {
  const DetailsTileControl({super.key, required this.control});

  final Control control;

  @override
  Widget build(BuildContext context) => LayoutControl(
    control: control,
    child: DetailsTile(
      title: control.getString('title', '')!,
      initiallyExpanded: control.getBool('expanded', false)!,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: control.buildWidgets('controls'),
    ),
  );
}
