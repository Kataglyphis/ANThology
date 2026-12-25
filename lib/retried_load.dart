import 'dart:async';

/// Keeps what a load gives; a failed one is forgotten, so the next [call] tries again.
class RetriedLoad<T> {
  RetriedLoad(this._load);

  /// Gets the number of the attempt, from 0.
  final Future<T> Function(int attempt) _load;
  Future<T>? _result;
  T? _value;
  int _attempt = 0;

  /// Whether a load runs or has worked.
  bool get started => _result != null;

  /// What the load gave, null until it has worked; for code that cannot wait.
  T? get value => _value;

  Future<T> call() {
    final Future<T>? kept = _result;
    if (kept != null) return kept;
    final Future<T> result = _result = _load(_attempt++);
    unawaited(
      result.then<void>(
        (T value) => _value = value,
        onError: (_) => _result = null,
      ),
    );
    return result;
  }
}
