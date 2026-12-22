# PinarTrip

Prototipo local para Pinar del Río. La fase 0 muestra el inicio de pasajero, conductor y administración y permite comprobar la conexión a Supabase. Consulta el [estado y las validaciones](docs/16-development-status.md) antes de continuar.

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

Con Docker activo y acceso entrante externo bloqueado, ejecuta desde la raíz. La primera ejecución descarga las imágenes y aplica la migración PostGIS en una base nueva.

En este equipo Docker Desktop publicó los puertos TCP 54321–54324 y 54327 en todas las interfaces. Antes de arrancar, comprueba que el firewall bloquea conexiones entrantes externas a esos puertos o desconecta el equipo de la red si ya tienes las imágenes. El teléfono puede acceder por USB sin abrir puertos en la red local.

En Windows, los comandos `backend:*` buscan también Docker Desktop en `%LOCALAPPDATA%\Programs\DockerDesktop\resources\bin`. El ajuste solo afecta al proceso local. Si necesitas ejecutar `docker` directamente en PowerShell y no lo encuentra, usa `$env:Path += ";$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin"` en esa terminal.

```powershell
npm.cmd run backend:start
# Espera a que el arranque termine correctamente antes de probar.
npm.cmd run backend:test
```

Si aparece `ECONNREFUSED 127.0.0.1:54322`, revisa primero el resultado de `backend:start`. Ese puerto corresponde al PostgreSQL del contenedor. No necesitas cambiar el puerto de un PostgreSQL instalado en Windows.

Copia únicamente la clave **Publishable** local (`sb_publishable_…`) que muestra la CLI a `SUPABASE_PUBLISHABLE_KEY` en `.env` y `VITE_SUPABASE_PUBLISHABLE_KEY` en `apps/admin/.env.local`. Nunca uses claves secretas o de servicio. Reinicia los clientes al cambiar la configuración. Para detener el backend usa `npm.cmd run backend:stop`.

## Clientes

**Teléfono USB**. Configura `SUPABASE_URL=http://127.0.0.1:54321` en el archivo `.env` de la raíz. Con un solo teléfono autorizado, ejecuta desde la raíz al conectar o reconectar el cable y tras reiniciar ADB.

```powershell
npm.cmd run android:usb
```

Si la app estaba abierta, pulsa **Comprobar conexión** tras recuperar el reenvío. Si cambiaste el archivo `.env` o ejecutaste solo `flutter run`, detén la app y vuelve a iniciarla con el comando completo de abajo. Las variables se incorporan al compilar.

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
