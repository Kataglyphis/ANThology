import 'package:anthology/word_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every word must appear, in any order and case', () {
    const String text = 'Der Herr der Ringe\nTolkien';
    expect(matchesWords('tolkien RINGE', text), isTrue);
    expect(matchesWords('ring', text), isTrue);
    expect(matchesWords('ringe rowling', text), isFalse);
  });

  test('an empty search matches everything', () {
    expect(matchesWords('', 'text'), isTrue);
    expect(matchesWords(' \t ', ''), isTrue);
  });

  test('the words come in lower case, without the space around them', () {
    expect(searchWords('  AI\tSpielwiese '), <String>['ai', 'spielwiese']);
    expect(searchWords('  '), isEmpty);
  });
}
