import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';
import 'package:anthology/Pages/Footer/footer.dart';

import 'package:anthology/Pages/Home/Transitions/navigation_transition.dart';
import 'package:anthology/Pages/Home/Widgets/expanded_trailing_actions.dart';
import 'package:anthology/Pages/Home/Widgets/brightness_button.dart';
import 'package:anthology/Pages/Home/Widgets/color_seed_button.dart';
import 'package:anthology/Pages/Home/Widgets/docs_button.dart';
import 'package:anthology/Pages/Home/Widgets/language_button.dart';
import 'package:anthology/Pages/Home/Widgets/palette_button.dart';
import 'package:anthology/Pages/Home/Widgets/trailing_actions.dart';

import 'package:anthology/Routing/navigation_bars.dart';
import 'package:anthology/Routing/screen_configurations.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/locale_helpers.dart';

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.footer,
    required this.appAttributes,
    required this.controller,
    required this.scaffoldKey,
    required this.navigationShell,
    required this.handleChangedPageIndex,
  });

  final AppAttributes appAttributes;
  final Footer footer;
  final AnimationController controller;

  final GlobalKey<ScaffoldState> scaffoldKey;
  final StatefulNavigationShell navigationShell;

  final void Function(int value) handleChangedPageIndex;

  @override
  State<Home> createState() => HomeState();
}

class HomeState extends State<Home> {
  /// The entry shown as chosen: a page off the rail marks its own one, or keeps the one it was opened from.
  int? _chosen;

  /// The open page's entry, or the one it says it belongs to; null for neither.
  int? _railEntry() {
    final ScreenConfigurations screens =
        widget.appAttributes.screenConfigurations;
    final List<String> rail = <String>[
      for (final page in screens.getNavRailPagesConfig()) page.getRoutingName(),
    ];
    final int branch = widget.navigationShell.currentIndex;
    if (branch < rail.length) return branch;
    final RouteBase open =
        widget.navigationShell.route.branches[branch].routes.first;
    for (final page in screens.getAllPagesConfigs()) {
      if (open is GoRoute && page.getRoutingName() == open.path) {
        final int entry = rail.indexOf(page.railRoute ?? '');
        return entry < 0 ? null : entry;
      }
    }
    return null;
  }

  void _open(int index) {
    widget.handleChangedPageIndex(index);
    widget.navigationShell.goBranch(index);
  }

  PreferredSizeWidget _createAppBar() {
    var buttonNames = widget.appAttributes.homeConfig.getButtonNames(context);
    final bool phone =
        !widget.appAttributes.showMediumSizeLayout &&
        !widget.appAttributes.showLargeSizeLayout;
    final String? docsUrl = widget.appAttributes.appSettings.docsUrl;
    final bool palette =
        widget.appAttributes.appSettings.paletteButton &&
        CommandPalette.isAvailable(context);
    return AppBar(
      title: Text(
        localizedValue(
          context,
          de: widget.appAttributes.appSettings.appNameDe,
          en: widget.appAttributes.appSettings.appNameEn,
        ),
      ),
      actionsPadding: const EdgeInsets.only(right: 8),
      actions: [
        if (palette) const PaletteButton(),
        // A phone's bar has no room for both beside the app's name; the palette lists the documentation.
        if (docsUrl != null && !(phone && palette))
          DocsButton(url: docsUrl, compact: phone),
        // The rail has these beside the pages.
        if (phone) ...[
          if (buttonNames.language != null &&
              widget.appAttributes.handleLanguageSelect != null &&
              widget.appAttributes.currentLanguageIndex != null &&
              (widget.appAttributes.appSettings.supportedLocales?.length ??
                      0) >=
                  2)
            LanguageButton(
              supportedLocales:
                  widget.appAttributes.appSettings.supportedLocales!,
              currentLanguageIndex: widget.appAttributes.currentLanguageIndex!,
              handleLanguageSelect: widget.appAttributes.handleLanguageSelect!,
              title: buttonNames.language!,
            ),
          if (buttonNames.brightness != null &&
              widget.appAttributes.handleBrightnessChange != null)
            BrightnessButton(
              handleBrightnessChange:
                  widget.appAttributes.handleBrightnessChange!,
              message: buttonNames.brightness!,
            ),
          if (buttonNames.color != null &&
              widget.appAttributes.handleColorSelect != null)
            ColorSeedButton(
              handleColorSelect: widget.appAttributes.handleColorSelect!,
              colorSelected: widget.appAttributes.colorSelected,
              title: buttonNames.color!,
            ),
        ],
      ],
    );
  }

  Widget _rail(BuildContext context, {required bool extended}) {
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
      destinations: widget.appAttributes.screenConfigurations
          .getNavRailDestinations(context),
      selectedIndex: _chosen,
      onDestinationSelected: _open,
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height / 2,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: extended
              ? ExpandedTrailingActions(
                  buttonNames: widget.appAttributes.homeConfig.getButtonNames(
                    context,
                  ),
                  appAttributes: widget.appAttributes,
                )
              : TrailingActions(appAttributes: widget.appAttributes),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Locale currentLocale = Localizations.localeOf(context);
    _chosen = _railEntry() ?? _chosen;
    final bool extended = widget.appAttributes.showLargeSizeLayout;
    return Localizations.override(
      context: context,
      locale: currentLocale,
      child: SelectionArea(
        child: Builder(
          builder: (context) {
            return AnimatedBuilder(
              animation: widget.controller,
              builder: (context, child) {
                return NavigationTransition(
                  footer: widget.footer,
                  showFooter:
                      (widget.appAttributes.showLargeSizeLayout ||
                          widget.appAttributes.showMediumSizeLayout) &&
                      !widget.appAttributes.appSettings.disableFooter,
                  scaffoldKey: widget.scaffoldKey,
                  animationController: widget.controller,
                  railAnimation: widget.appAttributes.railAnimation,
                  appBar: _createAppBar(),
                  body: Expanded(child: widget.navigationShell),
                  navigationRail: _rail(context, extended: extended),
                  navigationBar: NavigationBars(
                    screenConfigurations:
                        widget.appAttributes.screenConfigurations,
                    // A bottom bar always marks one entry.
                    currentNavBarIndex: _chosen ?? 0,
                    onSelected: _open,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
