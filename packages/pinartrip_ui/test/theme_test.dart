import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinartrip_ui/pinartrip_ui.dart';

void main() {
  for (final mode in Brightness.values) {
    testWidgets('pantalla pequeña en $mode', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 480));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: tripTheme(mode),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: const Welcome(
              role: 'Conductor',
              icon: Icons.drive_eta,
              status: 'Sin conexión',
              retry: null,
            ),
          ),
        ),
      );
      expect(find.text('Sin conexión'), findsOneWidget);
    });
  }
}
