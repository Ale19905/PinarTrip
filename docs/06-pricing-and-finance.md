# Tarifas, negociación y finanzas

## Datos de prueba
Todos los valores son ficticios, en CUP, sin investigación de precios. Usar centavos enteros y puntos básicos (10% = 1000 bps). Referencia administrativa 960 CUP/USD entregada por usuario; no convertir automáticamente ni indexar.

| Categoría | Base | CUP/km | CUP/min | Mínimo |
|---|---:|---:|---:|---:|
| Auto | 250 | 120 | 10 | 500 |
| Moto eléctrica | 100 | 60 | 5 | 200 |
| Moto combustión | 100 | 60 | 5 | 200 |
| Triciclo eléctrico | 150 | 80 | 8 | 300 |
| Triciclo combustión | 150 | 80 | 8 | 300 |
| Minivan | 300 | 150 | 12 | 600 |

Minivan y diferenciación inicial son hipótesis técnicas; capacidades demo configurables según vehículo (no asumir habilitación). Tarifa de referencia: max(mínimo, base + distancia estimada × tarifa/km + duración estimada × tarifa/min + recargos habilitados). Redondeo a múltiplos de 10 CUP, mitad hacia arriba, sin quedar debajo del mínimo; definir redondeo monetario exacto en servidor. Distancia en metros y duración en segundos. Para tarifa intermunicipal inicial, usar zona de origen; otras reglas pendientes. Tarifa nocturna configurable, desactivada por defecto demo. Cotización guarda la versión y estimación de ruta; vigencia propuesta 5 min antes de publicar, luego hasta expiración de solicitud.

Rango negociable: límite inferior = redondear hacia arriba max(mínimo, referencia × (1−margen inferior)); superior = redondear hacia abajo referencia × (1+margen superior), ambos al paso configurado. Si no existe precio válido, no publicar y solicitar revisión de configuración. Margen inicial 30% simétrico. Oferta inicial puede ser la referencia o cualquier valor válido. Conductor acepta precio o propone uno alternativo dentro del rango de su categoría. Pasajero selecciona, sin segunda ronda. Para categoría «cualquiera», referencias/rangos separados y precio inicial por categoría; no mezclar límites. Comisión se calcula sobre importe acordado, tasa efectiva por conductor o categoría (precedencia: excepción conductor > categoría/zona > global) y redondeo al centavo. Congelar tasa y monto en confirmación. Versionar las reglas vigentes.

## Saldo y contabilidad interna
- Saldo demo de 500 CUP para nuevos conductores demo; parametrizable. Una recarga es un crédito interno prepago de comisiones, no ingreso por viaje ni saldo del pasajero. No dinero real en demo.
- Cada conductor tiene saldo disponible y reservado. Modelo de movimientos inmutables; se puede usar proyección de balance actual actualizada dentro de la misma transacción. Restricciones: disponibles/reservados no negativos; reservas/cargos/liberaciones únicos por viaje. El saldo no se modifica por clientes.
- Confirmación: reservar comisión de disponible a reservado. Finalización: consumir reservado una sola vez y reconocer comisión interna. Cancelación elegible: liberar reserva a disponible. Si no alcanza el saldo al confirmar, rechazar selección sin cambiar estado; informar y permitir otra oferta. No bloquear viaje iniciado por saldo. Impago declarado por pasajero va a disputa, no anula cargo automáticamente.
- Recarga: pending → approved/rejected. Demo: simulada y validada por admin. MVP: referencia y comprobante de transferencia, validación manual, identificador único, no confiar en imagen como prueba suficiente. Saldo promocional registrado con origen y reglas de consumo; retiros y devolución pendientes. Ajustes solo con permiso y motivo; no borrar historial.

### Caso canónico de demo
Triciclo, 3 km, 10 min: 150 + 240 + 80 = 470 CUP; rango 330–610 CUP con redondeo de extremos. Pasajero ofrece 450, conductor contraoferta 500. Pasajero elige: comisión 50 CUP al 10%, saldo inicial 500 → disponible 450, reservado 50. Finaliza: disponible 450, reservado 0, comisión cobrada 50; importe declarado cobrado directamente 500, ingreso conductor antes de gastos 450. Si cancela antes de inicio, disponible vuelve a 500 y no hay comisión. Reintentos no duplican cargo. Ajuste masivo del 20% produce nueva versión para solicitudes nuevas.

## Documentos
Recibo de viaje (no fiscal): número único, partes autorizadas, origen/destino, fechas, vehículo, distancia/tiempo estimados o reales claramente diferenciados, precio pactado, pago declarado, estado. Comprobante de comisión y recarga: ID, monto, fecha, saldo y referencia. Estado de cuenta conductor: créditos, reservas, liberaciones, cargos y balance. PDF y CSV P1. No llamar factura fiscal a estos documentos. Emisor fiscal, periodicidad, impuestos, permisos de saldo y contabilización externa quedan pendientes con asesor local.
