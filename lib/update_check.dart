import 'dart:async';

import 'package:flutter/foundation.dart';

/// Fetches a release tag with the supplied page and request timeout.
typedef LatestReleaseFetcher =
    Future<String?> Function(Uri latestReleasePage, Duration requestTimeout);

/// The three numbers of `2.3.0` or `v2.3.0`; `null` for anything else.
List<int>? _numbers(String version) {
  final match = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$').firstMatch(version);
  if (match == null) return null;
  return <int>[for (int i = 1; i <= 3; i++) int.parse(match.group(i)!)];
}

/// Whether [offered] is newer than [installed]; an unreadable version is not.
bool isNewerVersion(String offered, String installed) {
  final a = _numbers(offered), b = _numbers(installed);
  if (a == null || b == null) return false;
  for (int i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

/// The tag at the end of a `/releases/tag/<tag>` location.
String? releaseTagOf(String? location) =>
    RegExp(r'/releases/tag/([^/?#]+)$').firstMatch(location ?? '')?.group(1);

/// Stores the newer release found by an injected fetcher.
class UpdateCheck {
  UpdateCheck({
    required this.installed,
    required this.latestReleasePage,
    required this.latestRelease,
    this.requestTimeout = const Duration(seconds: 10),
  });

  final String installed;
  final Uri latestReleasePage;
  final LatestReleaseFetcher latestRelease;
  final Duration requestTimeout;

  /// The person's switch; the app owns saving it.
  final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);

  /// The newer tag without its leading `v`; `null` until one is known.
  final ValueNotifier<String?> newer = ValueNotifier<String?>(null);

  bool _asked = false;

  Future<void> run() async {
    if (!enabled.value || _asked) return;
    // Set this before awaiting so concurrent calls share one attempt.
    _asked = true;
    try {
      final String? tag = await latestRelease(
        latestReleasePage,
        requestTimeout,
      );
      if (tag != null && isNewerVersion(tag, installed)) {
        newer.value = tag.replaceFirst('v', '');
      }
    } on Object catch (error) {
      _asked = false;
      debugPrint('no answer about a new version: $error');
    }
  }
}
