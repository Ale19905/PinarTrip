import 'package:pinartrip_domain/pinartrip_domain.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef Row = Map<String, dynamic>;
typedef Account = ({
  Row profile,
  String? status,
  List<Row> vehicles,
  List<Row> categories,
  List<Row> documents,
});

String? localPhone(String value) {
  final number = value
      .replaceAll(RegExp(r'[ -]'), '')
      .replaceFirst(RegExp(r'^\+53'), '');
  return RegExp(r'^[0-9]{8}$').hasMatch(number) ? number : null;
}

class Accounts {
  Accounts._(this._api);
  final SupabaseClient _api;

  static Future<Accounts> open() async {
    final config = LocalBackend(
      const String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'http://10.0.2.2:54321',
      ),
      const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    );
    final sdk = await Supabase.initialize(
      url: config.endpoint.origin,
      publishableKey: config.key,
      authOptions: const FlutterAuthClientOptions(detectSessionInUri: false),
      debug: false,
    );
    return Accounts._(sdk.client);
  }

  String? get user => _api.auth.currentSession?.user.id;
  Stream<String?> get changes => _api.auth.onAuthStateChange
      .map((event) => event.session?.user.id)
      .distinct();

  Future<void> authenticate(
    String phone,
    String password, {
    Row? registration,
  }) async {
    final email = '53${localPhone(phone)!}@mobile.example.com';
    if (registration == null) {
      await _api.auth.signInWithPassword(email: email, password: password);
    } else {
      final response = await _api.auth.signUp(
        email: email,
        password: password,
        data: registration,
      );
      if (response.session == null) {
        throw const FormatException(
          'Registro sin confirmar. Intenta iniciar sesión.',
        );
      }
    }
  }

  Future<void> logout() => _api.auth.signOut(scope: SignOutScope.local);

  Future<Account> load(String uid, bool driver) async {
    await _api.auth.getUser();
    final role = await _api
        .from('user_roles')
        .select('role')
        .eq('user_id', uid)
        .single();
    if (role['role'] != (driver ? 'driver' : 'passenger')) {
      throw const FormatException('Esta cuenta pertenece a otra aplicación.');
    }
    final profile = await _api.from('profiles').select().eq('id', uid).single();
    if (!profile['active']) throw const FormatException('Cuenta suspendida.');
    if (!driver) {
      return (
        profile: profile,
        status: null,
        vehicles: <Row>[],
        categories: <Row>[],
        documents: <Row>[],
      );
    }
    final info = await _api
        .from('drivers')
        .select('status')
        .eq('profile_id', uid)
        .single();
    return (
      profile: profile,
      status: info['status'] as String,
      vehicles: await _api
          .from('vehicles')
          .select()
          .eq('driver_id', uid)
          .order('created_at'),
      categories: await _api
          .from('vehicle_categories')
          .select()
          .eq('active', true)
          .order('label'),
      documents: await _api
          .from('driver_documents')
          .select('file_name')
          .eq('driver_id', uid),
    );
  }

  Future<void> rename(Row fields) async {
    await _api
        .from('profiles')
        .update(fields)
        .eq('id', user!)
        .select('id')
        .single();
  }

  Future<void> registerVehicle(Row fields) async {
    await _api.from('vehicles').insert(fields).select('id').single();
  }

  static String message(Object error) {
    if (error is FormatException &&
        error.message.startsWith(
          RegExp('Esta cuenta|Cuenta suspendida|Registro sin'),
        )) {
      return error.message;
    }
    if (error is AuthRetryableFetchException) {
      return 'Sin conexión. Vuelve a intentarlo.';
    }
    if (error is AuthException) {
      return error.statusCode == '429'
          ? 'Demasiados intentos. Espera unos minutos.'
          : 'Revisa tus datos o inicia sesión de nuevo.';
    }
    if (error is PostgrestException && error.code == '23505') {
      return 'Matrícula ya registrada.';
    }
    return 'No se pudo confirmar. Revisa la conexión y actualiza los datos.';
  }
}
