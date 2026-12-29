import 'dart:ui' show Locale;

import 'package:anthology/Url/external_link_config.dart';

class UserSettings {
  UserSettings({
    required this.socialMediaLinksConfig,
    required this.businessEmail,
    required this.myQuotation,
    required this.firstName,
    required this.lastName,
    required this.aboutMeFileDe,
    required this.aboutMeFileEn,
    this.aboutMeFileFr,
    required this.assetPathImgOfMe,
  }) {
    myName = "$firstName $lastName";
  }

  /// Only the links the footer shows; an app without the owner's pages has no more to say.
  UserSettings.links(this.socialMediaLinksConfig);

  UserSettings.fromJsonFile(Map<String, dynamic> userSettingsJson)
    : businessEmail = userSettingsJson['businessEmail'] as String,
      myQuotation = userSettingsJson['myQuotation'] as String,
      firstName = userSettingsJson['firstName'] as String,
      lastName = userSettingsJson['lastName'] as String,
      assetPathImgOfMe = userSettingsJson['assetPathImgOfMe'] as String,
      aboutMeFileDe = userSettingsJson['aboutMeFileDe'] as String,
      aboutMeFileEn = userSettingsJson['aboutMeFileEn'] as String,
      aboutMeFileFr = userSettingsJson['aboutMeFileFr'] as String? {
    myName = "$firstName $lastName";
    Map<String, dynamic> socialMediaLinksConfigAsJsonMap =
        userSettingsJson['socialMediaLinksConfig'] as Map<String, dynamic>;
    socialMediaLinksConfig = socialMediaLinksConfigAsJsonMap.map(
      (key, value) => MapEntry<String, ExternalLinkConfig>(
        key,
        ExternalLinkConfig(host: value["host"], path: value["path"]),
      ),
    );
  }
  Map<String, ExternalLinkConfig>? socialMediaLinksConfig;
  String? businessEmail;
  String? myQuotation;
  String? firstName;
  String? lastName;
  String? myName;
  String? assetPathImgOfMe;
  String? aboutMeFileDe;
  String? aboutMeFileEn;
  String? aboutMeFileFr;

  /// The about-me file for [locale]'s language, whatever its country; English when that language has none.
  String aboutMeFileFor(Locale locale) {
    final String? file = switch (locale.languageCode) {
      'de' => aboutMeFileDe,
      'fr' => aboutMeFileFr,
      _ => null,
    };
    return file ?? aboutMeFileEn!;
  }

  ExternalLinkConfig getFullPathToGithubRepo(String repo) {
    final config = socialMediaLinksConfig;
    if (config == null) {
      throw StateError('socialMediaLinksConfig is not set');
    }
    final github = config['GitHub'];
    if (github == null) {
      throw StateError(
        'GitHub link is not configured in socialMediaLinksConfig',
      );
    }
    return ExternalLinkConfig(host: github.host, path: github.path + repo);
  }
}
