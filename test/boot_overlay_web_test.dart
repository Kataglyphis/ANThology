// The shell's overlay is plain HTML, so only a browser run has one to remove.
@TestOn('browser')
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

import 'package:anthology/Boot/boot_overlay.dart';
import 'package:anthology/app_shell.dart';

void main() {
  test('fades the overlay out, then removes it', () async {
    final web.HTMLDivElement loading = web.HTMLDivElement()
      ..className = 'loading';
    final web.HTMLDivElement background = web.HTMLDivElement()
      ..id = 'background-animation';
    web.document.body!
      ..append(background)
      ..append(loading);

    dismissBootOverlay();
    expect(loading.classList.contains('fade-out'), isTrue);
    expect(background.classList.contains('fade-out'), isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(web.document.querySelector('.loading'), isNull);
    expect(web.document.getElementById('background-animation'), isNull);
  });

  testWidgets('stays until the app shell has drawn a page behind it', (
    WidgetTester tester,
  ) async {
    final web.HTMLDivElement loading = web.HTMLDivElement()
      ..className = 'loading';
    web.document.body!.append(loading);
    final Completer<int> settings = Completer<int>();
    await tester.pumpWidget(
      KataglyphisAppShell<int>(
        loadBootstrapData: () => settings.future,
        buildBinding: (_, _) => throw StateError('the settings never come'),
        appLocalizationsDelegates: const <LocalizationsDelegate<dynamic>>[],
        loadingBuilder: (_) => const SizedBox(),
        errorBuilder: (_, _, _) => const SizedBox(key: Key('failed')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(loading.classList.contains('fade-out'), isFalse);

    settings.completeError('no settings');
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('failed')), findsOneWidget);
    expect(loading.classList.contains('fade-out'), isTrue);
    await tester.pump(const Duration(milliseconds: 500));
    expect(web.document.querySelector('.loading'), isNull);
  });

  test('a page without the overlay is left alone', () {
    expect(dismissBootOverlay, returnsNormally);
  });
}
