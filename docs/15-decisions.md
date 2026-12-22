# Registro de decisiones v0.1

## Aprobadas por el desarrollador
El usuario acepta todas las recomendaciones del cuestionario salvo modificaciones expresas. C01 se toma de la selección de interfaz: autos, motos eléctricas/combustión, triciclos eléctricos/combustión, minivanes. El segundo O16 se interpreta como O17 (skills/MCP); O16 pruebas en Cuba también confirmado. Estas decisiones orientan el prototipo, no constituyen aprobación del futuro cliente ni legal.

| ID | Decisión |
|---|---|
| A01 | PinarTrip |
| A03 | Solo español por ahora |
| A07 | Panel web React o Next.js, elección técnica delegada |
| B01 | Cobertura toda provincia de Pinar del Río |
| B02 | Fuera de provincia no por ahora; posible futuro |
| B06 | Viajes intermunicipales sí |
| B07 | GPS del dispositivo sugerido primero, edición manual sí |
| F01–F13 | Híbrido C, referencia automática, rango ±30%, mínimo, fórmula base/km/min, redondeo 10 CUP inicial, ajuste masivo, historial, comisión sobre acordado y precio congelado |
| F14/H10 | Cambio destino por acuerdo en futuro; no en demo |
| H01 | En camino automáticamente al confirmar |
| K08 | Saldo inicial demo 500 CUP, configurable |
| M06 | No botón SOS/emergencia |
| O03/O15/O16 | Experiencia PostgreSQL, dispositivos Android físicos y pruebas desde Cuba disponibles |
| O17 | Skills code review y debugging; MCP Context7, OpenAI Docs, Flutter y Dart |
| P01–P09 | Demo conectada, GPS real/simulado, ofertas ficticias, recargas demo, dashboard, APK y posibilidad de prueba remota cuando haya staging seguro |

## Delegadas/propuestas técnicas de esta especificación
- React/Vite/TypeScript, Tailwind, shadcn/ui, TanStack Query; Supabase local/Docker, PostGIS, Riverpod, GoRouter, flutter_map. Selección de paquetes/versiones se verifica al implementar. Backend cloud no elegido. La estructura, nombres de entidades/contratos, tokens de identidad provisional, roles admin, mapa web y parámetros de GPS/expansión/expiración son decisiones técnicas reversibles.
- 2→5→10 km cada 40s, GPS vigente 60s, tolerancia llegada 100m, cotización previa 5min, redondeo exacto, prioridad de zona de origen y precedencia comisión. Son supuestos de prueba sin validación comercial. Los valores económicos y capacidades son configurables.
- Los hitos confirmed/completed se registran dentro de transacciones, sin espera en estado intermedio. Rango por categoría en solicitudes «cualquiera». Precio vigente de solicitud no cambia con ajuste masivo. Comisión 10%, sin cancelación ni espera facturada. P0/P1 son priorización de desarrollo para mostrar al cliente pronto, no eliminación de requisitos aprobados.
- Identidad visual provisional propuesta en 09. No se ha recibido logo o colores definitivos.

## Pendientes que no bloquean fase 0
- Fecha de presentación, presupuesto, desarrollo individual/equipo (P10–P12 no contestados).
- Hosting y proveedor de mapas/rutas/geocodificación/push, términos y acceso desde Cuba, licencias cartográficas y frontera provincial fiable. Sin verificación en dispositivos ni proveedores en este paquete.
- Tarifas reales, disponibilidad/categorías comerciales, comisión final, bandas, recarga mínima, devoluciones/retiros, saldo promocional, reglas de pago/disputa y suscripciones. Operador legal, licencias, seguros, impuestos, facturas, datos y privacidad. Precio CUP/USD 960 es hipótesis entregada por desarrollador, no se verificó.
- Diseño de marca final, dominio, IDs de app definitivos, infraestructura remota y distribución. Notificaciones en segundo plano y comportamiento offline avanzado requieren validación real.

## Cómo resolver cambios
Registrar fecha, decisión anterior/nueva, motivo, aprobador, impacto, documentos y pruebas a actualizar. No implementar nuevas reglas comerciales basadas en supuestos sin aprobación. Los cambios técnicos reversibles dentro de alcance se documentan; cambios que alteran negocio, seguridad o costos requieren autorización.
