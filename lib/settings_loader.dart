import 'dart:convert' show json;
import 'dart:developer' as developer;

import 'package:flutter/services.dart' show rootBundle;

import 'package:anthology/app_settings.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/json_helpers.dart';
import 'package:anthology/kataglyphis_profile.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:anthology/user_settings.dart';

/// Where an app keeps its own settings; [SettingsLoader.loadShared] reads both.
const String appSettingsPath = 'assets/settings/app_settings.json';
const String blogSettingsPath = 'assets/settings/blog_settings.json';

/// The posts this package brings, for the apps that list them in their blog settings.
const String sharedPostsPath =
    'packages/anthology/assets/documents/blog/shared_posts.json';

/// What an app that shows posts boots from, and the settings [T] of its own.
typedef SharedSettings<T> = (
  AppSettings,
  UserSettings,
  List<BlogPageConfig>,
  T,
);

/// Reads settings JSON off the asset bundle; a missing or malformed file is logged and rethrown, never swallowed.
class SettingsLoader {
  SettingsLoader({Future<String> Function(String path)? loadString})
    : _loadString = loadString ?? rootBundle.loadString;

  final Future<String> Function(String path) _loadString;

  /// The app's settings, the owner's profile, the app's posts and its own file at [ownPath], read in parallel; the first
  /// failure is rethrown as it was thrown.
  ///
  /// The profile comes from the Kataglyphis repository ([profilePath]), not from the app.
  Future<SharedSettings<T>> loadShared<T>(
    String ownPath,
    T Function(Object? json) parseOwn,
  ) async {
    final Future<AppSettings> app = load(appSettingsPath, parseAppSettings);
    final Future<UserSettings> profile = load(
      profilePath,
      parseKataglyphisProfile,
    );
    final Future<Object?> entries = load(blogSettingsPath, (json) => json);
    final Future<Object?> shared = load(sharedPostsPath, (json) => json);
    final Future<T> own = load(ownPath, parseOwn);
    await Future.wait<Object?>(<Future<Object?>>[
      app,
      profile,
      entries,
      shared,
      own,
    ]);
    final (Object? posts, Object? sharedPosts) = (await entries, await shared);
    return (
      await app,
      await profile,
      _parse(
        blogSettingsPath,
        () => parseBlogPageConfigs(posts, sharedPosts: sharedPosts),
      ),
      await own,
    );
  }

  /// [path]'s JSON, decoded and handed to [parse].
  Future<T> load<T>(String path, T Function(Object? json) parse) async {
    final String text;
    try {
      text = await _loadString(path);
    } catch (e) {
      developer.log(
        'Failed to load $path: $e',
        name: 'SettingsLoader',
        error: e,
      );
      rethrow;
    }
    return _parse(path, () => parse(json.decode(text)));
  }

  T _parse<T>(String path, T Function() parse) {
    try {
      return parse();
    } catch (e) {
      developer.log(
        'Failed to parse $path: $e',
        name: 'SettingsLoader',
        error: e,
      );
      rethrow;
    }
  }
}

/// An app settings object, as `app_settings.json` holds it.
AppSettings parseAppSettings(Object? json) =>
    AppSettings.fromJsonFile(json as Map<String, dynamic>);

/// A list of blog posts, as `blog_settings.json` holds it.
///
/// An entry with `"shared": true` is the post of its route in [sharedPosts]. What else it names is the app's own: files in
/// `docsDesc` come before the shared ones, any other field replaces the shared one.
List<BlogPageConfig> parseBlogPageConfigs(Object? json, {Object? sharedPosts}) {
  final List<Map<String, dynamic>> shared = <Map<String, dynamic>>[
    ...?(sharedPosts as List<dynamic>?)?.cast(),
  ];
  return <BlogPageConfig>[
    for (final Map<String, dynamic> entry
        in (json as List<dynamic>).cast<Map<String, dynamic>>())
      BlogPageConfig.fromJsonFile(
        entry['shared'] == true ? _sharedPost(entry, shared) : entry,
      ),
  ];
}

Map<String, dynamic> _sharedPost(
  Map<String, dynamic> entry,
  List<Map<String, dynamic>> shared,
) {
  final String route = requireStringField(entry, 'routingName');
  final Map<String, dynamic> post = shared.firstWhere(
    (Map<String, dynamic> post) => post['routingName'] == route,
    orElse: () => throw FormatException('No shared post has the route $route'),
  );
  return <String, dynamic>{
    ...post,
    ...entry,
    'docsDesc': <dynamic>[
      ...?entry['docsDesc'] as List<dynamic>?,
      ...?post['docsDesc'] as List<dynamic>?,
    ],
  };
}

/// A list of media reviews, as `my_two_cents_settings.json` holds it.
List<MyTwoCentsConfig> parseMyTwoCentsConfigs(Object? json) =>
    (json as List<dynamic>)
        .map((e) => MyTwoCentsConfig.fromJsonFile(e as Map<String, dynamic>))
        .toList();
