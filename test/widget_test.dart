import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twintrace/main.dart';

void main() {
  testWidgets('TwinTrace app launch smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TwinTraceApp(),
      ),
    );

    expect(find.text('Twin'), findsOneWidget);
    expect(find.text('Trace'), findsOneWidget);
    expect(find.text('Mirror Draw Brain Training for Kids'), findsOneWidget);

    // Let splash timer finish and transition to Home
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();
  });
}
