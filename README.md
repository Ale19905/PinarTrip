# PinarTrip

Prototipo local para Pinar del Río. La fase 1 incorpora cuentas, vehículos y administración local con Supabase Auth. Consulta el [estado y las validaciones](docs/16-development-status.md) antes de continuar.

## Preparación local

Usa Flutter 3.47.5 con Dart 3.13.4, Android SDK 36, JDK 17, Node 22.13.1, npm 10 y Docker con contenedores Linux. En PowerShell, desde la raíz, instala dependencias y crea los archivos locales una sola vez. Conserva cualquier configuración previa.

```powershell
npm.cmd ci --legacy-peer-deps
foreach ($dir in 'packages/pinartrip_domain','packages/pinartrip_data','packages/pinartrip_ui','apps/passenger','apps/driver') {
  Push-Location $dir
  flutter pub get
  Pop-Location
}
if (!(Test-Path .env)) { Copy-Item .env.example .env }
if (!(Test-Path apps/admin/.env.local)) { Copy-Item apps/admin/.env.example apps/admin/.env.local }
```

## Backend

Con Docker activo, ejecuta desde la raíz. En una base nueva se aplican migraciones y seed.

En este equipo Docker Desktop publicó los puertos TCP 54321–54324 y 54327 en todas las interfaces. El desarrollador acepta temporalmente la exposición en la red local para datos ficticios. No expongas la demo a Internet. Queda pendiente revisar el aislamiento antes de usar datos reales o desplegar. El teléfono puede acceder por USB sin abrir puertos en la red local.

En Windows, los comandos `backend:*` buscan también Docker Desktop en `%LOCALAPPDATA%\Programs\DockerDesktop\resources\bin`. El ajuste solo afecta al proceso local. Si necesitas ejecutar `docker` directamente en PowerShell y no lo encuentra, usa `$env:Path += ";$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"` en esa terminal.

```powershell
npm.cmd run backend:start
# En una base de fase 0, aplica solo las migraciones pendientes y el seed.
node scripts/supabase.mjs migration up --local
node scripts/demo-seed.mjs
npm.cmd run backend:test
```

Si aparece `ECONNREFUSED 127.0.0.1:54322`, revisa primero el resultado de `backend:start`. Ese puerto corresponde al PostgreSQL del contenedor. No necesitas cambiar el puerto de un PostgreSQL instalado en Windows.

Copia únicamente la clave **Publishable** local (`sb_publishable_…`) que muestra la CLI a `SUPABASE_PUBLISHABLE_KEY` en `.env` y `VITE_SUPABASE_PUBLISHABLE_KEY` en `apps/admin/.env.local`. Nunca uses claves secretas o de servicio. Reinicia los clientes al cambiar la configuración. Para detener el backend usa `npm.cmd run backend:stop`.

## Cuentas locales de la fase 1

Contraseña ficticia común `PinarDemo!26`. Pasajeros `50000001` y `50000002`. Conductores `50000003` (aprobado), `50000004` (pendiente) y `50000005` (suspendido). Administración `admin@example.com`. El seed conserva cambios posteriores. Usa exclusivamente datos ficticios. Los teléfonos se convierten en correos sintéticos sin verificación por SMS.

Tras configurar la clave local, `node scripts/test-auth.mjs` prueba Auth y PostgREST. Cada ejecución registra dos cuentas ficticias adicionales que se conservan. Consulta la [guía de comprobación](docs/16-development-status.md).

## Clientes

**Teléfono USB**. Configura `SUPABASE_URL=http://127.0.0.1:54321` en el archivo `.env` de la raíz. Con un solo teléfono autorizado, ejecuta desde la raíz al conectar o reconectar el cable y tras reiniciar ADB.

```powershell
npm.cmd run android:usb
```

Con Supabase activo y el reenvío USB verificado, abre la app instalada desde su icono. Puedes repetir las pruebas sin ejecutar `flutter run` mientras la versión instalada esté al día. **Comprobar conexión** verifica el servidor y **Actualizar datos** vuelve a consultar el perfil. El panel web solo hace falta para las acciones administrativas.

Para instalar cambios de código o de `.env`, ejecuta el comando completo de abajo en cada app afectada. Los cambios aplicados únicamente con recarga o reinicio en caliente se pierden al cerrar el proceso.

Cada comando parte de la raíz en una terminal independiente. Si hay varios destinos añade `-d ID` a `flutter run` según `flutter devices`. El emulador usa `http://10.0.2.2:54321` sin reenvío USB. El HTTP local se habilita solo en debug.

```powershell
# Pasajero
Set-Location apps/passenger
flutter run --dart-define-from-file=../../.env
```

```powershell
# Conductor
Set-Location apps/driver
flutter run --dart-define-from-file=../../.env
```

```powershell
# Administración
npm.cmd run dev -w admin
```

Abre la URL local que imprime Vite. Las tres pantallas permiten pulsar **Comprobar conexión**. Comprueba que muestran el éxito de la última consulta a `/rest/v1/`, que detectan el fallo al detener Supabase y que se recuperan al iniciarlo y reintentar. Sin clave pública se muestra un aviso de configuración.

## Validación

Desde la raíz con las dependencias instaladas, ejecuta `npm.cmd run check:flutter` y luego `npm.cmd run lint -w admin`, `npm.cmd run typecheck -w admin`, `npm.cmd test -w admin` y `npm.cmd run build -w admin`. Para validar el empaquetado local ejecuta `flutter build apk --debug --no-pub` en cada app Flutter. Los artefactos quedan fuera de Git.

## Documentos
- 00: visión, alcance y metas.
- 01–04: reglas y aplicaciones.
- 05–07: estados, dinero y modelo de datos.
- 08–11: arquitectura, diseño, contratos y seguridad.
- 12–14: roadmap, pruebas y demostración.
- 15: decisiones aprobadas, propuestas y pendientes.
- 16: avance, validaciones y bloqueos.

La documentación define un diseño inicial revisable. Los valores de prueba no equivalen a tarifas de mercado. Antes de un piloto comercial se deben resolver licencias, fiscalidad, tratamiento de datos, seguros y disponibilidad técnica en Cuba.
