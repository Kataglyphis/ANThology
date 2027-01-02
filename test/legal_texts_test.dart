@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _text(String name) =>
    File('assets/documents/footer/$name.md').readAsStringSync();

int _headings(String text) =>
    RegExp('^## ', multiLine: true).allMatches(text).length;

void main() {
  test('the legal texts hold no invented address and no text of a ministry', () {
    for (final String page in <String>[
      'imprint',
      'privacyPolicy',
      'cookieDeclaration',
    ]) {
      for (final String language in <String>['De', 'En']) {
        expect(
          _text('$page$language'),
          isNot(
            matches(
              RegExp(
                r'Elchwinkel|Bärstadt|18 305|dummy|ministry|Ministerium|\]\(#\)',
              ),
            ),
          ),
          reason: '$page$language',
        );
      }
    }
  });

  test('the imprint has one place for the address that a site\'s build fills in', () {
    for (final String language in <String>['De', 'En']) {
      expect(
        RegExp(
          r'^<!-- postal-address -->\r?$',
          multiLine: true,
        ).allMatches(_text('imprint$language')),
        hasLength(1),
        reason: language,
      );
    }
  });

  test('both languages of the privacy policy have the same sections', () {
    expect(
      _headings(_text('privacyPolicyDe')),
      _headings(_text('privacyPolicyEn')),
    );
    expect(_headings(_text('privacyPolicyEn')), greaterThan(5));
  });
}
