@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:anthology/latest_release_io.dart';
import 'package:flutter_test/flutter_test.dart';

final Uri _releasePage = Uri.parse('https://example.test/releases/latest');

class _FakeHttpClient extends Fake implements HttpClient {
  _FakeHttpClient(this.request);

  final _FakeHttpClientRequest request;
  final List<String> methods = <String>[];
  Duration? _connectionTimeout;
  Uri? requestedUri;
  Error? headError;
  int closeCalls = 0;
  bool? forceClosed;

  @override
  Duration? get connectionTimeout => _connectionTimeout;

  @override
  set connectionTimeout(Duration? value) {
    _connectionTimeout = value;
  }

  @override
  Future<HttpClientRequest> headUrl(Uri url) async {
    methods.add('HEAD');
    requestedUri = url;
    if (headError != null) throw headError!;
    return request;
  }

  @override
  void close({bool force = false}) {
    closeCalls++;
    forceClosed = force;
  }
}

class _FakeHttpClientRequest extends Fake implements HttpClientRequest {
  _FakeHttpClientRequest(this.respond);

  final Future<HttpClientResponse> Function() respond;
  bool _followRedirects = true;
  int closeCalls = 0;

  @override
  bool get followRedirects => _followRedirects;

  @override
  set followRedirects(bool value) {
    _followRedirects = value;
  }

  @override
  Future<HttpClientResponse> close() {
    closeCalls++;
    return respond();
  }
}

class _FakeHttpClientResponse extends Fake implements HttpClientResponse {
  _FakeHttpClientResponse(this.location, {this.drainGate});

  final String? location;
  final Completer<void>? drainGate;
  late final _FakeHttpHeaders fakeHeaders = _FakeHttpHeaders(location);
  int drainCalls = 0;

  @override
  HttpHeaders get headers => fakeHeaders;

  @override
  Future<R> drain<R>([R? futureValue]) {
    drainCalls++;
    final Future<void> drained = drainGate?.future ?? Future<void>.value();
    return drained.then<R>(
      (_) => Stream<List<int>>.empty().drain<R>(futureValue),
    );
  }
}

class _FakeHttpHeaders extends Fake implements HttpHeaders {
  _FakeHttpHeaders(this.location);

  final String? location;
  String? requestedName;

  @override
  String? value(String name) {
    requestedName = name;
    return name == HttpHeaders.locationHeader ? location : null;
  }
}

void main() {
  test('HEAD uses the URI and Location, then force-closes', () async {
    const Duration timeout = Duration(seconds: 3);
    const String location = 'https://example.test/a/b/releases/tag/v2.4.0';
    final _FakeHttpClientResponse response = _FakeHttpClientResponse(location);
    final _FakeHttpClientRequest request = _FakeHttpClientRequest(
      () async => response,
    );
    final _FakeHttpClient client = _FakeHttpClient(request);

    final String? tag = await fetchLatestReleaseWithClient(
      client,
      _releasePage,
      timeout,
    );

    expect(tag, 'v2.4.0');
    expect(client.connectionTimeout, timeout);
    expect(client.methods, <String>['HEAD']);
    expect(client.requestedUri, _releasePage);
    expect(request.followRedirects, isFalse);
    expect(request.closeCalls, 1);
    expect(response.drainCalls, 1);
    expect(response.fakeHeaders.requestedName, HttpHeaders.locationHeader);
    expect(client.closeCalls, 1);
    expect(client.forceClosed, isTrue);
  });

  test('missing and malformed Location values return null and close', () async {
    const List<String?> locations = <String?>[
      null,
      'https://example.test/a/b/releases',
      'https://example.test/a/b/releases/tag/v2.4.0?download=1',
    ];
    for (final String? location in locations) {
      final _FakeHttpClientResponse response = _FakeHttpClientResponse(
        location,
      );
      final _FakeHttpClientRequest request = _FakeHttpClientRequest(
        () async => response,
      );
      final _FakeHttpClient client = _FakeHttpClient(request);

      expect(
        await fetchLatestReleaseWithClient(
          client,
          _releasePage,
          const Duration(seconds: 1),
        ),
        isNull,
        reason: '$location',
      );
      expect(client.closeCalls, 1);
      expect(client.forceClosed, isTrue);
    }
  });

  test('a transport failure still force-closes the client', () async {
    final _FakeHttpClientRequest request = _FakeHttpClientRequest(
      () => throw StateError('unused'),
    );
    final _FakeHttpClient client = _FakeHttpClient(request)
      ..headError = StateError('offline');

    await expectLater(
      fetchLatestReleaseWithClient(
        client,
        _releasePage,
        const Duration(seconds: 1),
      ),
      throwsStateError,
    );
    expect(request.closeCalls, 0);
    expect(client.closeCalls, 1);
    expect(client.forceClosed, isTrue);
  });

  testWidgets('response timeout uses the supplied duration and force-closes', (
    tester,
  ) async {
    const Duration timeout = Duration(seconds: 2);
    final Completer<HttpClientResponse> response =
        Completer<HttpClientResponse>();
    final _FakeHttpClientRequest request = _FakeHttpClientRequest(
      () => response.future,
    );
    final _FakeHttpClient client = _FakeHttpClient(request);

    final Future<String?> pending = fetchLatestReleaseWithClient(
      client,
      _releasePage,
      timeout,
    );
    var completed = false;
    final Future<void> expectation =
        expectLater(pending, throwsA(isA<TimeoutException>())).whenComplete(() {
          completed = true;
        });
    await tester.pump();
    expect(request.closeCalls, 1);

    await tester.pump(const Duration(seconds: 1));
    expect(client.closeCalls, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(completed, isTrue, reason: 'the response did not finish at timeout');
    await expectation;

    expect(client.connectionTimeout, timeout);
    expect(client.closeCalls, 1);
    expect(client.forceClosed, isTrue);
  });

  testWidgets('draining stays outside the response timeout', (tester) async {
    const String location = 'https://example.test/a/b/releases/tag/v2.4.0';
    final Completer<void> drainGate = Completer<void>();
    final _FakeHttpClientResponse response = _FakeHttpClientResponse(
      location,
      drainGate: drainGate,
    );
    final _FakeHttpClientRequest request = _FakeHttpClientRequest(
      () async => response,
    );
    final _FakeHttpClient client = _FakeHttpClient(request);
    bool completed = false;
    Object? error;

    Future<String?> observe() async {
      try {
        final String? tag = await fetchLatestReleaseWithClient(
          client,
          _releasePage,
          const Duration(seconds: 1),
        );
        completed = true;
        return tag;
      } on Object catch (object) {
        error = object;
        completed = true;
        return null;
      }
    }

    final Future<String?> observed = observe();
    await tester.pump();
    expect(response.drainCalls, 1);

    await tester.pump(const Duration(seconds: 2));
    expect(completed, isFalse);
    expect(error, isNull);
    expect(client.closeCalls, 0);

    drainGate.complete();
    await tester.pump();
    expect(completed, isTrue, reason: 'the drain did not finish');
    expect(error, isNull);
    expect(await observed, 'v2.4.0');
    expect(client.closeCalls, 1);
    expect(client.forceClosed, isTrue);
  });
}
