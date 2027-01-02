@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const List<String> _pages = <String>[
  'imprint',
  'privacyPolicy',
  'cookieDeclaration',
];

final RegExp _invented = RegExp(
  r'Elchwinkel|Bärstadt|18 305|dummy|ministry|Ministerium|\]\(#\)',
);

final RegExp _addressLine = RegExp(
  r'^<!-- postal-address -->\r?$',
  multiLine: true,
);

String _text(String name) =>
    File('assets/documents/footer/$name.md').readAsStringSync();

int _headings(String name) =>
    RegExp('^## ', multiLine: true).allMatches(_text(name)).length;

void main() {
  test('no legal text holds an invented address or a dead link', () {
    for (final String page in _pages) {
      for (final String name in <String>['${page}De', '${page}En']) {
        expect(_text(name), isNot(matches(_invented)), reason: name);
      }
    }
  });

  test("a site's build finds one place for the address", () {
    for (final String name in <String>['imprintDe', 'imprintEn']) {
      final Iterable<Match> places = _addressLine.allMatches(_text(name));
      expect(places, hasLength(1), reason: name);
    }
  });

  test('both languages of the policy have the same sections', () {
    final int english = _headings('privacyPolicyEn');
    expect(_headings('privacyPolicyDe'), english);
    expect(english, greaterThan(5));
  });
}
