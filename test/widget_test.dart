import 'package:flutter_test/flutter_test.dart';
import 'package:tarla_ai/main.dart';

void main() {
  testWidgets('TarlaAI starts', (WidgetTester tester) async {
    await tester.pumpWidget(const TarlaAIApp());
    expect(find.text('TarlaAI'), findsOneWidget);
  });
}
