import 'package:flutter_test/flutter_test.dart';

import 'package:phoenix_app/main.dart';

void main() {
  testWidgets('Phoenix app opens landing page', (WidgetTester tester) async {
    await tester.pumpWidget(const PhoenixApp(firebaseReady: false));
    await tester.pump();
    expect(find.text("One Industry's Waste."), findsOneWidget);
  });
}
