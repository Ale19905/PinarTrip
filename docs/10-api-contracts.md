# Contratos de API y realtime

Diseño lógico (nombres orientativos a implementar mediante RPC/consultas autorizadas). No exponer service_role ni endpoints de administración sin permisos. Todos los comandos críticos llevan `idempotency_key`, actor derivado de sesión, `expected_version` cuando modifica un agregado, y devuelven snapshot/version/estado. El servidor ignora actor, comisión y saldo enviados como autoridad por cliente. Dinero centavos CUP, posiciones lat/lon, UTC ISO 8601.

| Operación | Actor | Entrada esencial / respuesta |
|---|---|---|
| quote_trip | invitado/pasajero | origen, destino, categoría(s), método; quote_id, opciones, distancia/duración, versión, rango, expiry |
| create_trip | pasajero | quote_id, oferta por categoría, referencias, método; trip snapshot |
| get_nearby_requests | conductor | ubicación propia validada, radio/vehículo; proyección aproximada y elegible |
| set_availability | conductor | online, vehicle_id, radio, métodos; estado |
| update_driver_location | conductor | lat/lon, precisión, captured_at, secuencia; ack |
| submit_offer / withdraw_offer | conductor | trip_id, precio, vehicle_id, expected_version; oferta/version |
| accept_offer | pasajero | trip_id, offer_id, offer_version, precio explícito; asignación+reserva+estado |
| cancel_trip | participante | trip_id, motivo, expected_version; estado |
| mark_arrived / mark_no_show | conductor | trip_id, ubicación/versión; estado |
| get_trip_pin | pasajero asignado | trip_id; PIN entregado por canal autorizado, nunca realtime público |
| start_trip | conductor asignado | trip_id, PIN; estado |
| finish_trip | conductor asignado | trip_id, pago declarado, motivo anticipado opcional; recibo + estado |
| get_my_trip / get_history | participante | filtros; snapshot autorizado |
| submit_rating / report_dispute | participante | trip_id, score/comentario o categoría; ID |
| request_topup | conductor | monto, referencia/archivo opcional demo; pending |
| approve_topup / reject_topup | finanzas | topup_id, versión, motivo; estado y movimiento |
| adjust_wallet | finanzas | driver_id, delta, motivo; movimiento |
| preview_tariff_adjustment / publish_tariff | admin | alcance, porcentaje, versión base; nueva versión confirmada |
| admin_list_trips / admin_metrics | rol autorizado | filtros/periodo; proyección mínima |

## Errores estables
UNAUTHENTICATED, FORBIDDEN, OUTSIDE_COVERAGE, INVALID_LOCATION, QUOTE_EXPIRED, OFFER_EXPIRED, PRICE_OUT_OF_RANGE, OFFER_CHANGED, TRIP_ALREADY_ASSIGNED, DRIVER_BUSY, ACTIVE_TRIP_EXISTS, INSUFFICIENT_BALANCE, INVALID_TRANSITION, PIN_INVALID, PIN_RATE_LIMITED, VERSION_CONFLICT, PAYMENT_METHOD_UNSUPPORTED, NETWORK_UNAVAILABLE. Mensaje UI en español, no mostrar detalles de SQL. Reintentar solo fallos transitorios, con misma clave y payload; en conflicto refrescar y requerir nueva intención.

## Realtime
Canales por usuario/viaje con autorización: `request_available` (solo conductores elegibles y datos aproximados), `offer_changed` (pasajero dueño y conductor propio), `trip_updated` (participantes), `driver_location_updated` (asignados/admin autorizado), `wallet_updated` (dueño/finanzas), `tariff_published` (metadatos permitidos). Evento incluye ID, tipo, versión, timestamp; contenido mínimo. No publicar tabla de trips con datos privados a todos. Tras reconectar, refetch estado y suscripciones; ignorar eventos antiguos/duplicados. La disponibilidad en foreground no sustituye push de fondo; este último queda sujeto a proveedor validado.
