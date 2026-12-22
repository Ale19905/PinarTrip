import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinartrip_data/pinartrip_data.dart';
import 'package:pinartrip_ui/pinartrip_ui.dart';
import 'package:pinartrip_ui/account.dart';
import 'package:pinartrip_data/accounts.dart';

final accountsProvider = FutureProvider((ref) => Accounts.open());

final healthProvider = FutureProvider<void>(
  (ref) => HealthRepository().check(),
);

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthProvider);
    return Welcome(
      body: ref
          .watch(accountsProvider)
          .when(
            loading: () => const LinearProgressIndicator(),
            error: (_, stack) => TextButton(
              onPressed: () => ref.invalidate(accountsProvider),
              child: const Text('Revisar acceso local'),
            ),
            data: (accounts) => AccountPanel(accounts: accounts, driver: false),
          ),
      role: 'Pasajero',
      icon: Icons.person_pin_circle_outlined,
      status: health.when(
        skipLoadingOnRefresh: false,
        loading: () => 'Comprobando conexión…',
        data: (_) => 'Última comprobación correcta',
        error: (error, stack) => error is FormatException
            ? 'Revisa la configuración local'
            : 'Sin conexión con Supabase',
      ),
      retry: health.isLoading ? null : () => ref.invalidate(healthProvider),
    );
  }
}
