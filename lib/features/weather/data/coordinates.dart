class Coordinates {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  /// Two decimals is roughly 1 km, finer than the weather models resolve, so
  /// it costs no accuracy and avoids sending a precise position to a third
  /// party. Rounded values are also what the cache is keyed on.
  Coordinates rounded() =>
      Coordinates(latitude: _round(latitude), longitude: _round(longitude));

  static double _round(double value) => (value * 100).round() / 100;

  @override
  bool operator ==(Object other) =>
      other is Coordinates &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => '$latitude, $longitude';
}
