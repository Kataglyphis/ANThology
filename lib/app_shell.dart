import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:anthology/Boot/boot_overlay.dart';
import 'package:anthology/Licenses/bundled_licenses.dart';
import 'package:anthology/Pages/Footer/footer_config.dart';
import 'package:anthology/Pages/Home/home_config.dart';
import 'package:anthology/Routing/router_creater.dart';
import 'package:anthology/Routing/screen_configurations.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/app_attributes_scope.dart';
import 'package:anthology/app_settings.dart';
import 'package:anthology/constants.dart';
import 'package:anthology/locale_helpers.dart';
import 'package:anthology/material_compatibility.dart';
import 'package:anthology/user_settings.dart';

/// Default font family; package fonts register under the `packages/<name>/` prefix.
const String kAppShellFontFamily = 'packages/anthology/Roboto';

/// Loads everything an app needs before its first frame; called once, from the shell's `initState`.
typedef AppShellDataLoader<T> = Future<T> Function();

/// Turns the loaded `T` into the two objects the shared tail needs.
/// One callback, not two: both objects derive from one intermediate, app-owned value.
typedef AppShellBindingBuilder<T> =
    KataglyphisAppShellBinding Function(
      T data,
      KataglyphisAppShellRuntime runtime,
    );

/// Builds one of the two app themes; an app that wants its own look passes this instead of the seeded default.
typedef AppShellThemeBuilder =
    ThemeData Function(Brightness brightness, Color seed, String fontFamily);

/// Wraps the routed app, below [MaterialApp]'s theme and localizations; [router] navigates from there.
typedef AppShellOverlayBuilder =
    Widget Function(BuildContext context, Widget child, GoRouter router);

/// Builds the screen shown while [AppShellDataLoader] is still running.
typedef AppShellLoadingBuilder = Widget Function(BuildContext context);

/// Builds the screen shown when [AppShellDataLoader] failed.
typedef AppShellErrorBuilder =
    Widget Function(
      BuildContext context,
      Object? error,
      StackTrace? stackTrace,
    );

/// The shell-owned state an app needs to build its own [AppAttributes], subclass included.
/// Apps that need nothing special call [buildAppAttributes].
@immutable
class KataglyphisAppShellRuntime {
  const KataglyphisAppShellRuntime({
    required this.railAnimation,
    required this.showMediumSizeLayout,
    required this.showLargeSizeLayout,
    required this.currentLanguageIndex,
    required this.useLightMode,
    required this.colorSelected,
    required this.handleBrightnessChange,
    required this.handleLanguageSelect,
    required this.handleColorSelect,
  });

  /// Drives the navigation rail's reveal; owned by the shell's controller.
  final CurvedAnimation railAnimation;

  /// True between [mediumWidthBreakpoint] and [largeWidthBreakpoint].
  final bool showMediumSizeLayout;

  /// True above [largeWidthBreakpoint].
  final bool showLargeSizeLayout;

  /// Index into the app's supported locales, moved by [handleLanguageSelect].
  final int currentLanguageIndex;

  /// Resolved from the shell's [ThemeMode] and the platform brightness.
  final bool useLightMode;

  /// The seed colour the theme is built from.
  final ColorSeed colorSelected;

  /// Switches the shell between [ThemeMode.light] and [ThemeMode.dark].
  final void Function(bool useLightMode) handleBrightnessChange;

  /// Selects the locale at `index`; the shell rebuilds with it.
  final void Function(int index) handleLanguageSelect;

  /// Selects [ColorSeed] `values[value]`; the shell rebuilds both themes.
  final void Function(int value) handleColorSelect;

  /// Fills the shell-owned half of an [AppAttributes]; the app supplies the rest.
  AppAttributes buildAppAttributes({
    required FooterConfig footerConfig,
    required HomeConfig homeConfig,
    required AppSettings appSettings,
    required UserSettings userSettings,
    required ScreenConfigurations screenConfigurations,
  }) {
    return AppAttributes(
      footerConfig: footerConfig,
      homeConfig: homeConfig,
      appSettings: appSettings,
      userSettings: userSettings,
      screenConfigurations: screenConfigurations,
      railAnimation: railAnimation,
      showMediumSizeLayout: showMediumSizeLayout,
      showLargeSizeLayout: showLargeSizeLayout,
      currentLanguageIndex: currentLanguageIndex,
      useLightMode: useLightMode,
      colorSelected: colorSelected,
      handleBrightnessChange: handleBrightnessChange,
      handleLanguageSelect: handleLanguageSelect,
      handleColorSelect: handleColorSelect,
    );
  }
}

/// What an app hands back from its [AppShellBindingBuilder].
@immutable
class KataglyphisAppShellBinding {
  const KataglyphisAppShellBinding({
    required this.appAttributes,
    required this.routesCreator,
  });

  /// Everything the shared pages read.
  final AppAttributes appAttributes;

  /// The app's route table; the shell calls [RoutesCreator.getRouterConfig] on it.
  final RoutesCreator routesCreator;
}

/// The application shell both Kataglyphis Flutter apps are built on.
/// The apps supply only how they load settings and which app-owned types those become.
class KataglyphisAppShell<T> extends StatefulWidget {
  const KataglyphisAppShell({
    super.key,
    required this.loadBootstrapData,
    required this.buildBinding,
    this.appLocalizationsDelegates = const <LocalizationsDelegate<dynamic>>[],
    this.fontFamily = kAppShellFontFamily,
    this.initialThemeMode = ThemeMode.dark,
    this.initialColorSeed = ColorSeed.baseColor,
    this.fallbackLocales = const <Locale>[Locale('en')],
    this.initialLocale,
    this.preferredLocales = const <Locale>[],
    this.loadingBuilder,
    this.errorBuilder,
    this.themeBuilder,
    this.overlayBuilder,
  });

  /// Runs once, from `initState`.
  final AppShellDataLoader<T> loadBootstrapData;

  /// Turns the loaded data into an [AppAttributes] and a [RoutesCreator].
  final AppShellBindingBuilder<T> buildBinding;

  /// The app's own delegates; the shell appends [anthologyLocalizationsDelegates].
  final List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates;

  /// Font family for both generated themes.
  final String fontFamily;

  /// Theme mode before the user touches the brightness switch.
  final ThemeMode initialThemeMode;

  /// Seed colour before the user touches the colour menu.
  final ColorSeed initialColorSeed;

  /// Used when `AppSettings.supportedLocales` is null or empty; must not be empty itself.
  final List<Locale> fallbackLocales;

  /// The language before the user touches the language menu, matched by language code; null, or one
  /// the app does not support, falls through to [preferredLocales], then to the first supported locale.
  final Locale? initialLocale;

  /// Tried in order after [initialLocale] when that one is null or unsupported, matched by language
  /// code; the first supported one starts the app. A web app passes the browser's languages here.
  final List<Locale> preferredLocales;

  /// Overrides the default progress indicator.
  final AppShellLoadingBuilder? loadingBuilder;

  /// Overrides the default failure screen.
  final AppShellErrorBuilder? errorBuilder;

  /// Overrides the seeded Material 3 themes; null keeps them.
  final AppShellThemeBuilder? themeBuilder;

  /// Adds app-wide layers over every page, such as a command palette; null adds none.
  final AppShellOverlayBuilder? overlayBuilder;

  @override
  State<KataglyphisAppShell<T>> createState() => _KataglyphisAppShellState<T>();
}

class _KataglyphisAppShellState<T> extends State<KataglyphisAppShell<T>>
    with SingleTickerProviderStateMixin {
  late ThemeMode themeMode = widget.initialThemeMode;
  late ColorSeed colorSelected = widget.initialColorSeed;
  int currentLanguageIndex = 0;
  bool _initialLocaleApplied = false;
  int currentPageIndex = 0;

  late final AnimationController controller;
  late final CurvedAnimation railAnimation;
  late final Future<T> _bootstrapData;

  // Appearance changes update the scope; replacing this router would stop native sessions.
  GoRouter? _router;
  AppAttributes? _appAttributes;
  Object? _routerInputs;

  bool controllerInitialized = false;
  bool showMediumSizeLayout = false;
  bool showLargeSizeLayout = false;

  bool get useLightMode {
    switch (themeMode) {
      case ThemeMode.system:
        return MediaQuery.platformBrightnessOf(context) == Brightness.light;
      case ThemeMode.light:
        return true;
      case ThemeMode.dark:
        return false;
    }
  }

  late final List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    ...widget.appLocalizationsDelegates,
    // Without it AnthologyLocalizations.of(context) is null and every package page throws.
    ...anthologyLocalizationsDelegates,
  ];

  @override
  void initState() {
    super.initState();
    // The package's own fonts ship in every consumer, so their licence must too.
    registerAnthologyLicenses();
    controller = AnimationController(
      duration: Duration(milliseconds: transitionLength.toInt() * 2),
      value: 0,
      vsync: this,
    );
    railAnimation = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.5, 1.0),
    );
    _bootstrapData = widget.loadBootstrapData();
    // The page's own start screen stays until the app, or its failure screen, is drawn behind it.
    _bootstrapData
        .whenComplete(
          () => WidgetsBinding.instance.addPostFrameCallback(
            (_) => dismissBootOverlay(),
          ),
        )
        .ignore();
  }

  @override
  void dispose() {
    _router?.dispose();
    railAnimation.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // The size alone: MediaQuery.of would rebuild the app when a keyboard opens.
    final double width = MediaQuery.sizeOf(context).width;
    final AnimationStatus status = controller.status;
    if (width > mediumWidthBreakpoint) {
      if (width > largeWidthBreakpoint) {
        showMediumSizeLayout = false;
        showLargeSizeLayout = true;
      } else {
        showMediumSizeLayout = true;
        showLargeSizeLayout = false;
      }
      if (status != AnimationStatus.forward &&
          status != AnimationStatus.completed) {
        controller.forward();
      }
    } else {
      showMediumSizeLayout = false;
      showLargeSizeLayout = false;
      if (status != AnimationStatus.reverse &&
          status != AnimationStatus.dismissed) {
        controller.reverse();
      }
    }
    if (!controllerInitialized) {
      controllerInitialized = true;
      controller.value = width > mediumWidthBreakpoint ? 1 : 0;
    }
  }

  void handleBrightnessChange(bool useLightMode) {
    setState(() {
      themeMode = useLightMode ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void handlePageChange(int pageIndex) {
    currentPageIndex = pageIndex;
  }

  void handleLanguageSelect(int index) {
    setState(() {
      currentLanguageIndex = index;
    });
  }

  void handleColorSelect(int value) {
    setState(() {
      colorSelected = ColorSeed.values[value];
    });
  }

  /// Once, before the first binding: [KataglyphisAppShell.initialLocale], then
  /// [KataglyphisAppShell.preferredLocales], picks the starting language index.
  void _applyInitialLocale(T data) {
    if (_initialLocaleApplied) {
      return;
    }
    _initialLocaleApplied = true;
    final List<Locale> wanted = <Locale>[
      ?widget.initialLocale,
      ...widget.preferredLocales,
    ];
    if (wanted.isEmpty) {
      return;
    }
    // The supported locales live in the app's settings, which only a binding exposes; this one is discarded.
    final AppSettings appSettings = widget
        .buildBinding(
          data,
          KataglyphisAppShellRuntime(
            railAnimation: railAnimation,
            showMediumSizeLayout: showMediumSizeLayout,
            showLargeSizeLayout: showLargeSizeLayout,
            currentLanguageIndex: currentLanguageIndex,
            useLightMode: useLightMode,
            colorSelected: colorSelected,
            handleBrightnessChange: handleBrightnessChange,
            handleLanguageSelect: handleLanguageSelect,
            handleColorSelect: handleColorSelect,
          ),
        )
        .appAttributes
        .appSettings;
    final List<Locale> supported = _supportedLocales(appSettings);
    for (final Locale candidate in wanted) {
      final int index = supported.indexWhere(
        (Locale locale) => locale.languageCode == candidate.languageCode,
      );
      if (index >= 0) {
        currentLanguageIndex = index;
        return;
      }
    }
  }

  /// The app's declared locales, or [KataglyphisAppShell.fallbackLocales] when there are none.
  List<Locale> _supportedLocales(AppSettings appSettings) {
    final List<Locale> supportedLanguages =
        (appSettings.supportedLocales ?? const <String>[])
            .map((element) => Locale(element))
            .toList();
    if (supportedLanguages.isEmpty) {
      return List<Locale>.of(widget.fallbackLocales);
    }
    return supportedLanguages;
  }

  Widget _buildLoading(BuildContext context) {
    final AppShellLoadingBuilder? builder = widget.loadingBuilder;
    if (builder != null) {
      return builder(context);
    }
    return Center(
      child: CircularProgressIndicator(color: widget.initialColorSeed.color),
    );
  }

  Widget _buildError(BuildContext context, Object? error, StackTrace? stack) {
    final AppShellErrorBuilder? builder = widget.errorBuilder;
    if (builder != null) {
      return builder(context, error, stack);
    }
    // A MaterialApp: nothing above supplies a Directionality, so a bare Material would throw.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                const SizedBox(height: 16),
                const Text(
                  'Failed to load application settings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '$error',
                  style: TextStyle(color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The last theme built per brightness, with what it was built from.
  final Map<Brightness, (AppShellThemeBuilder?, Color, String, ThemeData)>
  _themes = <Brightness, (AppShellThemeBuilder?, Color, String, ThemeData)>{};

  /// The theme for [brightness], built again only when its builder, seed or font changes.
  ///
  /// A theme holding closures (a `WidgetStateProperty.resolveWith`, say) never equals a fresh copy of itself, so a
  /// rebuild at a layout breakpoint made [MaterialApp] animate from the old theme to an equal one, rebuilding every
  /// page on each frame of it.
  ThemeData _theme(Brightness brightness) {
    final AppShellThemeBuilder? builder = widget.themeBuilder;
    final Color seed = colorSelected.color;
    final String font = widget.fontFamily;
    final (AppShellThemeBuilder?, Color, String, ThemeData)? last =
        _themes[brightness];
    if (last != null &&
        last.$1 == builder &&
        last.$2 == seed &&
        last.$3 == font) {
      return last.$4;
    }
    final ThemeData theme = _buildTheme(builder, brightness, seed, font);
    _themes[brightness] = (builder, seed, font, theme);
    return theme;
  }

  ThemeData _buildTheme(
    AppShellThemeBuilder? builder,
    Brightness brightness,
    Color seed,
    String font,
  ) {
    if (builder != null) {
      return builder(brightness, seed, font);
    }
    return ThemeData(
      fontFamily: font,
      colorSchemeSeed: seed,
      useMaterial3: true,
      brightness: brightness,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData darkTheme = _theme(Brightness.dark);
    final ThemeData lightTheme = _theme(Brightness.light);
    return FutureBuilder<T>(
      future: _bootstrapData,
      builder: (BuildContext context, AsyncSnapshot<T> data) {
        if (data.hasData) {
          _applyInitialLocale(data.requireData);
          final Object inputs = (
            data.requireData,
            showMediumSizeLayout,
            showLargeSizeLayout,
            currentLanguageIndex,
            useLightMode,
            colorSelected,
          );
          if (_router == null || inputs != _routerInputs) {
            final KataglyphisAppShellBinding binding = widget.buildBinding(
              data.requireData,
              KataglyphisAppShellRuntime(
                railAnimation: railAnimation,
                showMediumSizeLayout: showMediumSizeLayout,
                showLargeSizeLayout: showLargeSizeLayout,
                currentLanguageIndex: currentLanguageIndex,
                useLightMode: useLightMode,
                colorSelected: colorSelected,
                handleBrightnessChange: handleBrightnessChange,
                handleLanguageSelect: handleLanguageSelect,
                handleColorSelect: handleColorSelect,
              ),
            );
            _appAttributes = binding.appAttributes;
            _router ??= binding.routesCreator.getRouterConfig(
              binding.appAttributes,
              controller,
              handlePageChange,
              currentPageIndex,
            );
            _routerInputs = inputs;
          }
          final AppAttributes appAttributes = _appAttributes!;
          final GoRouter routerConfig = _router!;
          final List<Locale> supportedLanguages = _supportedLocales(
            appAttributes.appSettings,
          );
          return MaterialApp.router(
            builder: (context, child) {
              final AppShellOverlayBuilder? overlay = widget.overlayBuilder;
              final Widget routed = overlay == null
                  ? child!
                  : overlay(context, child!, routerConfig);
              return anthologyMaterialBuilder(
                context,
                AppAttributesScope(attributes: appAttributes, child: routed),
              );
            },
            debugShowCheckedModeBanner: false,
            localizationsDelegates: localizationsDelegates,
            onGenerateTitle: (BuildContext context) => localizedValue(
              context,
              de: appAttributes.appSettings.appTitleDe,
              en: appAttributes.appSettings.appTitleEn,
            ),
            themeMode: themeMode,
            // Follows the selection; a pinned locale leaves onGenerateTitle on the first language.
            locale:
                supportedLanguages[currentLanguageIndex %
                    supportedLanguages.length],
            supportedLocales: supportedLanguages,
            theme: lightTheme,
            darkTheme: darkTheme,
            routerConfig: routerConfig,
          );
        } else if (data.hasError) {
          return _buildError(context, data.error, data.stackTrace);
        } else {
          return _buildLoading(context);
        }
      },
    );
  }
}
