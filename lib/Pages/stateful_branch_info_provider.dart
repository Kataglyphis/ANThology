abstract class StatefulBranchInfoProvider {
  const StatefulBranchInfoProvider();
  String getRoutingName();

  /// The rail page this one belongs to, marked while this one is open; null keeps the entry it was opened from.
  String? get railRoute => null;
}
