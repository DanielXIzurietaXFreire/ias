import 'package:flutter_test/flutter_test.dart';
import 'package:ias/main.dart';

void main() {
  testWidgets('Splash screen shows app name', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AISurveillanceApp());

    // Verify that Splash screen shows the title.
    expect(find.text('AI Surveillance'), findsOneWidget);
  });
}
