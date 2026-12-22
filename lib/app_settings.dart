class AppSettings {
  AppSettings({
    required this.appNameDe,
    required this.appNameEn,
    required this.appTitleDe,
    required this.appTitleEn,
    required this.disableFooter,
    this.docsUrl,
    //this.supportedLocales
  });
  AppSettings.fromJsonFile(Map<String, dynamic> appSettingsJson)
    : appNameDe = appSettingsJson['appNameDe'] as String,
      appNameEn = appSettingsJson['appNameEn'] as String,
      appTitleDe = appSettingsJson['appTitleDe'] as String,
      appTitleEn = appSettingsJson['appTitleEn'] as String,
      disableFooter = appSettingsJson['disableFooter'] as bool,
      docsUrl = appSettingsJson['docsUrl'] as String? {
    List<dynamic> supportedLocalesAsJsonMap =
        appSettingsJson['supportedLocales'] as List<dynamic>? ?? [];
    supportedLocales = supportedLocalesAsJsonMap
        .map((element) => element.toString())
        .toList();
  }

  String appNameDe;
  String appNameEn;
  String appTitleDe;
  String appTitleEn;
  bool disableFooter;

  /// The app's documentation site; the app bar links to it when it is set.
  String? docsUrl;
  List<String>? supportedLocales;
}
