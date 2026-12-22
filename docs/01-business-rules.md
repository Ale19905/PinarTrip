# Reglas de negocio transversales

Los IDs siguientes son estables para trazabilidad. Los números son parámetros de prueba, no compromisos comerciales.

| ID | Regla |
|---|---|
| BR-01 | Origen y destino dentro de Pinar del Río; viajes intermunicipales permitidos. Zonas y distancia máxima configurables; sin límite fijo en código. Validar también trayecto cuando exista geometría fiable; si sale de provincia, no ofrecerlo hasta definir excepción. |
| BR-02 | Sugerir origen GPS antes de editar; permitir pin, búsqueda y referencia. Guardar coordenadas más etiqueta y precisión. |
| BR-03 | Categorías de vehículos configurables, capacidad de pasajeros y tarifas por categoría/zona. Un conductor registra varios vehículos, solo uno activo. |
| BR-04 | Pasajero puede consultar tarifa sin cuenta; autenticación necesaria para publicar. Una solicitud abierta o viaje activo por pasajero. |
| BR-05 | Conductor aprobado, disponible, vehículo aprobado, método de pago compatible y ubicación vigente para recibir solicitudes. Debe cubrir la comisión de su propia oferta para enviarla; saldo revalidado al aceptar. |
| BR-06 | Búsqueda inicial 2 km desde origen; ampliar si no responde según configuración; respetar límites del conductor y de administración. No asignar automáticamente. |
| BR-07 | Cotización y límites calculados en servidor. Referencia inicial ±30%, mínimo por categoría, redondeo inicialmente 10 CUP; guardados por versión. |
| BR-08 | Pasajero propone precio, conductores envían una oferta vigente cada uno; pueden actualizar o retirar antes de aceptar. No rondas infinitas de negociación. |
| BR-09 | Solicitud expira 120 s configurable; aceptación antes de expirar. Precio, ETA, categoría, conductor, vehículo, puntuación y pago visibles. |
| BR-10 | La oferta es compromiso del conductor: selección del pasajero asigna sin segunda confirmación; inicia estado en camino automáticamente. |
| BR-11 | Un conductor puede ofertar en varias solicitudes; al asignarse, todas sus otras ofertas vigentes se invalidan. Las ofertas de otros conductores para la solicitud elegida se cierran. |
| BR-12 | Confirmar exclusivamente en transacción: disponibilidad, versión de oferta, vencimiento y saldo se revalidan bajo bloqueo; si falla, no hay asignación ni reserva parcial. |
| BR-13 | Origen aproximado y zona de destino antes de confirmar; coordenadas precisas, contacto y ruta detallada solo entre partes autorizadas tras confirmar. |
| BR-14 | Precio acordado y comisión congelados. Cambios de destino/paradas con acuerdo mutuo se contemplan a futuro, no se implementan inicialmente. |
| BR-15 | Cancelar antes de iniciar sin cargo, con motivo (si confirmado). Ausencia del pasajero: espera configurable inicial 5 min desde llegada confirmada; liberar reserva. Registrar estadísticas. |
| BR-16 | En curso no se cancela normalmente; finalización anticipada con motivo o reporte de disputa. La disputa no elimina eventos ni saldo histórico. |
| BR-17 | Pago directo en efectivo o transferencia; plataforma no mueve el importe del viaje. Solo administra saldo de comisiones del conductor. |
| BR-18 | Comisión sobre precio pactado; reserva al confirmar, cargo al finalizar una sola vez; liberar ante cancelación elegible. |
| BR-19 | Ajustes financieros con actor, motivo y movimiento compensatorio; nunca editar/eliminar movimientos ya contabilizados. |
| BR-20 | Calificaciones mutuas 1–5, opcional comentario, una por parte y viaje. Promedio y cantidad de viajes visibles; gestionar abusos. |
| BR-21 | Sin geolocalización continua de conductor offline ni de pasajero ajeno a solicitud/viaje. La ubicación deja de compartirse al terminar el propósito autorizado. |
| BR-22 | Administración puede suspender cuentas y cambiar parámetros; no reescribir historial. Suspensión bloquea nuevos viajes y no interrumpe automáticamente uno en curso. |
| BR-23 | Ante pérdida de red, viaje confirmado y datos necesarios accesibles localmente. No duplicar comandos ni mostrar transiciones no confirmadas como definitivas. |
| BR-24 | Demo aislada: no dinero ni datos personales reales, autenticación/recargas/alertas simuladas se etiquetan. Sin SOS. |

## Parámetros iniciales propuestos
Radio de expansión y frecuencia exacta de ubicación quedan como valores técnicos de prueba: 2→5→10 km cada 40 s dentro de los 120 s; ubicación vigente hasta 60 s, mostrar antigüedad y excluir luego; GPS cada 5–10 s en viaje, frecuencia adaptativa en espera. Administrables o configurados por entorno. No convertir estos valores en obligaciones comerciales.

## Cobertura
Importar geometría provincial de fuente autorizada y documentar procedencia/licencia. Definir zonas mediante polígonos. No utilizar un rectángulo como frontera real. Para pruebas sin dataset se permite polígono sintético con etiqueta demo; no afirmar cobertura geográfica validada. Elegir política de punto de frontera inclusiva y usar geografía en metros para proximidad. La ruta real fuera de límites por desvíos se registra, no se detiene viaje ni se generan cargos automáticos.
