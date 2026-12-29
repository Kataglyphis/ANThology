import 'package:material_ui/material_ui.dart';
import 'package:anthology/Layout/adaptive_grid.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/constants.dart';
import 'package:go_router/go_router.dart';

class FooterPagesTextButtons extends StatefulWidget {
  const FooterPagesTextButtons({
    super.key,
    required this.footerPagesConfig,
    this.onOpenPage,
  });
  final List<FooterPageConfig> footerPagesConfig;

  /// Opens a page by its route; the app's router does when null.
  final ValueChanged<String>? onOpenPage;

  @override
  State<StatefulWidget> createState() => FooterPagesTextButtonsState();
}

class FooterPagesTextButtonsState extends State<FooterPagesTextButtons> {
  @override
  Widget build(BuildContext context) {
    var currentWidth = MediaQuery.of(context).size.width;
    int maxNumFooterPageTextButtonsPerRow = 2;
    var align = MainAxisAlignment.start;
    if (currentWidth < mediumWidthBreakpoint) {
      align = MainAxisAlignment.center;
    }
    List<TextButton> footerPagesButtons = widget.footerPagesConfig
        .map(
          (footerPageConfig) => (TextButton(
            style: TextButton.styleFrom(
              // Medium weight, as Material's buttons have: thin strokes read as faint (TP-W9.5).
              textStyle: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
            onPressed: () {
              (widget.onOpenPage ?? context.go)(
                footerPageConfig.getRoutingName(),
              );
            },
            child: Text(
              textAlign: TextAlign.center,
              footerPageConfig.getHeading(context),
            ),
          )),
        )
        .toList();

    return AdaptiveGrid(
      maxgridWidgetsPerRow: maxNumFooterPageTextButtonsPerRow,
      gridWidgets: footerPagesButtons,
      rowAlignment: align,
    );
  }
}
