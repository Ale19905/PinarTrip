# Pruebas y criterios de aceptación

Automatizar lógica de servidor y unidades, integración real contra DB local, widgets Flutter y web. Pruebas físicas Android y desde Cuba documentadas aparte; simulación no equivale a prueba real. Fase 0: comprobar SDK y builds/arranque de shells, lint, analyze y tests mínimos. No declarar éxito sin ejecución.

| ID | Caso | Resultado esperado |
|---|---|---|
| T01 | pasajero/conductor/admin inician sesión | rol correcto; acceso a operaciones de otro rol denegado |
| T02 | GPS concedido/denegado | origen sugerido primero si válido; alternativa manual |
| T03 | viaje intermunicipal dentro de provincia | aceptado con zona y tarifa correctas |
| T04 | origen/destino fuera de cobertura | servidor rechaza; límites sintéticos identificados en demo |
| T05 | triciclo 3 km/10 min | referencia 470, rango 330–610, paso 10 CUP |
| T06 | oferta fuera de rango o no múltiplo válido | rechazada por servidor aunque se manipule UI |
| T07 | tres conductores ofertan | pasajero recibe ofertas en vivo; datos privados no visibles |
| T08 | dos selecciones simultáneas / un conductor elegido en dos viajes | solo una asignación válida, resto conflicto; sin reserva huérfana |
| T09 | oferta modificada durante selección | precio/version antiguos rechazados; pedir confirmación nueva |
| T10 | solicitud expirada | no aceptar aunque reloj cliente atrasado; nueva solicitud opcional |
| T11 | saldo 500, viaje 500, comisión 10% | confirmación: disponible 450, reservado 50 |
| T12 | saldo insuficiente o cambio concurrente | no hay asignación ni reserva parcial |
| T13 | cancelación antes de inicio | saldo restaurado, comisión 0, conductor liberado |
| T14 | llegada lejos, PIN inválido/repetidos | bloqueo o excepción auditada permitida; no iniciar indebidamente |
| T15 | fin de viaje y reintento mismo comando | cargo 50 una vez, reserva 0, recibo único |
| T16 | cambiar tarifa en admin | versión nueva para solicitudes nuevas; precio/recibo anterior inalterado |
| T17 | recarga duplicada / ajuste sin motivo | no duplicar; ajuste rechazado |
| T18 | desconexión/reconexión durante viaje | caché de estado, marca obsoleta, sincronización sin doble cargo |
| T19 | usuario no asignado consulta teléfono, GPS, wallet o documentos | denegado incluso vía API/realtime directo |
| T20 | conductor offline o GPS obsoleto | no recibe nuevas ofertas; no rastreo fuera de finalidad |
| T21 | WhatsApp no instalado, llamada/SMS | fallback visible, sin envío automático |
| T22 | ausencia y finalización anticipada | esperar límite servidor; motivo y auditoría; estado/finanzas coherentes |
| T23 | rol finanzas vs operaciones | permisos reales en backend y UI coherente |
| T24 | reinicio apps y backend local | historial persiste, estados y balances reconstruibles |
| T25 | demo vs producción | fixtures, GPS simulado y recargas demo no disponibles fuera de entorno demo |
| T26 | calificación mutua duplicada | una por autor/viaje y autorización correcta (P1) |

## Matriz de ejecución
Flutter: format/analyze/test, integración de flujo y APK debug si Android SDK disponible. Web: lint, typecheck, Vitest, build, pruebas manuales accesibles. DB: migración desde cero exclusivamente local, seeds reproducibles, tests roles/RLS, concurrencia con sesiones independientes, propiedades de dinero y estados. Documentar comandos, entorno, resultado y limitaciones. Usar fixtures de coordenadas y rutas con licencia o sintéticos. Evaluar latencia y consumo reales desde Cuba antes de producción, no prometer métricas sin medir.
