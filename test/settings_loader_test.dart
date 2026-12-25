import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:anthology/blog_page_config.dart';
import 'package:anthology/kataglyphis_profile.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:anthology/settings_loader.dart';

const String _ownPath = 'assets/settings/own.json';

Map<String, dynamic> _post(
  String route,
  String title, {
  List<String> files = const <String>[],
}) => <String, dynamic>{
  'routingName': route,
  'shortDescriptionEN': title,
  'shortDescriptionDE': title,
  'filePath': 'assets/documents/blog/post.md',
  'imageDir': 'assets/images/blog',
  'githubRepo': 'repo',
  'landingPageEntryImagePath': 'assets/images/blog/entry.jpg',
  'lastModified': '01.01.2024',
  'fileTitle': 'post.pdf',
  'fileAdditionalInfo': 'PDF version',
  'fileBaseDir': 'assets/documents/blog/',
  'docsDesc': _files(files),
};

List<Map<String, String>> _files(List<String> titles) => <Map<String, String>>[
  for (final String title in titles)
    <String, String>{'baseDir': 'files/', 'title': title, 'additionalInfo': ''},
];

/// The five files an app boots from, its own one last.
Map<String, String> _settings() => <String, String>{
  appSettingsPath: jsonEncode(<String, dynamic>{
    'appNameDe': 'MeinBlog',
    'appNameEn': 'MyBlog',
    'appTitleDe': 'Willkommen',
    'appTitleEn': 'Welcome',
    'disableFooter': false,
    'supportedLocales': <String>['de', 'en'],
  }),
  profilePath: jsonEncode(<String, dynamic>{
    'firstName': 'Ada',
    'lastName': 'Lovelace',
    'businessEmail': 'ada@example.org',
    'quotation': 'Q',
    'photo': 'profile/photo.jpg',
    'skills': <String, String>{'de': 'de.json', 'en': 'en.json'},
    'links': <String, String>{},
  }),
  sharedPostsPath: jsonEncode(<Object>[_post('/shared', 'Shared')]),
  blogSettingsPath: jsonEncode(<Object>[
    _post('/own', 'Own'),
    <String, dynamic>{'routingName': '/shared', 'shared': true},
  ]),
  _ownPath: jsonEncode(<String, int>{'answer': 42}),
};

Future<SharedSettings<int>> _load(Future<String> Function(String) loadString) =>
    SettingsLoader(loadString: loadString).loadShared(
      _ownPath,
      (Object? json) => (json as Map<String, dynamic>)['answer'] as int,
    );

List<String> _titles(BlogPageConfig post) => <String>[
  for (final Map<String, String> file in post.docsDesc) file['title']!,
];

void main() {
  group('loadShared', () {
    test('reads what both apps boot from and the app\'s own file', () async {
      final Map<String, String> settings = _settings();
      final List<String> read = <String>[];
      final (app, user, posts, own) = await _load((String path) async {
        read.add(path);
        return settings[path]!;
      });
      expect(app.appNameDe, 'MeinBlog');
      expect(user.myName, 'Ada Lovelace');
      expect(
        <String>[
          for (final BlogPageConfig post in posts) post.shortDescriptionEN,
        ],
        <String>['Own', 'Shared'],
      );
      expect(own, 42);
      expect(read, unorderedEquals(settings.keys));
    });

    for (final String path in _settings().keys) {
      test('$path: a missing file is reported as it was thrown', () {
        final Exception error = Exception('no $path');
        expect(
          _load((String asked) async {
            if (asked == path) throw error;
            return _settings()[asked]!;
          }),
          throwsA(same(error)),
        );
      });

      test('$path: malformed JSON is refused', () {
        expect(
          _load(
            (String asked) async =>
                asked == path ? '{invalid json' : _settings()[asked]!,
          ),
          throwsFormatException,
        );
      });
    }

    // An unhandled error of a later file would fail this test.
    test('the first of several failures is the one rethrown', () async {
      await expectLater(
        _load((String path) => Future<String>.error(path)),
        throwsA(appSettingsPath),
      );
    });
  });

  group('parseBlogPageConfigs', () {
    final List<Object> sharedPosts = <Object>[
      _post('/a', 'A', files: <String>['shared.zip']),
      _post('/b', 'B'),
    ];

    test('the app chooses its shared posts and their order', () {
      final List<BlogPageConfig> posts = parseBlogPageConfigs(<Object>[
        <String, dynamic>{'routingName': '/b', 'shared': true},
      ], sharedPosts: sharedPosts);
      expect(posts.single.shortDescriptionEN, 'B');
    });

    test('its files come before the shared ones, its fields replace them', () {
      final BlogPageConfig post = parseBlogPageConfigs(<Object>[
        <String, dynamic>{
          'routingName': '/a',
          'shared': true,
          'lastModified': '02.02.2025',
          'docsDesc': _files(<String>['cv.pdf']),
        },
      ], sharedPosts: sharedPosts).single;
      expect(_titles(post), <String>['cv.pdf', 'shared.zip']);
      expect(post.lastModified, '02.02.2025');
      expect(post.shortDescriptionEN, 'A');
    });

    test('a complete entry stays the app\'s own, whatever its route', () {
      final BlogPageConfig post = parseBlogPageConfigs(<Object>[
        _post('/a', 'Own', files: <String>['own.pdf']),
      ], sharedPosts: sharedPosts).single;
      expect(post.shortDescriptionEN, 'Own');
      expect(_titles(post), <String>['own.pdf']);
    });

    test('a route without a shared post is named', () {
      for (final Object? shared in <Object?>[sharedPosts, null]) {
        expect(
          () => parseBlogPageConfigs(<Object>[
            <String, dynamic>{'routingName': '/c', 'shared': true},
          ], sharedPosts: shared),
          throwsA(
            isA<FormatException>().having(
              (FormatException e) => e.message,
              'message',
              contains('/c'),
            ),
          ),
        );
      }
    });

    test('no entries are no posts', () {
      expect(
        parseBlogPageConfigs(<Object>[], sharedPosts: sharedPosts),
        isEmpty,
      );
    });
  });

  test('parseMyTwoCentsConfigs reads each review', () {
    final Map<String, String> review = <String, String>{
      'routingName': '/books/a',
      'filePath': 'a.md',
      'imageDir': 'images',
      'mediaTitle': 'A',
      'fileBaseDir': 'files/',
    };
    expect(
      <String>[
        for (final MyTwoCentsConfig config in parseMyTwoCentsConfigs(<Object>[
          review,
          <String, String>{...review, 'mediaTitle': 'B'},
        ]))
          config.mediaTitle,
      ],
      <String>['A', 'B'],
    );
  });

  test(
    'every file the shared posts name is there and declared in pubspec.yaml',
    () {
      const String package = 'packages/anthology/';
      final List<BlogPageConfig> posts = parseBlogPageConfigs(
        jsonDecode(
          File(sharedPostsPath.substring(package.length)).readAsStringSync(),
        ),
      );
      final Set<String> pubspec = <String>{
        for (final String line in File('pubspec.yaml').readAsLinesSync())
          line.trim(),
      };
      expect(posts, isNotEmpty);
      for (final BlogPageConfig post in posts) {
        for (final String asset in <String>[
          post.filePath,
          post.landingPageEntryImagePath,
          '${post.fileBaseDir}${post.fileTitle}',
          for (final Map<String, String> file in post.docsDesc)
            '${file['baseDir']}${file['title']}',
        ]) {
          expect(asset, startsWith(package), reason: post.routingName);
          final String path = asset.substring(package.length);
          expect(File(path).existsSync(), isTrue, reason: path);
          final String folder = path.substring(0, path.lastIndexOf('/') + 1);
          expect(pubspec, contains('- $folder'), reason: path);
        }
      }
    },
    // Reads the checkout; a browser test serves no files.
    testOn: 'vm',
  );
}
