import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:anthology/Url/external_link_config.dart';
import 'package:anthology/app_settings.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/user_settings.dart';
import 'package:anthology_test_support/settings_contract.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

BlogPageConfig _post(String route) =>
    BlogPageConfig.fromJsonFile(<String, dynamic>{
      'routingName': route,
      'shortDescriptionEN': 'A post',
      'shortDescriptionDE': 'Ein Beitrag',
      'filePath': 'assets/post.md',
      'imageDir': 'assets',
      'githubRepo': 'repo',
      'landingPageEntryImagePath': 'assets/post.webp',
      'lastModified': '01.01.2024',
      'fileTitle': 'post.pdf',
      'fileAdditionalInfo': '',
      'fileBaseDir': 'assets/',
      'docsDesc': <Map<String, String>>[
        <String, String>{'baseDir': 'assets/', 'title': 'post.zip'},
      ],
    });

const String _photo = 'third_party/Kataglyphis/profile/photo.jpg';

/// Runs the check on settings that pass it, apart from what a test changes. [missing] are files the app does not bundle.
Future<void> _check({
  List<String> languages = const <String>['de', 'en'],
  List<String> posts = const <String>['/post'],
  List<String> otherRoutes = const <String>['/review'],
  String photo = _photo,
  String network = 'GitHub',
  Set<String> missing = const <String>{},
}) {
  rootBundle.clear();
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMessageHandler('flutter/assets', (ByteData? key) async {
    final String asset = utf8.decode(Uint8List.sublistView(key!));
    return missing.contains(asset) ? null : ByteData(1);
  });
  addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
  return expectSharedSettings(
    (
      AppSettings(
        appNameDe: 'N',
        appNameEn: 'N',
        appTitleDe: 'T',
        appTitleEn: 'T',
        disableFooter: false,
      )..supportedLocales = languages,
      UserSettings(
        socialMediaLinksConfig: <String, ExternalLinkConfig>{
          network: ExternalLinkConfig(host: 'example.org', path: 'ada'),
        },
        businessEmail: 'ada@example.org',
        myQuotation: 'Q',
        firstName: 'Ada',
        lastName: 'Lovelace',
        aboutMeFileDe: 'third_party/Kataglyphis/de.json',
        aboutMeFileEn: 'third_party/Kataglyphis/en.json',
        assetPathImgOfMe: photo,
      ),
      posts.map(_post).toList(),
      null,
    ),
    supportedLocales: const <Locale>[Locale('en'), Locale('de')],
    otherRoutes: otherRoutes,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings whose files are all there pass', _check);

  for (final (String what, Future<void> Function() check)
      in <(String, Future<void> Function())>[
        (
          'a language without translations',
          () => _check(languages: <String>['de', 'en', 'fr']),
        ),
        (
          'translations no visitor can choose',
          () => _check(languages: <String>['de']),
        ),
        ('no post at all', () => _check(posts: <String>[])),
        ('two posts on one route', () => _check(posts: <String>['/a', '/a'])),
        (
          'a post on the route of another page',
          () => _check(posts: <String>['/review']),
        ),
        ('a route without its slash', () => _check(posts: <String>['post'])),
        (
          'a photo outside the profile\'s repository',
          () => _check(photo: 'assets/photo.jpg'),
        ),
        ('a network without an icon', () => _check(network: 'Nowhere')),
      ]) {
    test('$what is refused', () {
      expect(check(), throwsA(isA<TestFailure>()));
    });
  }

  for (final String asset in <String>[
    'assets/post.md',
    'assets/post.webp',
    'assets/post.pdf',
    'assets/post.zip',
    _photo,
  ]) {
    test('a missing $asset is named', () {
      expect(
        _check(missing: <String>{asset}),
        throwsA(
          isA<FlutterError>().having(
            (FlutterError e) => e.message,
            'message',
            contains(asset),
          ),
        ),
      );
    });
  }
}
