import 'package:flutter_test/flutter_test.dart';

/// The words that address a person as "tu", and the orders a page gives to one. An order counts only where a sentence
/// begins: elsewhere the same letters are the third person or a noun.
final RegExp _familiar = RegExp(
  r"(?<![\p{L}'’])(?:tu|toi|ton|tes|te)(?![\p{L}'’])|(?<!\p{L})t['’]\p{L}"
  r'|(?:^|[.!?:;(\n]\s*)(?:Réessaie|Essaie|Vérifie|Choisis|Clique|Ouvre|Saisis|Écris|Indique|Sélectionne|Attends|Appuie|Recharge)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);

/// The places in [french] that say "tu" to a person, each with the words around it.
List<String> familiarAddressesIn(String french) => <String>[
  for (final RegExpMatch match in _familiar.allMatches(french))
    french.substring(
      (match.start - 30).clamp(0, french.length),
      (match.end + 30).clamp(0, french.length),
    ),
];

/// Registers the check that [texts], French by name, say "vous" to a person.
void registerFormalFrenchTest(Map<String, String> Function() texts) {
  test('the French texts say "vous"', () {
    final Map<String, String> read = texts();
    expect(read, isNotEmpty);
    expect(<String>[
      for (final MapEntry<String, String>(:key, :value) in read.entries)
        for (final String place in familiarAddressesIn(value)) '$key: $place',
    ], isEmpty);
  });
}
