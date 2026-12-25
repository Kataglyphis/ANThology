// The settings readers both sites boot from: a missing or mistyped field must name itself, not render a blank page.
import 'package:anthology/app_settings.dart';
import 'package:anthology/blog_page_config.dart';
import 'package:anthology/json_helpers.dart';
import 'package:anthology/my_two_cents_config.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _postFields = <String>[
  'routingName',
  'shortDescriptionEN',
  'shortDescriptionDE',
  'filePath',
  'imageDir',
  'githubRepo',
  'landingPageEntryImagePath',
  'lastModified',
  'fileTitle',
  'fileAdditionalInfo',
  'fileBaseDir',
];

const List<String> _reviewFields = <String>[
  'routingName',
  'filePath',
  'imageDir',
  'mediaTitle',
  'fileBaseDir',
];

/// An entry whose [fields] hold their own names, so that a mixed-up one shows.
Map<String, dynamic> _entry(List<String> fields) => <String, dynamic>{
  for (final String field in fields) field: field,
};

const Map<String, String> _file = <String, String>{
  'baseDir': 'files/',
  'title': 'cv.pdf',
  'additionalInfo': 'English',
};

/// Expects [parse] to name each of [fields] that an entry lacks.
void _expectAllRequired(
  List<String> fields,
  Object Function(Map<String, dynamic> json) parse,
) {
  for (final String field in fields) {
    expect(
      () => parse(_entry(fields)..remove(field)),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains(field),
        ),
      ),
      reason: field,
    );
  }
}

void main() {
  group('requireStringField', () {
    test('returns the string', () {
      expect(requireStringField(<String, dynamic>{'a': 'x'}, 'a'), 'x');
    });

    test('names a missing field', () {
      expect(
        () => requireStringField(<String, dynamic>{}, 'routingName'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Missing required field: routingName',
          ),
        ),
      );
    });

    test('names a field of the wrong type and the type it had', () {
      expect(
        () => requireStringField(<String, dynamic>{'n': 3}, 'n'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Field "n" must be a String, got int',
          ),
        ),
      );
    });
  });

  group('parseDocsDesc', () {
    test('null is no appendix', () {
      expect(parseDocsDesc(null), isEmpty);
    });

    test('a non-list is refused', () {
      expect(() => parseDocsDesc(<String, dynamic>{}), throwsFormatException);
    });

    test(
      'keeps the objects, fills their missing keys and skips anything else',
      () {
        expect(
          parseDocsDesc(<dynamic>[
            <String, dynamic>{
              'baseDir': 'docs/',
              'title': 'T',
              'additionalInfo': 3,
            },
            'not an entry',
            <String, dynamic>{'title': 'Only a title'},
          ]),
          <Map<String, String>>[
            <String, String>{
              'baseDir': 'docs/',
              'title': 'T',
              'additionalInfo': '3',
            },
            <String, String>{
              'baseDir': '',
              'title': 'Only a title',
              'additionalInfo': '',
            },
          ],
        );
      },
    );
  });

  group('AppSettings.fromJsonFile', () {
    Map<String, dynamic> settings() => <String, dynamic>{
      'appNameDe': 'Ameise',
      'appNameEn': 'Ant',
      'appTitleDe': 'Titel',
      'appTitleEn': 'Title',
      'disableFooter': true,
    };

    test('reads the names, the footer switch and the locales as strings', () {
      final parsed = AppSettings.fromJsonFile(<String, dynamic>{
        ...settings(),
        'supportedLocales': <dynamic>['de', 'en'],
      });
      expect((parsed.appNameDe, parsed.appNameEn), ('Ameise', 'Ant'));
      expect(parsed.appTitleDe, 'Titel');
      expect(parsed.appTitleEn, 'Title');
      expect(parsed.disableFooter, isTrue);
      expect(parsed.supportedLocales, <String>['de', 'en']);
    });

    test('no supportedLocales is an empty list, not null', () {
      expect(AppSettings.fromJsonFile(settings()).supportedLocales, isEmpty);
    });
  });

  group('BlogPageConfig.fromJsonFile', () {
    test('each field comes from its own key', () {
      final config = BlogPageConfig.fromJsonFile(_entry(_postFields));
      expect(<String>[
        config.getRoutingName(),
        config.shortDescriptionEN,
        config.shortDescriptionDE,
        config.filePath,
        config.imageDir,
        config.githubRepo,
        config.landingPageEntryImagePath,
        config.lastModified,
        config.fileTitle,
        config.fileAdditionalInfo,
        config.fileBaseDir,
      ], _postFields);
    });

    test('the caption and the files may be absent', () {
      final bare = BlogPageConfig.fromJsonFile(_entry(_postFields));
      expect(bare.landingPageEntryImageCaptioning, isNull);
      expect(bare.docsDesc, isEmpty);
      final full = BlogPageConfig.fromJsonFile(<String, dynamic>{
        ..._entry(_postFields),
        'landingPageEntryImageCaptioning': 'A cat',
        'docsDesc': <Object>[_file],
      });
      expect(full.landingPageEntryImageCaptioning, 'A cat');
      expect(full.docsDesc, <Object>[_file]);
    });

    test('every required field, removed in turn, is named in the error', () {
      _expectAllRequired(_postFields, BlogPageConfig.fromJsonFile);
    });
  });

  group('MyTwoCentsConfig.fromJsonFile', () {
    test('each field comes from its own key', () {
      final config = MyTwoCentsConfig.fromJsonFile(_entry(_reviewFields));
      expect(<String>[
        config.getRoutingName(),
        config.filePath,
        config.imageDir,
        config.mediaTitle,
        config.fileBaseDir,
      ], _reviewFields);
    });

    test('the files may be absent', () {
      final Map<String, dynamic> entry = _entry(_reviewFields);
      expect(MyTwoCentsConfig.fromJsonFile(entry).docsDesc, isEmpty);
      entry['docsDesc'] = <Object>[_file];
      expect(MyTwoCentsConfig.fromJsonFile(entry).docsDesc, <Object>[_file]);
    });

    test('every required field, removed in turn, is named in the error', () {
      _expectAllRequired(_reviewFields, MyTwoCentsConfig.fromJsonFile);
    });
  });
}
