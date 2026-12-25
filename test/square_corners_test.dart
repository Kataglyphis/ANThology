@TestOn('vm')
library;

import 'dart:io';

import 'package:anthology_test_support/square_corners.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory lib;

  setUp(() => lib = Directory.systemTemp.createTempSync('square_corners'));
  tearDown(() => lib.deleteSync(recursive: true));

  void source(String name, String code) => File('${lib.path}/$name')
    ..createSync(recursive: true)
    ..writeAsStringSync(code);

  test('finds every way a part rounds a corner, in folders too', () {
    const List<String> round = <String>[
      'BorderRadius.circular(8)',
      'Radius.circular(8)',
      'Radius.elliptical(8, 4)',
      'ClipRRect(child: image)',
      'RRect.fromRectAndRadius(rect, radius)',
      'StadiumBorder()',
    ];
    for (final (int index, String code) in round.indexed) {
      source('parts/round_$index.dart', 'final part = $code;');
    }
    source('square.dart', 'final part = BorderRadius.zero; // a Radius');
    source('notes.md', 'StadiumBorder()');

    expect(
      <String>[
        for (final String path in filesThatRoundCorners(lib.path))
          path.split(RegExp(r'[/\\]')).last,
      ]..sort(),
      <String>[
        for (int index = 0; index < round.length; index++) 'round_$index.dart',
      ],
    );
  });

  test('refuses a folder without Dart files', () {
    expect(() => filesThatRoundCorners(lib.path), throwsA(isA<TestFailure>()));
  });
}
