import 'package:elinext_test_task/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Gallery page smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ElinextApp());
    // The app bar title should be present.
    expect(find.text('Image Gallery'), findsOneWidget);
  });
}
