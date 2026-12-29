import 'package:anthology/material_compatibility.dart';
import 'package:anthology/Pages/Footer/default_footer_config.dart';
import 'package:anthology/Pages/Footer/default_footer_pages.dart';
import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/Home/Transitions/navigation_transition.dart';
import 'package:anthology/Pages/Home/Widgets/brightness_button.dart';
import 'package:anthology/Pages/Home/Widgets/docs_button.dart';
import 'package:anthology/Pages/Home/Widgets/language_button.dart';
import 'package:anthology/Pages/Home/Widgets/page_bar.dart';
import 'package:anthology/Pages/Home/Widgets/page_rail.dart';
import 'package:anthology/Pages/Home/Widgets/palette_button.dart';
import 'package:anthology/Theme/kataglyphis_theme.dart';
import 'package:anthology/Widgets/CommandPalette/command_palette.dart';
import 'package:anthology/Widgets/CommandPalette/shared_commands.dart';
import 'package:anthology/app_shell.dart' show kAppShellFontFamily;
import 'package:anthology/constants.dart';
import 'package:anthology/kataglyphis_profile.dart' show linkConfig;
import 'package:anthology/l10n/anthology_localizations.dart';
import 'package:anthology/user_settings.dart';
import 'package:flet/flet.dart';
import 'package:material_ui/material_ui.dart';

/// The apps' frame around a Flet page: the bar with the name, the rail, the footer, and the theme and words for all in it.
class ShellControl extends StatefulWidget {
  const ShellControl({super.key, required this.control});

  final Control control;

  @override
  State<ShellControl> createState() => _ShellControlState();
}

class _ShellControlState extends State<ShellControl>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffold = GlobalKey<ScaffoldState>();
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 1000),
    vsync: this,
  );
  late final CurvedAnimation _rail = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1),
  );
  bool? _wide;

  Control get _control => widget.control;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool wide = MediaQuery.sizeOf(context).width > mediumWidthBreakpoint;
    if (_wide == null) {
      _controller.value = wide ? 1 : 0;
    } else if (wide != _wide) {
      wide ? _controller.forward() : _controller.reverse();
    }
    _wide = wide;
  }

  @override
  void dispose() {
    _rail.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    _control.updateProperties(<String, dynamic>{
      'selected_index': index,
    }, notify: true);
    _control.triggerEvent('change', index);
  }

  List<String> get _languages =>
      List<String>.from(_control.get<List<dynamic>>('languages') ?? <String>[]);

  @override
  Widget build(BuildContext context) {
    final String language =
        _control.getString('language') ??
        Localizations.localeOf(context).languageCode;
    return LayoutControl(
      control: _control,
      child: Theme(
        data: kataglyphisTheme(
          Theme.of(context).brightness,
          ColorSeed.baseColor.color,
          kAppShellFontFamily,
        ),
        child: Localizations.override(
          context: context,
          locale: Locale(language),
          // Material's words too: the page above may not have them in this language.
          delegates: AnthologyLocalizations.localizationsDelegates,
          child: Builder(
            builder: (BuildContext context) => anthologyMaterialBuilder(
              context,
              CommandPalette(
                commands: (BuildContext _) => _commands(context, language),
                texts: (BuildContext _) => sharedPaletteTexts(context),
                child: _frame(context, language),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame(BuildContext context, String language) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool phone = width <= mediumWidthBreakpoint;
    // Material's rail and bar take two pages or more; one page needs neither.
    final bool pages = _pages().length > 1;
    return SelectionArea(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, _) => NavigationTransition(
          footer: _footer(),
          showFooter: !phone && _control.getBool('footer', true)!,
          scaffoldKey: _scaffold,
          animationController: _controller,
          railAnimation: _rail,
          appBar: _bar(
            context,
            language,
            phone: phone,
            buttons: phone || !pages,
          ),
          body: Expanded(
            child: _control.buildWidget('content') ?? const SizedBox.shrink(),
          ),
          navigationRail: pages
              ? _pageRail(
                  context,
                  language,
                  extended: width > largeWidthBreakpoint,
                )
              : const SizedBox.shrink(),
          navigationBar: pages
              ? PageBar(
                  destinations: _barDestinations(),
                  selectedIndex: _control.getInt('selected_index', 0)!,
                  onSelected: _select,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  PreferredSizeWidget _bar(
    BuildContext context,
    String language, {
    required bool phone,
    required bool buttons,
  }) => AppBar(
    title: Text(_control.getString('title', '')!),
    actionsPadding: const EdgeInsets.only(right: 8),
    actions: <Widget>[
      const PaletteButton(),
      // A phone's bar has no room for both beside the name; the palette lists the documentation.
      if (_control.getString('docs_url') case final String url when !phone)
        DocsButton(url: url),
      if (buttons) ..._buttons(context, language, below: true),
    ],
  );

  /// The language and the brightness, in the bar on a narrow window and on the rail on a wide one.
  List<Widget> _buttons(
    BuildContext context,
    String language, {
    required bool below,
  }) {
    final AnthologyLocalizations words = AnthologyLocalizations.of(context)!;
    return <Widget>[
      if (_languages.length > 1)
        LanguageButton(
          supportedLocales: _languages,
          currentLanguageIndex: _languages
              .indexOf(language)
              .clamp(0, _languages.length - 1),
          handleLanguageSelect: _setLanguage,
          showTooltipBelow: below,
          title: words.switchLang,
        ),
      BrightnessButton(
        handleBrightnessChange: _setLight,
        showTooltipBelow: below,
        message: words.brightness,
      ),
    ];
  }

  /// What the search offers: the pages, the legal texts, the documentation, and the other looks and languages.
  List<PaletteCommand> _commands(BuildContext context, String language) =>
      <PaletteCommand>[
        for (final (int i, Control page) in _pages().indexed)
          PaletteCommand(
            title: page.getString('label', '')!,
            icon: page.getIconData('icon') ?? Icons.article_outlined,
            run: () => _select(i),
          ),
        ...legalCommands(context, _openLegal, defaultFooterPageConfigs()),
        if (_control.getString('docs_url') case final String url)
          docsCommand(context, url),
        ...appearanceCommands(context, (
          useLightMode: Theme.of(context).brightness == Brightness.light,
          setLightMode: _setLight,
          languages: _languages,
          setLanguage: _setLanguage,
        )),
      ];

  void _openLegal(String route) => _control.triggerEvent('legal_page', route);

  void _setLight(bool light) =>
      _control.triggerEvent('brightness_change', light);

  void _setLanguage(int index) =>
      _control.triggerEvent('language_change', _languages[index]);

  Widget _pageRail(
    BuildContext context,
    String language, {
    required bool extended,
  }) => PageRail(
    extended: extended,
    // Python leaves a default out, so no index is the first page.
    selectedIndex: _control.getInt('selected_index', 0),
    onSelected: _select,
    trailing: Column(
      mainAxisSize: MainAxisSize.min,
      children: _buttons(context, language, below: false),
    ),
    destinations: <NavigationRailDestination>[
      for (final Control page in _pages())
        NavigationRailDestination(
          icon: page.buildIconOrWidget('icon')!,
          selectedIcon: page.buildIconOrWidget('selected_icon'),
          label: page.buildTextOrWidget('label')!,
        ),
    ],
  );

  List<Widget> _barDestinations() => <Widget>[
    for (final Control page in _pages())
      NavigationDestination(
        tooltip: '',
        icon: page.buildIconOrWidget('icon')!,
        selectedIcon: page.buildIconOrWidget('selected_icon'),
        label: page.getString('label', '')!,
      ),
  ];

  /// Flet's own rail destinations; a changed one rebuilds the frame.
  Iterable<Control> _pages() =>
      _control.children('destinations').map((Control page) {
        page.notifyParent = true;
        return page;
      });

  Footer _footer() => Footer(
    footerPagesConfigs: defaultFooterPageConfigs(),
    footerConfig: DefaultFooterConfig(),
    userSettings: UserSettings.links(
      <String, String>{
        for (final MapEntry<dynamic, dynamic> link
            in (_control.get<Map<dynamic, dynamic>>('links') ??
                    <dynamic, dynamic>{})
                .entries)
          '${link.key}': '${link.value}',
      }.map((String network, String url) => MapEntry(network, linkConfig(url))),
    ),
    onOpenPage: _openLegal,
  );
}
