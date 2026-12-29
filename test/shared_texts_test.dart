@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A catalogue as the apps read it: Flutter's gen-l10n here, OrchestrANT's Python from the file itself.
Map<String, Object?> _catalogue(String language) =>
    (jsonDecode(File('lib/l10n/anthology_$language.arb').readAsStringSync())
          as Map<String, Object?>)
      ..removeWhere((String key, _) => key.startsWith('@'));

Set<String> _placeholders(Object? text) => <String>{
  for (final RegExpMatch match in RegExp(
    r'\{(\w+)(?:\}|, plural)',
  ).allMatches('$text'))
    match[1]!,
};

void main() {
  final Map<String, Object?> english = _catalogue('en');

  for (final String language in <String>['de', 'fr']) {
    test('$language has every text, with the same placeholders', () {
      final Map<String, Object?> other = _catalogue(language);
      expect(other.keys.toSet(), english.keys.toSet());
      for (final MapEntry<String, Object?> text in english.entries) {
        expect(other[text.key], isNotEmpty, reason: text.key);
        expect(
          _placeholders(other[text.key]),
          _placeholders(text.value),
          reason: text.key,
        );
      }
    });
  }
}
