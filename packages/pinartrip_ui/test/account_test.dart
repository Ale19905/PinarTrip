import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinartrip_data/accounts.dart' as data;
import 'package:pinartrip_ui/account.dart';

class DriverAccounts extends Fake implements data.Accounts {
  String status = 'pending';

  @override
  String get user => 'driver-demo';

  @override
  Stream<String?> get changes => const Stream.empty();

  @override
  Future<data.Account> load(String uid, bool driver) async => (
    profile: <String, dynamic>{'phone': '+5350000004'},
    status: status,
    vehicles: <data.Row>[
      {
        'make': 'Demo',
        'model': 'A',
        'plate': 'TEST',
        'color': 'Azul',
        'capacity': 4,
        'status': status,
      },
    ],
    categories: <data.Row>[],
    documents: <data.Row>[],
  );
}

void main() {
  testWidgets(
    'Actualizar datos refleja ambas aprobaciones sin cambiar de sesión',
    (tester) async {
      final accounts = DriverAccounts();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AccountPanel(accounts: accounts, driver: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Pendiente de aprobación'), findsNWidgets(2));

      accounts.status = 'approved';
      final refresh = find.text('Actualizar datos');
      await tester.ensureVisible(refresh);
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Aprobado'), findsOneWidget);
      expect(find.text('Azul · 4 plazas · Aprobado'), findsOneWidget);
    },
  );

  testWidgets('rechaza teléfono y contraseña inválidos antes de enviar', (
    tester,
  ) async {
    var sent = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccountForm(
            title: 'Entrar',
            fields: const {'phone': 'Teléfono', 'password': 'Contraseña'},
            submit: (_) async {
              sent = true;
            },
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, '+54 50000001');
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.textContaining('8 dígitos'), findsOneWidget);
    expect(sent, isFalse);
    await tester.enterText(find.byType(TextFormField).first, '+53 50000001');
    await tester.enterText(find.byType(TextFormField).last, 'ejemplo');
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(sent, isTrue);
  });

  testWidgets('categoría de vehículo propone capacidad y normaliza matrícula', (
    tester,
  ) async {
    Map<String, dynamic>? sent;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccountForm(
            title: 'Guardar',
            fields: const {'plate': 'Matrícula', 'capacity': 'Plazas'},
            categories: const [
              {'id': 'demo', 'label': 'Auto', 'capacity': 4},
            ],
            submit: (fields) async {
              sent = fields;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auto').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'abc123');
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(sent, {'category_id': 'demo', 'plate': 'ABC123', 'capacity': 4});
  });
}
