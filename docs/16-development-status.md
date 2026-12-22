# Estado del desarrollo · 22 de diciembre de 2026

## Actualización del 22 de diciembre

El usuario confirmó «Última comprobación correcta» en pasajero, conductor y administración con Supabase local. Se cumplen los criterios de salida de la fase 0 del roadmap. Quedan pendientes verificar el aislamiento de los puertos y probar de forma controlada la interrupción y el reintento en los tres clientes.

## Actualización del 21 de diciembre

En una sesión posterior con el backend activo, PostgREST respondió correctamente desde Windows. El kernel debug local de pasajero contenía la clave publicable y la URL USB. Faltaba el reenvío ADB de 54321. Se restauró y se verificó con `npm.cmd run android:usb`, que puede repetirse tras reconectar el cable. La pantalla estaba en reposo y la petición HTTP de diagnóstico desde la consola Android no devolvió una línea de estado. Queda pendiente confirmar el resultado visible en el teléfono. MCP Dart no disponible en esta sesión.

Docker Desktop por usuario estaba fuera del PATH. Los comandos npm de backend ahora añaden su carpeta solo al proceso de la CLI. Docker 29.10.2 y Compose 5.8.1 verificados. El servicio PostgreSQL 18 de Windows se conserva independiente.

Pasaron dos ejecuciones de `npm.cmd run backend:start` y `npm.cmd run backend:test` con dos pruebas pgTAP cada una. PostgreSQL 17.11, PostGIS 3.3.7 y respuesta OpenAPI de PostgREST verificados. ADB detectó un teléfono autorizado y confirmó la redirección USB de 54321. Se configuraron los archivos locales ignorados para USB y la clave publicable. Falta validar las tres interfaces contra la API y el reintento en dispositivo.

Docker publicó 54321–54324 y 54327 en todas las interfaces incluso al probar una red con enlace predeterminado a 127.0.0.1. Se detuvo Supabase con respaldo. Antes de reiniciarlo, aislar el equipo o verificar el bloqueo de entrada externa según el README. No se modificó el firewall.

## Fase 0 · Infraestructura y configuración

Fase 0 completada. No se ha iniciado la fase 1. Para retomar, leer AGENTS.md, los documentos 00, 08, 12, 13 y 15, este registro y la [guía de ejecución](../README.md).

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

Tras aislar los puertos, comprobar el ciclo de conexión, interrupción y reintento en las tres pantallas. Registrar resultados aquí antes de solicitar autorización para la fase 1.
