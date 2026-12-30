import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Walks the app lifecycle to [target] one legal step at a time, as the
/// platform does.
void moveLifecycleTo(WidgetTester tester, AppLifecycleState target) {
  const order = [
    AppLifecycleState.resumed,
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.detached,
  ];
  final current = tester.binding.lifecycleState ?? AppLifecycleState.resumed;
  var index = order.indexOf(current);
  final targetIndex = order.indexOf(target);
  if (tester.binding.lifecycleState == null) {
    tester.binding.handleAppLifecycleStateChanged(order[index]);
  }
  while (index != targetIndex) {
    index += targetIndex > index ? 1 : -1;
    tester.binding.handleAppLifecycleStateChanged(order[index]);
  }
}
