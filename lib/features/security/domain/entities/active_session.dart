/// A device signed in to the user's account.
final class ActiveSession {
  const ActiveSession({
    required this.id,
    this.device,
    required this.lastActiveAt,
    required this.isCurrent,
    this.location,
  });

  final String id;
  /// The device as the server knows it (its `User-Agent`); null when unknown.
  final String? device;

  /// Approximate place, when the server knows it (e.g. `Quezon City, PH`).
  final String? location;
  final DateTime lastActiveAt;

  /// This device's own session (it can't be logged out from the list).
  final bool isCurrent;
}
