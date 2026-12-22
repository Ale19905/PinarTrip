import 'package:flutter/material.dart';
import 'package:pinartrip_data/accounts.dart' hide Row;

const files = {
  'identity.txt': 'Carné de identidad',
  'photo.txt': 'Foto personal',
  'license.txt': 'Licencia',
  'permit.txt': 'Permiso de transporte',
  'registration.txt': 'Registro del vehículo',
  'vehicle_photo.txt': 'Foto del vehículo',
};

const labels = {
  'approved': 'Aprobado',
  'pending': 'Pendiente de aprobación',
  'suspended': 'Suspendido',
  'rejected': 'Rechazado',
};

class AccountPanel extends StatefulWidget {
  const AccountPanel({super.key, required this.accounts, required this.driver});
  final Accounts accounts;
  final bool driver;
  @override
  State<AccountPanel> createState() => _AccountPanelState();
}

class _AccountPanelState extends State<AccountPanel> {
  late final sessions = widget.accounts.changes;
  bool register = false;
  @override
  Widget build(BuildContext context) => StreamBuilder<String?>(
    stream: sessions,
    initialData: widget.accounts.user,
    builder: (context, state) {
      final uid = state.data;
      if (uid != null && uid == widget.accounts.user) {
        return Profile(key: ValueKey(uid), panel: widget, uid: uid);
      }
      return Column(
        children: [
          const SizedBox(height: 18),
          const Text('Demo sin SMS · Solo datos ficticios'),
          if (state.hasError)
            const Text('Sesión interrumpida. Vuelve a entrar.'),
          AccountForm(
            key: ValueKey(register),
            title: register ? 'Crear cuenta' : 'Iniciar sesión',
            fields: {
              if (register) ...names,
              'phone': 'Teléfono cubano (+53)',
              'password': 'Contraseña',
            },
            submit: (fields) async {
              await widget.accounts.authenticate(
                fields.remove('phone'),
                fields.remove('password'),
                registration: register
                    ? {
                        ...fields,
                        'kind': widget.driver ? 'driver' : 'passenger',
                      }
                    : null,
              );
              if (mounted) setState(() => register = false);
            },
          ),
          TextButton(
            onPressed: () => setState(() => register = !register),
            child: Text(register ? 'Ya tengo cuenta' : 'Registrarme'),
          ),
        ],
      );
    },
  );
}

const names = {'first_name': 'Nombre', 'last_name': 'Apellidos'};

class Profile extends StatefulWidget {
  const Profile({super.key, required this.panel, required this.uid});
  final AccountPanel panel;
  final String uid;
  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  Accounts get api => widget.panel.accounts;
  Future<Account> fetch() => api.load(widget.uid, widget.panel.driver);
  late Future<Account> request = fetch();

  void reload() {
    if (!mounted) return;
    final nextRequest = fetch();
    setState(() {
      request = nextRequest;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Divider(height: 36),
      FutureBuilder<Account>(
        future: request,
        builder: (context, result) {
          if (result.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          if (result.hasError) return Text(Accounts.message(result.error!));
          final a = result.requireData;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Mi perfil · ${a.profile['phone']}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (a.status != null) ...[
                Chip(label: Text(labels[a.status]!)),
                const Text(
                  'Última consulta · Pulsa Actualizar datos para revisar el estado.',
                ),
              ],
              AccountForm(
                title: 'Guardar cambios',
                fields: names,
                initial: a.profile,
                submit: (values) async {
                  await api.rename(values);
                  reload();
                },
              ),
              if (a.status != null) ...[
                const Divider(height: 32),
                Text(
                  'Mis vehículos',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (a.vehicles.isEmpty)
                  const Text('Registra tu primer vehículo.'),
                for (final v in a.vehicles)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text("${v['make']} ${v['model']} · ${v['plate']}"),
                    subtitle: Text(
                      "${v['color']} · ${v['capacity']} plazas · ${labels[v['status']]}",
                    ),
                  ),
                ExpansionTile(
                  title: Text('Archivos ficticios (${a.documents.length})'),
                  children: [
                    for (final d in a.documents)
                      Text(files[d['file_name']] ?? 'Documento'),
                  ],
                ),
                if (a.status != 'suspended')
                  if (a.categories.isEmpty)
                    const Text('No hay categorías activas.')
                  else
                    AccountForm(
                      title: 'Registrar vehículo',
                      categories: a.categories,
                      fields: const {
                        'make': 'Marca',
                        'model': 'Modelo',
                        'plate': 'Matrícula',
                        'color': 'Color',
                        'capacity': 'Capacidad',
                      },
                      submit: (values) async {
                        await api.registerVehicle(values);
                        reload();
                      },
                    ),
              ],
            ],
          );
        },
      ),
      TextButton(onPressed: reload, child: const Text('Actualizar datos')),
      OutlinedButton(
        onPressed: () async {
          try {
            await api.logout();
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No se confirmó el cierre remoto.'),
                ),
              );
            }
          }
        },
        child: const Text('Cerrar sesión'),
      ),
    ],
  );
}

class AccountForm extends StatefulWidget {
  const AccountForm({
    super.key,
    required this.title,
    required this.fields,
    required this.submit,
    this.initial = const {},
    this.categories = const [],
  });
  final String title;
  final Map<String, String> fields;
  final Map<String, dynamic> initial;
  final List<Map<String, dynamic>> categories;
  final Future<void> Function(Map<String, dynamic>) submit;
  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final form = GlobalKey<FormState>();
  final values = <String, dynamic>{};
  bool busy = false;
  String? error;
  Map<String, dynamic>? category;

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.submit({
        ...values,
        if (category != null) 'category_id': category!['id'],
      });
    } catch (e) {
      error = Accounts.message(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String? validate(String field, String raw) {
    final value = raw.trim();
    if (value.isEmpty) return 'Campo obligatorio';
    if (field == 'phone' && localPhone(value) == null) {
      return 'Escribe 8 dígitos, con o sin +53';
    }
    if (field == 'password') {
      return raw.length < 6 ? 'Usa 6 caracteres como mínimo' : null;
    }
    if (field == 'plate' && !RegExp(r'^[a-zA-Z0-9]{1,16}$').hasMatch(value)) {
      return 'Usa solo letras y números';
    }
    if (field == 'capacity' &&
        ((int.tryParse(value) ?? 0) < 1 || int.parse(value) > 32767)) {
      return 'Capacidad no válida';
    }
    return value.length > 100 ? 'Máximo 100 caracteres' : null;
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.categories.isNotEmpty)
          DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [
              for (final c in widget.categories)
                DropdownMenuItem<String>(
                  value: c['id'],
                  child: Text(c['label']),
                ),
            ],
            validator: (id) => id == null ? 'Selecciona una categoría' : null,
            onChanged: busy
                ? null
                : (id) => setState(
                    () => category = widget.categories.firstWhere(
                      (c) => c['id'] == id,
                    ),
                  ),
          ),
        for (final field in widget.fields.keys)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: TextFormField(
              key: ValueKey(
                field == 'capacity' ? (category ?? const {})['id'] : field,
              ),
              enabled: !busy,
              initialValue: field == 'capacity'
                  ? (category ?? const {})['capacity']?.toString()
                  : widget.initial[field],
              decoration: InputDecoration(
                labelText: widget.fields[field],
                border: const OutlineInputBorder(),
              ),
              obscureText: field == 'password',
              autocorrect: field != 'password',
              keyboardType: switch (field) {
                'phone' => TextInputType.phone,
                'capacity' => TextInputType.number,
                _ => TextInputType.text,
              },
              validator: (value) => validate(field, value ?? ''),
              onSaved: (value) => values[field] = switch (field) {
                'capacity' => int.parse(value!.trim()),
                'password' => value!,
                'plate' => value!.trim().toUpperCase(),
                _ => value!.trim(),
              },
            ),
          ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (busy) const LinearProgressIndicator(),
        FilledButton(onPressed: busy ? null : save, child: Text(widget.title)),
      ],
    ),
  );
}
