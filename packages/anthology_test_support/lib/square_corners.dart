import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final RegExp _round = RegExp(
  r'(?:BorderRadius|Radius)\.(?:circular|elliptical)\(|ClipRRect|RRect\.from|StadiumBorder',
);

/// The Dart files under [directory] that round a corner.
List<String> filesThatRoundCorners(String directory) {
  final List<File> sources = <File>[
    for (final FileSystemEntity file in Directory(
      directory,
    ).listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart')) file,
  ];
  expect(sources, isNotEmpty, reason: 'no Dart file under $directory');
  return <String>[
    for (final File file in sources)
      if (_round.hasMatch(file.readAsStringSync())) file.path,
  ];
}

/// Registers the check of an app's own parts under `lib`; it reads the checkout, so it runs on the VM.
///
/// The kataglyphis-theme is square; a part that rounds its own corners stands out from the rest.
void registerSquareCornersTest() {
  test('no part of the app rounds a corner', () {
    expect(filesThatRoundCorners('lib'), isEmpty);
  });
}
