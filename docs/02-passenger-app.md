# Aplicación pasajero — Flutter

## Pantallas y flujo
1. Acceso y registro: nombre/apellidos, teléfono (+53 para ejemplos), verificación de teléfono simulada en demo, foto opcional, sin CI obligatorio. Identidades demo separadas. Acceso invitado solo para estimación. Eliminar cuenta mediante solicitud (retención legal de registros por definir).
2. Inicio con mapa, ubicación GPS sugerida primero, estado de permisos, selección manual si denegado o GPS inexacto, destino por búsqueda/pin y referencias. Favoritos casa/trabajo. Conductores disponibles aproximados sin identificadores privados.
3. Cotización: categoría o cualquiera elegible, capacidad, método de pago, distancia/duración estimadas, referencia y rango, modificar oferta. Para «cualquiera», calcular referencias por categoría y validar cada contraoferta según su categoría. Mostrar estimaciones como tales.
4. Solicitud: temporizador basado en hora servidor, estado de búsqueda, ampliar radio, cancelar, lista de ofertas en vivo. Cada tarjeta: nombre, foto aprobada, calificación, viajes, vehículo, precio, ETA estimado, método de pago; ordenar por precio o ETA. Elegir oferta vigente; si cambió, mostrar precio nuevo y pedir aceptación explícita. Si expira, opción de solicitar de nuevo.
5. Viaje confirmado: mapa de conductor, matrícula y datos autorizados, origen y destino, precio congelado, acciones llamar/SMS/WhatsApp, compartir datos esenciales con familiar, cancelación elegible. Notificación llegada y PIN de cuatro dígitos solo para pasajero. Mostrar última actualización GPS si se pierde conexión.
6. Viaje en curso: ruta prevista, progreso estimado, estado, contacto, reportar incidente; sin botón SOS. Si viaje finaliza anticipadamente, mostrar motivo.
7. Cierre: importe acordado, método declarado y comprobante no fiscal, calificación opcional, reporte de discrepancia. No exigir confirmación del pasajero para cargar comisión al conductor.
8. Historial: viajes, comprobantes consultables y PDF (P1), perfil y favoritos, gestión de cuenta.

## Comportamientos
- Permisos GPS solicitados en contexto; si no se conceden, entrada manual. No pedir ubicación de fondo al pasajero sin necesidad.
- Un viaje activo por pasajero; restaurar estado desde servidor al reabrir app. Evitar doble envío mediante clave idempotente.
- Si se deniega apertura de otra app o falta WhatsApp, mostrar alternativa de llamada/SMS y error claro. No enviar mensajes automáticamente.
- Datos confirmados cacheados cifrados según capacidad de plataforma, borrados al cerrar sesión o expirar necesidad.
- Viajes para otra persona, paradas, programados y cambio de destino en curso quedan en fase posterior.
