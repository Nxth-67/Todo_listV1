import 'package:flutter_test/flutter_test.dart';
import 'package:todo/main.dart';

void main() {
  testWidgets('shows the to-do list screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('ToDo'), findsOneWidget);
  });
}
