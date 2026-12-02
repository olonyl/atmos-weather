import 'package:atmos_weather/features/weather/data/coordinates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rounds to two decimals', () {
    const coordinates = Coordinates(latitude: 19.43259, longitude: -99.13326);

    expect(coordinates.rounded().latitude, 19.43);
    expect(coordinates.rounded().longitude, -99.13);
  });

  test('nearby positions share the same rounded value', () {
    const a = Coordinates(latitude: 19.4321, longitude: -99.1331);
    const b = Coordinates(latitude: 19.4349, longitude: -99.1349);

    expect(a.rounded(), b.rounded());
    expect(a.rounded().hashCode, b.rounded().hashCode);
  });

  test('rejects out-of-range and non-finite values', () {
    expect(const Coordinates(latitude: 19.4, longitude: -99.1).isValid, isTrue);
    expect(const Coordinates(latitude: 91, longitude: 0).isValid, isFalse);
    expect(const Coordinates(latitude: 0, longitude: -181).isValid, isFalse);
    expect(
      const Coordinates(latitude: double.nan, longitude: 0).isValid,
      isFalse,
    );
  });
}
