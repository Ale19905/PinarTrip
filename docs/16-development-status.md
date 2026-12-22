# Estado del desarrollo · 22 de diciembre de 2026

## Fase 1 · Autenticación y modelo inicial

Implementación local del 22 de diciembre de 2026. La petición del desarrollador adelanta las aprobaciones básicas a esta fase. Solo datos ficticios. No se inició la fase 2.

### Acceso y comprobación manual

Sigue el [README](../README.md) para preparar .env y apps/admin/.env.local. Desde la raíz ejecuta `npm.cmd run backend:start`, `node scripts/supabase.mjs migration up --local` y `node scripts/demo-seed.mjs`. No hace falta borrar la base. Para USB usa `npm.cmd run android:usb`. Inicia cada app Flutter desde su carpeta con `flutter run --dart-define-from-file=../../.env` y el panel desde la raíz con `npm.cmd run dev -w admin`.

Contraseña de prueba compartida `PinarDemo!26`. Los estados de la tabla son los del primer seed.

| Cliente | Identificador | Comprobación |
| --- | --- | --- |
| Pasajero | 50000001, 50000002 | Cambiar nombre, reabrir la app, cerrar sesión y comprobar separación de perfiles |
| Conductor | 50000003 | Aprobado con automóvil |
| Conductor | 50000004 | Pendiente con miniván |
| Conductor | 50000005 | Suspendido con triciclo |
| Administración | admin@example.com | Revisar pasajeros y conductores, cambiar estados y gestionar categorías |

1. Registra un pasajero y un conductor con teléfonos ficticios distintos. Prueba también un número incompleto y una contraseña incorrecta.
2. En conductor elige categoría, comprueba la capacidad sugerida, registra un vehículo y revisa los adjuntos ficticios. La cuenta y el vehículo nacen pendientes.
3. En el panel aprueba por separado al conductor y al vehículo. Pulsa **Actualizar datos** en Android. Repite con rechazo y suspensión del conductor. La suspensión de conductor es distinta del estado general de acceso de la cuenta. No existen funciones operativas en esta fase.
4. Desactiva una categoría, actualiza el perfil y verifica que ya no se ofrece para altas. Reactívala. Prueba el correo sintético de un pasajero en el panel y verifica que se deniega el acceso.
5. Cierra y vuelve a abrir cada cliente antes y después de salir. Comprueba también **Comprobar conexión** y el reintento de la fase 0.

### Implementación

- `20261222000000_accounts.sql` incorpora perfiles vinculados a Auth, roles, pasajeros, conductores, categorías, vehículos, documentos y auditoría de decisiones. `20261222000100_profile_relationships.sql` añade las relaciones directas para PostgREST. RLS, privilegios de columna, marcas temporales y validación en PostgreSQL. La función review_account comprueba al administrador activo, bloquea el registro y audita cambios efectivos. Los clientes no asignan roles ni estados.
- Supabase Auth local con contraseña. El identificador móvil admite ocho dígitos con prefijo +53 opcional y se traduce a `53XXXXXXXX@mobile.example.com`. No verifica posesión ni envía SMS. Un teléfono corresponde a una cuenta y un rol en esta demo. El correo de acceso queda fijo. El registro acepta únicamente los dos tipos móviles. El administrador se aprovisiona desde el seed con metadatos internos. No hay claves privilegiadas en los clientes.
- supabase_flutter 2.18.6 y supabase-js 2.121.0 gestionan almacenamiento local de sesión, renovación y salida. La ruta única de cada aplicación protege su contenido con sesión y consulta del rol. Perfil editable en nombre y apellidos. El panel admite alta, edición de nombre y capacidad y activación de categorías. Capacidades del seed orientativas.
- Adjuntos privados de texto generados en PostgreSQL para representar foto, identidad, licencia, permiso, registro y foto del vehículo. Solo titular y administrador pueden consultarlos. No se suben imágenes ni documentos reales. La captura, revisión documental completa y vencimientos siguen pendientes para P1.
- Exposición de puertos Docker en LAN aceptada temporalmente por el desarrollador. No se cambiaron firewall, red ni reglas compartidas. Revisar aislamiento antes de datos reales o despliegue. Credenciales de demo conocidas, sin MFA, confirmación ni recuperación para producción. No conectar esta configuración a Internet.

### Validación local

- `npm.cmd run backend:test` pasó 28 comprobaciones pgTAP, incluidas pruebas positivas y negativas de permisos, expedientes, vehículos, categorías, suspensión, auditoría y reintentos. Las mutaciones de prueba se revierten.
- `node scripts/test-migrations.mjs` verificó las tres migraciones en una base temporal vacía con definiciones locales de Auth, seed doble, seis cuentas, tres vehículos y pruebas de cuentas. El script retira solo la base que crea. No se reinició la base de desarrollo.
- `node scripts/test-auth.mjs` pasó ocho casos contra Auth y PostgREST con clave publicable. Incluye los seis accesos, restauración mediante almacenamiento compartido de prueba, salida, consulta anidada administrativa y ambos registros. Deja dos cuentas sintéticas adicionales por ejecución. En desarrollo quedaron tres registros de prueba tras las dos ejecuciones.
- `npm.cmd run check:flutter` pasó formato, análisis y ocho pruebas en los cinco módulos. MCP Dart sin errores de análisis. Sin apps conectadas a DTD ni dispositivo autorizado en ADB para recarga o validación interactiva.
- En admin pasaron `npm.cmd run lint -w admin`, `npm.cmd run typecheck -w admin`, `npm.cmd test -w admin` (tres casos) y `npm.cmd run build -w admin`. Vite advierte que el archivo JavaScript principal ocupa 524 kB minificado. Falta comprobar visualmente los flujos en navegador y dispositivo, la renovación tras caducidad real y la recuperación tras perder conexión.
- Android usa kotlin.incremental=false en los proyectos por las rutas entre unidades C y Z. La primera compilación falló por las cachés incrementales y una descarga de Maven. Con el ajuste local, `flutter build apk --debug --no-pub --dart-define-from-file=../../.env` generó los dos APK sin publicarlos.

### Estado de aceptación

Fase 1 implementada con 47 pruebas automatizadas correctas en la validación inicial y las tres compilaciones locales verificadas. Tras la corrección se ejecutaron siete pruebas de la interfaz compartida y ambas apps, incluida una regresión nueva. Todas pasaron. No se repitió la suite completa. Sin defectos bloqueantes conocidos. No avanzar a la fase 2 sin autorización.

### Corrección posterior a la prueba manual

El administrador pudo aprobar al conductor y al vehículo. Con la sesión abierta, **Actualizar datos** iniciaba la consulta pero devolvía un Future desde el callback de setState. En debug Flutter interrumpía la reconstrucción hasta que otra acción, como **Comprobar conexión**, la provocaba. El perfil compartido ahora inicia la consulta fuera del callback y actualiza su referencia de forma síncrona. Una prueba de widget con respuestas simuladas reprodujo la excepción antes del cambio y verificó después ambas aprobaciones con una sola pulsación. El desarrollador confirmó en el teléfono que el caso quedó resuelto con la sesión abierta.

Como comprobaciones adicionales quedan la renovación tras caducidad real, la recuperación al desconectar y reconectar USB y la persistencia tras cerrar por completo las apps y reiniciar el backend local.

## Historial de la fase 0

### Actualización del 22 de diciembre

El usuario confirmó «Última comprobación correcta» en pasajero, conductor y administración con Supabase local. Se cumplen los criterios de salida de la fase 0 del roadmap. Quedan pendientes verificar el aislamiento de los puertos y probar de forma controlada la interrupción y el reintento en los tres clientes.

## Actualización del 21 de diciembre

En una sesión posterior con el backend activo, PostgREST respondió correctamente desde Windows. El kernel debug local de pasajero contenía la clave publicable y la URL USB. Faltaba el reenvío ADB de 54321. Se restauró y se verificó con `npm.cmd run android:usb`, que puede repetirse tras reconectar el cable. La pantalla estaba en reposo y la petición HTTP de diagnóstico desde la consola Android no devolvió una línea de estado. Queda pendiente confirmar el resultado visible en el teléfono. MCP Dart no disponible en esta sesión.

Docker Desktop por usuario estaba fuera del PATH. Los comandos npm de backend ahora añaden su carpeta solo al proceso de la CLI. Docker 29.10.2 y Compose 5.8.1 verificados. El servicio PostgreSQL 18 de Windows se conserva independiente.

Pasaron dos ejecuciones de `npm.cmd run backend:start` y `npm.cmd run backend:test` con dos pruebas pgTAP cada una. PostgreSQL 17.11, PostGIS 3.3.7 y respuesta OpenAPI de PostgREST verificados. ADB detectó un teléfono autorizado y confirmó la redirección USB de 54321. Se configuraron los archivos locales ignorados para USB y la clave publicable. Falta validar las tres interfaces contra la API y el reintento en dispositivo.

Docker publicó 54321–54324 y 54327 en todas las interfaces incluso al probar una red con enlace predeterminado a 127.0.0.1. Se detuvo Supabase con respaldo. Antes de reiniciarlo, aislar el equipo o verificar el bloqueo de entrada externa según el README. No se modificó el firewall.

## Fase 0 · Infraestructura y configuración

Fase 0 completada. Para retomar, leer AGENTS.md, los documentos 00, 08, 12, 13 y 15, este registro y la [guía de ejecución](../README.md).

## Implementación y decisiones

- Repositorio Git local independiente en PinarTrip, rama main. El repositorio padre queda fuera del proyecto. Se conserva ignorada en .sandbox-git-init la inicialización vacía que creó la cuenta aislada. Sin cambios de Git globales.
- apps/passenger y apps/driver son proyectos Android separados con los identificadores provisionales app.pinartrip.passenger y app.pinartrip.driver. Cada uno tiene la ruta de inicio, estado de conexión y presentación por funcionalidad.
- packages/pinartrip_domain valida la configuración local, pinartrip_data consulta PostgREST y pinartrip_ui comparte Material 3, temas del sistema y presentación. Dependencias por ruta con lockfiles. Textos e identidad provisionales según 09.
- apps/admin usa un workspace npm, TypeScript estricto, Vite, React, Tailwind y TanStack Query. Configuración manual de shadcn/ui con Card local adaptada. Sin generador de componentes instalado.
- Solo se admite desarrollo local. Los clientes solicitan GET /rest/v1/ con la clave publicable, validan la estructura de la respuesta y permiten reintentar. La prueba requiere que PostgREST publique su descripción OpenAPI. No valida permisos futuros ni operaciones comerciales.
- supabase contiene una migración que habilita PostGIS en extensions, un seed sin datos y pruebas pgTAP. Sin tablas de negocio, usuarios de prueba ni cambios de autenticación.

## Entorno y versiones

Windows x64, Git 2.47.1.windows.2, Flutter estable 3.47.5, Dart 3.13.4, Android SDK 36.0.0, JDK 17, flutter_riverpod 2.6.1, go_router 18.2.1, flutter_lints 6.0.0. Flutter doctor advierte de otro Dart en PATH de la misma versión. Node 22.13.1 y npm 10.9.2.

El lockfile de npm fija React y React DOM 19.3.1, Vite 7.3.8, TypeScript 5.9.3, Tailwind 4.3.5, TanStack Query 5.108.9, Vitest 4.1.12 y Supabase CLI 2.122.1. La CLI generó config.toml con PostgreSQL 17 y API en el puerto 54321. La versión de PostGIS queda por verificar.

## Validación inicial del 19 de diciembre

- flutter doctor, flutter devices y flutter emulators detectaron la cadena Android, Windows y Edge. Sin emuladores ni dispositivos Android. No se probó instalación, arranque en dispositivo ni recarga en caliente.
- node scripts/check-flutter.mjs comprobó formato sin cambios, flutter analyze --no-pub sin incidencias y flutter test --no-pub en las cinco carpetas. Seis pruebas correctas. Cubren configuración, HTTP simulado, ambos temas en pantalla pequeña con texto ampliado e inicio con reintento en cada aplicación.
- flutter build apk --debug --no-pub generó ambos APK locales. No se publicaron.
- MCP Flutter/Dart sin errores de análisis y sin apps conectadas. Pruebas por CLI. Context7 consultado, OpenAI Docs disponible sin necesidad de uso. Skills globales debugging y code-review aplicadas.
- npm install falló en Arborist (edgesOut al resolver pares de Vitest). El segundo intento con --prefer-offline --legacy-peer-deps funcionó. npm ls --all no mostró pares inválidos ni dependencias obligatorias ausentes. Mantener --legacy-peer-deps con npm ci para reproducir la resolución. npm advierte que ESLint 9.39.5 ya no recibe soporte. Queda pendiente evaluar su actualización.
- En admin pasaron lint, typecheck, tres pruebas Vitest y build. Vite respondió HTTP 200 por loopback para la página, los módulos principal y de inicio y el CSS. Se comprobó el renderizado por servidor en Vitest. Falta inspección interactiva en navegador.
- supabase init finalizó. supabase start falló con DockerLifecycleInspectError porque no se encontró Docker ni Podman. Docker Compose tampoco está disponible. Faltan ejecución de la migración, verificación de PostgreSQL y PostGIS, pgTAP y conexión real desde las tres aplicaciones. Las pruebas simuladas no cubren estos pasos.
- Revisión de los archivos nuevos, manifiestos, controles de configuración, tratamiento de fallos, pruebas y exclusiones de Git. Sin defectos funcionales confirmados en los flujos probados. Todo el árbol es nuevo para Git, por lo que se revisaron también los archivos sin seguimiento.

## Cómo continuar

Seguir la preparación del README desde la raíz y ejecutar en terminales separadas.

| Componente | Directorio | Comando |
| --- | --- | --- |
| Supabase | raíz | `npm.cmd run backend:start` |
| Pruebas de base de datos | raíz | `npm.cmd run backend:test` |
| Administración | raíz | `npm.cmd run dev -w admin` |
| Pasajero | apps/passenger | `flutter run --dart-define-from-file=../../.env` |
| Conductor | apps/driver | `flutter run --dart-define-from-file=../../.env` |

Tras aislar los puertos, comprobar el ciclo de conexión, interrupción y reintento en las tres pantallas. Registrar resultados aquí.
