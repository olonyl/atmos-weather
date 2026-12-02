/// Source of the current instant, injected so time-dependent logic is testable.
typedef Clock = DateTime Function();

/// Production clock. Always UTC so timestamps never depend on the browser's
/// time zone.
DateTime systemClock() => DateTime.now().toUtc();
