# Arquitectura técnica propuesta

## Decisión inicial
Monorepo privado con Flutter/Dart (Android primero), Riverpod, GoRouter y paquetes compartidos; React/Vite/TypeScript para admin, Tailwind/shadcn/ui, TanStack Query. Supabase local sobre Docker (Postgres/PostGIS, Auth, Realtime, Storage). Evitar microservicios y backend duplicado en fase demo; encapsular comandos críticos en RPC transaccionales. Edge Functions o servicio propio solo si existe necesidad clara (integración, secretos o tareas externas). Supabase Cloud/hosting definitivo no aprobado.

```text
pinartrip/
  AGENTS.md
  README.md
  docs/
  apps/
    passenger/          # Flutter
    driver/             # Flutter
    admin/              # React/Vite/TS
  packages/
    pinartrip_domain/   # DTOs y tipos; no autoridad financiera
    pinartrip_data/     # repositorios, cliente API, adapters
    pinartrip_ui/       # componentes y tema Flutter
  supabase/
    config.toml
    migrations/
    seed.sql
    tests/
  scripts/
  .env.example
```

Usar gestor de paquetes Node consistente y lockfile; Flutter packages con dependencias locales o workspace compatible con SDK comprobado. No forzar Melos ni tooling monorepo complejo. IDs de app provisionales `app.pinartrip.passenger` y `app.pinartrip.driver`, revisar propiedad antes de publicar. UI en español, código/contratos en inglés.

## Capas
Feature-first: presentación + controladores/estado, dominio y repositorios/adaptadores. Centralizar diseño y modelos compartidos sin compartir permisos entre apps. React usa rutas privadas, query cache y componentes reutilizables. Servidor valida todo; cliente solo formatea y puede anticipar una estimación no autoritativa. PostGIS para zonas y proximidad. RLS en todas las tablas expuestas, proyecciones de datos mínimos y RPC seguras. Realtime por canales privados/proyecciones autorizadas con refetch de snapshot al reconectar; no usar eventos realtime como única fuente de verdad. Job servidor o expiración perezosa más proceso periódico para solicitudes; no depender del temporizador de UI.

## Mapas y conectividad
`MapProvider`, `RoutingProvider`, `GeocodingProvider`, `LocationProvider`, `NotificationProvider` y `ContactLauncher` con implementaciones demo y reales intercambiables. Flutter `flutter_map` y web adaptador Leaflet/MapLibre según compatibilidad. OpenStreetMap como fuente potencial de datos, no promesa de servicio gratuito ilimitado. Validar licencia, atribución, límites y cobertura de tiles, rutas y geocodificación; no descargar masivamente ni asumir disponibilidad en Cuba. Adaptador demo con fixture de recorrido y mapa etiquetados; para rutas reales elegir proveedor autorizado y validar condiciones. Nunca presentar línea recta como distancia vial real. Simulador de GPS permite reproducir ruta de demo; ubicación real disponible con permisos. Guardar datos de viaje confirmados en caché local, cola limitada e idempotencia, no procesar dinero offline.

## Entornos
Local aislado, testing/staging y producción separados. Demo usa cuentas ficticias y autenticación real del backend con credenciales locales de prueba (sin SMS real), flags de demo inaccesibles en producción. Variables por entorno, sin service_role en clientes, sin secretos versionados. Android emulator usa host accesible (p. ej. 10.0.2.2 cuando corresponda); teléfonos físicos en red privada acceden a IP del host configurada, con firewall y conectividad verificada. No exponer Supabase local a internet; remoto requiere despliegue seguro separado, TLS y aprobación. Configuraciones cleartext solo si indispensables y restringidas a debug.

## Validación Cuba
Antes de elegir producción, comprobar desde red cubana: acceso y latencia a backend, tiles, rutas, autenticación, notificaciones de fondo, almacenamiento, distribución Android y términos/eligibilidad comercial. Dispositivos reales y testers disponibles según desarrollador. No implementar evasión de restricciones. Medir consumo de datos, batería, cortes de conexión y recuperación. Evaluar hosting y pagos de infraestructura en divisa frente a ingresos CUP.

## Fuentes técnicas oficiales (consultadas 18/12/2026)
- https://supabase.com/docs/guides/local-development
- https://supabase.com/docs/guides/local-development/cli-workflows
- https://supabase.com/docs/guides/getting-started/the-supabase-way-to-build
- https://react.dev/learn/build-a-react-app-from-scratch
- https://docs.flutter.dev/app-architecture/guide
- https://docs.flutter.dev/app-architecture/design-patterns/offline-first
- https://developers.openai.com/cookbook/examples/codex/iterating-development-workflows
Verificar APIs/versiones concretas con Context7 y documentación oficial durante implementación. Estas referencias no verifican disponibilidad de proveedores en Cuba.
