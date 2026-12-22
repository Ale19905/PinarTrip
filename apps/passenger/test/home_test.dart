import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:passenger/main.dart';
import 'package:passenger/features/home/home_page.dart';

void main() {
  testWidgets('inicio y reintento de Pasajero', (tester) async {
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
    expect(find.text('Pasajero'), findsOneWidget);
    expect(find.text('Sin conexión con Supabase'), findsOneWidget);
    await tester.tap(find.text('Comprobar conexión'));
    await tester.pumpAndSettle();
    expect(find.text('Última comprobación correcta'), findsOneWidget);
  });
}
