import 'dart:math' as math;

/// The route of [routes] nearest to [missed], ignoring case, or null when none is near enough to be what was meant.
///
/// Near enough is at most a third of the longer path's letters changed, added or dropped, and never more than four:
/// `/colonie` finds `/colony`, while `/xyz` finds nothing rather than a random page.
String? closestRoute(String missed, Iterable<String> routes) {
  final String target = missed.toLowerCase();
  String? best;
  int bestDistance = 1 << 30;
  for (final String route in routes) {
    final String candidate = route.toLowerCase();
    final int allowed = math.min(
      4,
      math.max(target.length, candidate.length) ~/ 3,
    );
    final int distance = _editDistance(target, candidate);
    if (distance <= allowed && distance < bestDistance) {
      best = route;
      bestDistance = distance;
    }
  }
  return best;
}

int _editDistance(String a, String b) {
  List<int> previous = List<int>.generate(b.length + 1, (int j) => j);
  for (int i = 1; i <= a.length; i++) {
    final List<int> current = List<int>.filled(b.length + 1, i);
    for (int j = 1; j <= b.length; j++) {
      current[j] = math.min(
        math.min(current[j - 1] + 1, previous[j] + 1),
        previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
    previous = current;
  }
  return previous[b.length];
}
