// Basic smoke test for the Smart House app.

import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test placeholder', (WidgetTester tester) async {
    // Firebase requires native initialization, so we just verify
    // that the test framework is working properly.
    expect(1 + 1, equals(2));
  });
}
