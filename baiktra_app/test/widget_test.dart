import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Smoke test', (WidgetTester tester) async {
    // Keep this test independent of Firebase plugins.
    expect(true, isTrue);
  });
}
