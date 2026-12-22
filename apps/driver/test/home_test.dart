import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:driver/main.dart';
import 'package:driver/features/home/home_page.dart';

void main() {
  testWidgets('inicio y reintento de Conductor', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          healthProvider.overrideWith((ref) async {
            if (++attempts == 1) throw Exception();
          }),
        ],
        child: const TripApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Conductor'), findsOneWidget);
    expect(find.text('Sin conexión con Supabase'), findsOneWidget);
    await tester.tap(find.text('Comprobar conexión'));
    await tester.pumpAndSettle();
    expect(find.text('Última comprobación correcta'), findsOneWidget);
  });
}
