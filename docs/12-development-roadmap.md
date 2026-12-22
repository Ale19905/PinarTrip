# Roadmap de implementación incremental

No son estimaciones temporales. Avanzar por fase solo cuando se cumplan criterios o se registre una excepción aceptada. Mantener `STATUS.md` con estado real y decisiones durante desarrollo. No implementar 16 documentos de una sola vez.

| Fase | Entrega | Criterio de salida |
|---|---|---|
| 0 | inspección del entorno, monorepo, shells Flutter/React, Supabase local, configuración, scripts | las tres apps arrancan, backend local accesible o bloqueo documentado, checks básicos ejecutados |
| 1 | modelo base, migraciones, seeds, auth demo, roles/RLS, UI shell compartido | cuentas separadas, acceso cruzado denegado, datos persistentes y reset local reproducible |
| 2 | GPS, mapa, adaptadores, selección de destino, categorías, cobertura, cotización inicial | origen GPS/manual, fixture ruta demo o proveedor válido, cotización servidor consistente |
| 3 | solicitudes, búsqueda geográfica, realtime, ofertas y aceptación transaccional con reserva | dos clientes sincronizados, múltiples ofertas, solo un conductor asignado, saldo suficiente y reserva probados |
| 4 | ciclo viaje, PIN, llegada, GPS simulado/real, cancelaciones, cierre y cargo | viaje completo, cancelación libera, comisión única, restaurar estado al reconectar |
| 5 | admin tarifas versionadas, reajuste, saldos/recargas, comprobantes e historial | cambio tarifa sin recompilar, histórico inmutable, recarga demo auditada y recibo no fiscal |
| 6 | dashboard y mapa admin, aprobaciones básicas, modo demo, manejo de fallos, revisión UX | guion completo reproducible, pruebas negativas y manuales, datos ficticios etiquetados |
| 7 | empaquetado Android debug/demo, pruebas físicas, documentación y presentación | APK si autorizado, dos dispositivos/red privada, demo reproducible, limitaciones registradas |
| P1 | ampliar requisitos del MVP (documentos, favoritos, ratings, reclamos, exportes, notificaciones fondo, offline robusto, zonas) | alcance comercial acordado, cumplimiento y proveedores validados; no iniciar sin prioridad del cliente |

Dependencias importantes: reglas mínimas de tarifa y saldo antes de asignar; no construir un flujo que omita reservas para añadirlas después. Mantener una sola fuente de verdad para contratos. Las fases 0–2 no deben crear todas las pantallas ni automatizar pagos reales. Antes de P1 revisar capacidad de infraestructura y pruebas desde Cuba.
