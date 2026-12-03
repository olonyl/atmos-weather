import 'package:atmos_weather/features/weather/data/weather.dart';
import 'package:atmos_weather/features/weather/ui/weather_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<IconData> _icons(WeatherCondition c, {required bool isDay}) =>
    weatherIconLayers(c, isDay: isDay).map((l) => l.icon).toList();

void main() {
  test('every condition has an icon, by day and by night', () {
    for (final condition in WeatherCondition.values) {
      for (final isDay in [true, false]) {
        expect(
          weatherIconLayers(condition, isDay: isDay),
          isNotEmpty,
          reason: '$condition (day: $isDay)',
        );
      }
    }
  });

  test('clear and partly cloudy follow day and night', () {
    expect(_icons(WeatherCondition.clear, isDay: true), [Icons.sunny]);
    expect(_icons(WeatherCondition.clear, isDay: false), [
      Icons.nightlight_round,
    ]);
    expect(_icons(WeatherCondition.partlyCloudy, isDay: true), [
      Icons.sunny,
      Icons.cloud,
    ]);
    expect(_icons(WeatherCondition.partlyCloudy, isDay: false), [
      Icons.nightlight_round,
      Icons.cloud,
    ]);
  });

  test('precipitation reads as a cloud with its own symbols', () {
    final drizzle = _icons(WeatherCondition.drizzle, isDay: true);
    final rain = _icons(WeatherCondition.rain, isDay: true);
    final showers = _icons(WeatherCondition.rainShowers, isDay: true);

    expect(drizzle, [Icons.cloud, Icons.water_drop]);
    expect(rain.where((i) => i == Icons.water_drop), hasLength(2));
    expect(showers.where((i) => i == Icons.water_drop), hasLength(3));
    expect(
      _icons(WeatherCondition.snow, isDay: true).contains(Icons.ac_unit),
      isTrue,
    );
    expect(
      _icons(WeatherCondition.thunderstorm, isDay: true).contains(Icons.bolt),
      isTrue,
    );
  });

  test('similar conditions are told apart', () {
    final seen = <String>{};
    for (final condition in WeatherCondition.values) {
      final signature = weatherIconLayers(
        condition,
        isDay: true,
      ).map((l) => '${l.icon.codePoint}@${l.alignment}').join(',');
      // clear and mainlyClear intentionally share the sun.
      if (condition == WeatherCondition.mainlyClear) continue;
      expect(seen.add(signature), isTrue, reason: '$condition repeats another');
    }
  });

  testWidgets('is decorative for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: WeatherIcon(condition: WeatherCondition.rain, isDay: true),
      ),
    );

    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });
}
