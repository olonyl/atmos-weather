import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Goes through the legal lifecycle transitions a hidden tab takes and comes
/// back to `resumed`. The test binding does not generate the intermediate
/// states the engine would.
void backgroundAndResume(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}
