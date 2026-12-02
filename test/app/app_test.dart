import 'package:atmos_weather/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots', (tester) async {
    await tester.pumpWidget(const AtmosApp());

    expect(find.text('Atmos'), findsOneWidget);
  });
}
