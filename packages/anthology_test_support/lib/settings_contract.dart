import 'dart:ui' show Locale;

import 'package:anthology/SocialMedia/Settings/social_media_settings.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/kataglyphis_profile.dart';
import 'package:anthology/settings_loader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks the settings an app ships, as `loadShared` read them: the languages, the posts and the owner's profile, with
/// every file they name. Run it on the VM: a Chrome test serves no app assets to `rootBundle`.
///
/// [supportedLocales] are those of the app's own translations. [otherRoutes] are the pages that its own settings add.
Future<void> expectSharedSettings(
  SharedSettings<Object?> settings, {
  required Iterable<Locale> supportedLocales,
  Iterable<String> otherRoutes = const <String>[],
}) async {
  final (appSettings, userSettings, posts, _) = settings;

  expect(
    appSettings.supportedLocales,
    unorderedEquals(<String>[
      for (final Locale locale in supportedLocales) locale.languageCode,
    ]),
    reason:
        'a language the app offers must have its translations, and the other way round',
  );

  final List<String> routes = <String>[
    for (final BlogPageConfig post in posts) post.routingName,
    ...otherRoutes,
  ];
  expect(
    routes.toSet(),
    hasLength(routes.length),
    reason: 'two pages on one route: $routes',
  );
  expect(routes, everyElement(startsWith('/')));

  expect(posts, isNotEmpty);
  for (final BlogPageConfig post in posts) {
    await _expectBundled(<String>[
      post.filePath,
      post.landingPageEntryImagePath,
      '${post.fileBaseDir}${post.fileTitle}',
      for (final Map<String, String> file in post.docsDesc)
        '${file['baseDir']}${file['title']}',
    ]);
  }

  final List<String> profile = <String?>[
    userSettings.assetPathImgOfMe,
    userSettings.aboutMeFileDe,
    userSettings.aboutMeFileEn,
    userSettings.aboutMeFileFr,
  ].nonNulls.toList();
  expect(profile, everyElement(startsWith('$kataglyphisRoot/')));
  await _expectBundled(profile);

  // A network without an icon in ANThology renders as an empty footer button.
  expect(socialNetworksWithoutIcon(userSettings), isEmpty);
}

Future<void> _expectBundled(List<String> assets) async {
  for (final String asset in assets) {
    final ByteData file = await rootBundle.load(asset);
    expect(file.lengthInBytes, greaterThan(0), reason: asset);
  }
}
