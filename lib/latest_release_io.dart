import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:anthology/update_check.dart' show releaseTagOf;

/// Reads the tag from a release page's redirect without using GitHub's API.
Future<String?> fetchLatestRelease(
  Uri latestReleasePage,
  Duration requestTimeout,
) {
  return fetchLatestReleaseWithClient(
    HttpClient(),
    latestReleasePage,
    requestTimeout,
  );
}

/// Runs the same request with an injected client for fake-transport tests.
@visibleForTesting
Future<String?> fetchLatestReleaseWithClient(
  HttpClient client,
  Uri latestReleasePage,
  Duration requestTimeout,
) async {
  try {
    client.connectionTimeout = requestTimeout;
    final HttpClientRequest request = await client.headUrl(latestReleasePage);
    request.followRedirects = false;
    final HttpClientResponse response = await request.close().timeout(
      requestTimeout,
    );
    await response.drain<void>();
    return releaseTagOf(response.headers.value(HttpHeaders.locationHeader));
  } finally {
    client.close(force: true);
  }
}
