@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:anthology_test_support/german_address.dart';
import 'package:flutter_test/flutter_test.dart';

/// The licence's own words on the copyright page, which stay as Creative Commons wrote them.
final RegExp _deed = RegExp(
  r'### Sie sind frei zu:.*(?=### Wie man richtig zitiert)',
  dotAll: true,
);

void main() {
  test('a formal address is found, a "sie" for a thing is not', () {
    for (final String formal in const <String>[
      'Prüfen Sie die Adresse.',
      'Fragt GitHub, wenn Sie diese Seite öffnen.',
      'GitHub sieht dabei Ihre IP-Adresse.',
      'Das steht Ihnen zu.',
      'Markieren Sie sie.',
      'Sie können das ändern.',
      'Fertig. Sie sind verbunden.',
      'Bitte beachten\nSie den Hinweis.',
    ]) {
      expect(formalAddressesIn(formal), isNotEmpty, reason: formal);
    }
    for (final String thing in const <String>[
      'Eine Bilddatei wählen. Sie bleibt auf diesem Gerät.',
      'Eine Platine. Sie meldet ihren Zustand, und ihre LED lässt sich schalten.',
      'Cookies sind Dateien. Sie werden genutzt, um etwas zu speichern.',
      'Markiere sie, und die Kamera ignoriert diese Stelle.',
      'Gib ihnen einen Namen.',
    ]) {
      expect(formalAddressesIn(thing), isEmpty, reason: thing);
    }
  });

  registerInformalGermanTest(
    () => <String, String>{
      'anthology_de.arb':
          (jsonDecode(File('lib/l10n/anthology_de.arb').readAsStringSync())
                  as Map<String, Object?>)
              .values
              .whereType<String>()
              .join('\n'),
      for (final File page in Directory(
        'assets/documents/footer',
      ).listSync().whereType<File>())
        if (page.path.endsWith('De.md'))
          page.path: page.readAsStringSync().replaceFirst(_deed, ''),
    },
  );
}
