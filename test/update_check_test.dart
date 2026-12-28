import 'dart:async';

import 'package:anthology/latest_release_stub.dart' as release_stub;
import 'package:anthology/latest_release_stub.dart'
    if (dart.library.io) 'package:anthology/latest_release_io.dart'
    as conditional_release;
import 'package:anthology/update_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

final Uri _releasePage = Uri.parse('https://example.test/releases/latest');

UpdateCheck _check(
  LatestReleaseFetcher fetcher, {
  String installed = '2.3.0',
  Duration requestTimeout = const Duration(seconds: 10),
}) {
  return UpdateCheck(
    installed: installed,
    latestReleasePage: _releasePage,
    latestRelease: fetcher,
    requestTimeout: requestTimeout,
  );
}

List<String> _captureDebugMessages() {
  final DebugPrintCallback original = debugPrint;
  final List<String> messages = <String>[];
  debugPrint = (String? message, {int? wrapWidth}) {
    messages.add(message ?? '');
  };
  addTearDown(() {
    debugPrint = original;
  });
  return messages;
}

void main() {
  test('only a higher numeric three-component version is newer', () {
    const List<(String, String)> newer = <(String, String)>[
      ('v2.3.1', '2.3.0'),
      ('v2.10.0', '2.9.9'),
      ('v3.0.0', '2.9.9'),
      ('2.3.10', 'v2.3.9'),
    ];
    for (final (String offered, String installed) in newer) {
      expect(
        isNewerVersion(offered, installed),
        isTrue,
        reason: '$offered should be newer than $installed',
      );
    }

    const List<String> notNewer = <String>[
      'v2.3.0',
      '2.3.0',
      'v2.2.9',
      'v1.9.9',
      'x',
      '',
      '2.3',
      '2.3.0.0',
      '2.4.0-beta',
      'V2.4.0',
      ' 2.4.0',
      '2.4.0 ',
      'v2.4',
      '2.4.x',
      '+2.4.0',
    ];
    for (final String offered in notNewer) {
      expect(isNewerVersion(offered, '2.3.0'), isFalse, reason: offered);
    }
    for (final String installed in <String>[
      'x',
      '2.3',
      '2.3.0.0',
      '2.3.0-beta',
      'V2.3.0',
      ' 2.3.0',
    ]) {
      expect(isNewerVersion('2.4.0', installed), isFalse, reason: installed);
    }
  });

  test('the tag comes only from an address ending in a release tag', () {
    const String releases = 'https://github.com/a/b/releases';
    expect(releaseTagOf('$releases/tag/v2.3.1'), 'v2.3.1');
    expect(releaseTagOf('$releases/tag/2.3.1'), '2.3.1');
    expect(releaseTagOf('/releases/tag/v2.3.1'), 'v2.3.1');
    expect(releaseTagOf(releases), isNull);
    expect(releaseTagOf('$releases/tag/'), isNull);
    expect(releaseTagOf('$releases/tag/v2.3.1/'), isNull);
    expect(releaseTagOf('$releases/tag/v2.3.1?download=1'), isNull);
    expect(releaseTagOf('$releases/tag/v2.3.1#notes'), isNull);
    expect(releaseTagOf(null), isNull);
  });

  test('the non-native fetcher returns null', () async {
    expect(
      await release_stub.fetchLatestRelease(
        _releasePage,
        const Duration(seconds: 1),
      ),
      isNull,
    );
  });

  test('the conditional fetcher satisfies the injected contract', () {
    final LatestReleaseFetcher fetcher = conditional_release.fetchLatestRelease;
    final UpdateCheck check = _check(fetcher);
    expect(check.latestRelease, same(fetcher));
  });

  test('the default state, URI and timeout reach the fetcher', () async {
    final List<(Uri, Duration)> calls = <(Uri, Duration)>[];
    final UpdateCheck check = UpdateCheck(
      installed: '2.3.0',
      latestReleasePage: _releasePage,
      latestRelease: (Uri page, Duration timeout) async {
        calls.add((page, timeout));
        return null;
      },
    );

    expect(check.enabled.value, isTrue);
    expect(check.newer.value, isNull);
    expect(check.requestTimeout, const Duration(seconds: 10));
    await check.run();
    expect(calls, <(Uri, Duration)>[
      (_releasePage, const Duration(seconds: 10)),
    ]);
  });

  test('a custom release URI and timeout are injected', () async {
    final Uri page = Uri.parse('https://example.test/custom/latest');
    const Duration timeout = Duration(milliseconds: 250);
    (Uri, Duration)? call;
    final UpdateCheck check = UpdateCheck(
      installed: '2.3.0',
      latestReleasePage: page,
      requestTimeout: timeout,
      latestRelease: (Uri uri, Duration duration) async {
        call = (uri, duration);
        return null;
      },
    );

    await check.run();
    expect(call, (page, timeout));
  });

  test('concurrent runs share one attempt', () async {
    final Completer<String?> answer = Completer<String?>();
    int asked = 0;
    final UpdateCheck check = _check((Uri page, Duration timeout) {
      asked++;
      return answer.future;
    });

    final Future<void> first = check.run();
    final Future<void> second = check.run();
    expect(asked, 1);
    answer.complete('v2.4.0');
    await Future.wait(<Future<void>>[first, second]);
    expect(check.newer.value, '2.4.0');

    await check.run();
    expect(asked, 1);
  });

  test('every non-throwing answer leaves the attempt asked', () async {
    const List<String?> answers = <String?>[
      null,
      '',
      'malformed',
      'v2.3.0',
      '2.2.9',
      'v2.4.0',
    ];
    for (final String? answer in answers) {
      int asked = 0;
      final UpdateCheck check = _check((Uri page, Duration timeout) async {
        asked++;
        return answer;
      });

      await check.run();
      await check.run();
      await check.run();
      expect(asked, 1, reason: 'answer: $answer');
      expect(
        check.newer.value,
        answer == 'v2.4.0' ? '2.4.0' : null,
        reason: 'answer: $answer',
      );
    }
  });

  test('failure logs and permits one explicit retry', () async {
    final List<String> messages = _captureDebugMessages();
    int asked = 0;
    final UpdateCheck check = _check((Uri page, Duration timeout) async {
      asked++;
      if (asked == 1) throw StateError('offline');
      return 'v2.4.0';
    });

    await check.run();
    expect(asked, 1);
    expect(check.newer.value, isNull);
    expect(messages, <String>[
      'no answer about a new version: Bad state: offline',
    ]);

    await check.run();
    await check.run();
    expect(asked, 2);
    expect(check.newer.value, '2.4.0');
    expect(messages, hasLength(1));
  });

  testWidgets('fake time alone never retries', (tester) async {
    final List<String> messages = _captureDebugMessages();
    int asked = 0;
    final UpdateCheck check = _check((Uri page, Duration timeout) async {
      asked++;
      if (asked == 1) throw StateError('offline');
      return 'v2.4.0';
    });

    await check.run();
    await tester.pump(const Duration(minutes: 1));
    expect(asked, 1);

    await check.run();
    expect(asked, 2);
    await tester.pump(const Duration(minutes: 1));
    await check.run();
    expect(asked, 2);
    expect(check.newer.value, '2.4.0');
    expect(messages, hasLength(1));
  });

  test('opt-out performs zero fetches', () async {
    int asked = 0;
    final UpdateCheck check = _check((Uri page, Duration timeout) async {
      asked++;
      return 'v2.4.0';
    });
    check.enabled.value = false;

    await check.run();
    await check.run();
    expect(asked, 0);
    expect(check.newer.value, isNull);
  });

  test('disabling retains newer and re-enabling uses the cache', () async {
    int asked = 0;
    final UpdateCheck check = _check((Uri page, Duration timeout) async {
      asked++;
      return 'v2.4.0';
    });
    await check.run();

    check.enabled.value = false;
    expect(check.newer.value, '2.4.0');
    await check.run();
    check.enabled.value = true;
    await check.run();

    expect(asked, 1);
    expect(check.newer.value, '2.4.0');
  });

  test('TimeoutException resets the attempt for an explicit retry', () async {
    final List<String> messages = _captureDebugMessages();
    int asked = 0;
    final UpdateCheck check = _check((Uri page, Duration timeout) async {
      asked++;
      if (asked == 1) {
        throw TimeoutException('offline', const Duration(seconds: 10));
      }
      return 'v2.4.0';
    });

    await check.run();
    expect(asked, 1);
    expect(check.newer.value, isNull);
    await check.run();
    await check.run();

    expect(asked, 2);
    expect(check.newer.value, '2.4.0');
    expect(messages.single, startsWith('no answer about a new version:'));
    expect(messages.single, contains('TimeoutException'));
  });
}
