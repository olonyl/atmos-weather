/// An authenticated session. Lives only in memory.
class Session {
  Session({required this.token, required this.expiresAt})
    : assert(expiresAt.isUtc, 'expiresAt must be UTC');

  /// Opaque identifier. Never log or persist it.
  final String token;

  /// Absolute expiry (UTC). There is no sliding expiration.
  final DateTime expiresAt;

  /// A session is expired exactly at [expiresAt], not one tick after.
  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  @override
  String toString() => 'Session(expiresAt: $expiresAt)';
}
