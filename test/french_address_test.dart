@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:anthology_test_support/french_address.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a familiar address is found, a "vous" and a third person are not', () {
    for (final String familiar in const <String>[
      'Impossible de charger cette liste. Réessaie plus tard.',
      'Tu peux changer cela.',
      'Rien ne quitte ton appareil.',
      "Cette page t'attend.",
      'Vérifie la connexion.',
    ]) {
      expect(familiarAddressesIn(familiar), isNotEmpty, reason: familiar);
    }
    for (final String polite in const <String>[
      'Impossible de charger cette liste. Réessayez plus tard.',
      "Interroge GitHub à l'ouverture de cette page.",
      'Une partie de cette page. Rien ne quitte votre appareil.',
      "Le modèle ouvre l'image et indique son nom.",
      'Tout est à jour.',
    ]) {
      expect(familiarAddressesIn(polite), isEmpty, reason: polite);
    }
  });

  registerFormalFrenchTest(
    () => <String, String>{
      'anthology_fr.arb':
          (jsonDecode(File('lib/l10n/anthology_fr.arb').readAsStringSync())
                  as Map<String, Object?>)
              .values
              .whereType<String>()
              .join('\n'),
    },
  );
}
