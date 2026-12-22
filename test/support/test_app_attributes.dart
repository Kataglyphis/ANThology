import 'package:material_ui/material_ui.dart';

import 'package:anthology/Pages/Footer/footer.dart';
import 'package:anthology/Pages/Footer/footer_config.dart';
import 'package:anthology/Pages/Footer/footer_page_config.dart';
import 'package:anthology/Pages/Home/button_names.dart';
import 'package:anthology/Pages/Home/home_config.dart';
import 'package:anthology/Pages/navbar_page_config.dart';
import 'package:anthology/Pages/stateful_branch_info_provider.dart';
import 'package:anthology/Routing/screen_configurations.dart';
import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_attributes.dart';
import 'package:anthology/app_settings.dart';
import 'package:anthology/constants.dart';
import 'package:anthology/user_settings.dart';

class _TestFooterConfig extends FooterConfig {
  @override
  String getLiabilityText(BuildContext context) => 'liability';
  @override
  String getExternalLinksTitle(BuildContext context) => 'links';
  @override
  List<ExternalLinkConfig> getExternalLinks(BuildContext context) => [];
}

class _TestHomeConfig extends HomeConfig {
  @override
  ButtonNames getButtonNames(BuildContext context) => ButtonNames();
}

class _TestScreenConfigurations extends ScreenConfigurations {
  @override
  List<StatefulBranchInfoProvider> getAllPagesConfigs() => [];
  @override
  List<StatefulBranchInfoProvider> getErrorPagesConfig() => [];
  @override
  List<NavBarPageConfig> getNavRailPagesConfig() => [];
  @override
  List<FooterPageConfig> getFooterPagesConfig() => [];
}

/// The attributes and footer a page under test needs; the phone layout, with a footer.
(AppAttributes, Footer) testAppAttributes(
  AnimationController animationController,
) {
  final userSettings = UserSettings(
    socialMediaLinksConfig: <String, ExternalLinkConfig>{},
    businessEmail: 'test@example.com',
    myQuotation: 'Hello',
    firstName: 'Jane',
    lastName: 'Doe',
    aboutMeFileDe: 'about_de.md',
    aboutMeFileEn: 'about_en.md',
    assetPathImgOfMe: 'img.jpg',
  );
  final footerConfig = _TestFooterConfig();
  final Footer footer = Footer(
    footerPagesConfigs: const [],
    userSettings: userSettings,
    footerConfig: footerConfig,
  );
  final AppAttributes appAttributes = AppAttributes(
    footerConfig: footerConfig,
    homeConfig: _TestHomeConfig(),
    appSettings: AppSettings(
      appNameDe: 'TestDE',
      appNameEn: 'TestEN',
      appTitleDe: 'TitleDE',
      appTitleEn: 'TitleEN',
      disableFooter: false,
    ),
    userSettings: userSettings,
    screenConfigurations: _TestScreenConfigurations(),
    railAnimation: CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    ),
    showMediumSizeLayout: false,
    showLargeSizeLayout: false,
    colorSelected: ColorSeed.baseColor,
    useLightMode: true,
  );
  return (appAttributes, footer);
}
