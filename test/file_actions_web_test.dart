@TestOn('browser')
library;

import 'package:anthology/Media/Files/file_actions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a browser picks no folder and opens no path', () async {
    expect(await defaultFileActions.pickFolder(), isNull);
    await expectLater(
      defaultFileActions.openPath('/papers'),
      throwsUnsupportedError,
    );
  });
}
