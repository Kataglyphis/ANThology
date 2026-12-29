import 'package:flutter_test/flutter_test.dart';

/// The words that address a person as "Sie". One that opens a sentence can mean a thing: "Sie bleibt hier", "Sie werden
/// genutzt". There only a verb in the plural other than "werden" counts.
final RegExp _formal = RegExp(
  r'\bIhnen\b|\bIhr(?:e[mnrs]?)?\b|[\p{L}\d,;)]\s+Sie\b|\bSie\s+(?!werden\b)(?:sind|\p{L}+en)\b',
  unicode: true,
);

/// The places in [german] that say "Sie" to a person, each with the words around it.
List<String> formalAddressesIn(String german) => <String>[
  for (final RegExpMatch match in _formal.allMatches(german))
    german.substring(
      (match.start - 30).clamp(0, german.length),
      (match.end + 30).clamp(0, german.length),
    ),
];

/// Registers the check that [texts], German by name, say "du" to a person.
void registerInformalGermanTest(Map<String, String> Function() texts) {
  test('the German texts say "du"', () {
    final Map<String, String> read = texts();
    expect(read, isNotEmpty);
    expect(<String>[
      for (final MapEntry<String, String>(:key, :value) in read.entries)
        for (final String place in formalAddressesIn(value)) '$key: $place',
    ], isEmpty);
  });
}
