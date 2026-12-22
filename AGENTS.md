# PinarTrip — instrucciones del repositorio

## Propósito
Construir un prototipo funcional de intermediación de transporte en Pinar del Río, Cuba. No es un producto habilitado para operación comercial. UI en español, moneda CUP, Android primero, dos apps Flutter, administración React. No replicar código, marcas ni recursos propietarios de La Nave.

## Fuente de verdad
Leer `docs/00-project-master.md`, `docs/15-decisions.md` y los documentos específicos de la tarea. `docs/12-development-roadmap.md` determina el orden y `docs/13-testing.md` los criterios. Si hay contradicciones, detener la decisión afectada, documentarla y pedir aclaración; no inventar reglas comerciales. Las hipótesis de demo no son precios reales. Las funcionalidades futuras no deben implementarse sin autorización.

## Trabajo por tarea
- Inspeccionar el repositorio y los cambios existentes antes de modificar; no sobrescribir trabajo ajeno. Mantener diffs pequeños y verticales.
- Consultar Context7 para APIs y dependencias, MCP Flutter/Dart para diagnóstico, ejecución y pruebas cuando estén disponibles, OpenAI Docs para dudas sobre Codex. Usar las skills instaladas de code review y debugging en sus tareas correspondientes. Si alguna herramienta no está disponible, registrar limitación y continuar con herramientas locales/documentación oficial; no reinstalar ni modificar configuración global sin permiso.
- Para cada tarea: identificar requisitos y criterios, implementar solo lo solicitado, probar, revisar diff, informar comandos, resultados y limitaciones; actualizar decisiones/documentación cuando corresponda. No afirmar que pruebas no ejecutadas pasaron.
- No instalar servicios de pago, publicar APK, crear cuentas remotas, desplegar, hacer push ni exponer puertos públicamente sin autorización. No usar credenciales reales ni información personal en seeds. No ejecutar resets destructivos contra entornos no locales.

## Invariantes
- Backend autoritativo para tarifas, ofertas, asignación, estados, saldo y comisiones. Clientes no pueden escribir estados financieros directamente. RLS y autorización explícita en todas las superficies expuestas; nunca distribuir service_role. Operaciones críticas atómicas, idempotentes y con control de concurrencia.
- Precios, límites, comisiones, radios y saldo demo configurables, versionados; congelar precio y comisión acordados. Montos exactos: enteros de centavos CUP, porcentajes en puntos básicos; nunca float para dinero. Fechas UTC, presentación America/Havana.
- Solo una asignación activa por pasajero/conductor. Ofertas paralelas permitidas antes de asignación; invalidar las incompatibles atómicamente. Un viaje, una comisión definitiva.
- GPS preciso y teléfonos solo para participantes autorizados tras confirmar; no exponer documentos de identidad ni ubicaciones privadas en canales públicos. No botón de emergencia. No simular facturas fiscales ni transferencias reales.
- UI debe mostrar carga, vacío, errores, permisos denegados, conexión perdida y datos obsoletos. Mantener viaje confirmado accesible offline, pero no afirmar éxito de comandos que el servidor no confirmó.
- Separar adaptadores de mapas/rutas, GPS, notificaciones, autenticación externa. Modo demo explícito y separado del entorno real. No usar tiles públicos de OSM como infraestructura de producción ni descargarlos masivamente sin permiso.

## Calidad
Flutter: arquitectura por funcionalidades, repositorios y Riverpod; `dart format`, `flutter analyze`, `flutter test` en apps y paquetes aplicables. Web: TypeScript estricto, lint, typecheck, Vitest y build. DB: migraciones reproducibles, seeds y pruebas de RLS, dinero, estados, carreras e idempotencia. Fijar versiones compatibles tras comprobar SDK instalado; no inventar números de versión. No añadir dependencias sin motivo.
