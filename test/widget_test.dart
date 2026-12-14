import 'package:flutter_test/flutter_test.dart';
import 'package:buswatch_campus/main.dart';

void main() {
  testWidgets('BusWatch Campus starts', (WidgetTester tester) async {
    await tester.pumpWidget(const BusWatchApp());

    expect(find.text('BusWatch Campus'), findsOneWidget);
  });
}