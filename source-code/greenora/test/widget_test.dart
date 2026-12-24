import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/app.dart';

void main() {
  testWidgets('GreenoraApp renders initial shell', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GreenoraApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Greenora'), findsOneWidget);
  });
}
