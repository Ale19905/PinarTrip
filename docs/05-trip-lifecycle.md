# Ciclo de vida del viaje

Separar solicitud/viaje, oferta, pago declarado, reserva financiera y disputa. Estados de dominio en inglés estable; etiquetas UI español. Una misma entidad trip puede pasar de solicitud a viaje para simplificar demo. No usar texto UI como enum.

| Estado actual | Comando y actor | Estado siguiente | Condiciones/efectos |
|---|---|---|---|
| — | create_trip: pasajero | requested | cotización vigente, cobertura y usuario elegibles |
| requested | abrir búsqueda: sistema | collecting_offers | automático en creación; eventos preservados |
| collecting_offers | submit/update/withdraw_offer: conductor | collecting_offers | oferta elegible, versión/rango/vigencia |
| collecting_offers | accept_offer: pasajero | driver_en_route | transición atómica: registrar confirmed y driver_en_route, asignar y reservar; sin confirmación adicional |
| collecting_offers | expire: sistema | expired | servidor determina plazo |
| requested/collecting_offers | cancel: pasajero | cancelled_by_passenger | cerrar ofertas, sin cargo |
| driver_en_route | arrive: conductor | driver_arrived | verificar cercanía y actor, registrar llegada |
| driver_arrived | start: conductor | in_progress | PIN validado servidor, solo una vez |
| driver_en_route/driver_arrived | cancel: pasajero/conductor | cancelled_by_passenger/cancelled_by_driver | motivo, liberar reserva y asignación |
| driver_arrived | mark_no_show: conductor | passenger_no_show | espera mínima, liberar reserva |
| in_progress | finish: conductor | closed | registrar completed y closed en la misma transacción, cargo definitivo, pago declarado, recibo; motivo si anticipado |

`confirmed` y `completed` son hitos auditados, no estados intermedios que puedan quedar a medias. UI muestra «Confirmado / En camino» y «Finalizado» según estado real. Una disputa es entidad separada asociada; no sustituye el estado financiero. Estados terminales no pueden reabrirse; tras cancelación del conductor, ofrecer nueva solicitud solo con autorización del pasajero y cotización vigente.

## Concurrencia
Bloquear filas necesarias en orden fijo (viaje, conductor/asignación, saldo y oferta según diseño); usar restricciones únicas parciales de asignación activa y solicitud activa del pasajero. Aceptar solo versión explícita de oferta y precio exacto; cambios concurrentes devuelven conflicto. Verificar vencimiento con reloj servidor dentro de transacción. Ofertas no elegidas o incompatibles se invalidan. Idempotencia por actor/operación/clave con hash del payload. Reintentos devuelven resultado original, no generan cobros duplicados.

## Desconexión
Mostrar último estado confirmado. Cache local del viaje y cola de comandos permitidos con claves idempotentes (llegada/finalización pendientes de sincronización); no confirmar PIN ni inicio offline como éxito en P0. Conectar de nuevo, consultar estado autoritativo y reconciliar; rechazar acciones inválidas, mostrar error y permitir soporte. No volver a ejecutar cotizaciones/aceptaciones antiguas automáticamente. Si pierde conexión en curso, el viaje puede físicamente continuar. No prometer nuevas solicitudes offline.
