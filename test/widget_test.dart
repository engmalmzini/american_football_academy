import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:american_football_academy/app.dart';

void main() {
  testWidgets('Gridiron Academy smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GridironApp(),
      ),
    );

    expect(find.byType(GridironApp), findsOneWidget);
  });
}
