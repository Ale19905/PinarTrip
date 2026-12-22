# Documento maestro — PinarTrip v0.1

**Estado:** especificación de prototipo funcional para demostración comercial. **Fecha:** 18/12/2026. El desarrollador presentará la solución al futuro operador; la validación comercial final corresponde al cliente.

## Visión y alcance
Intermediar viajes locales e intermunicipales dentro de toda la provincia de Pinar del Río, Cuba. Dos aplicaciones independientes (pasajero y conductor), panel administrativo web y un backend compartido. Sin flota propia. Inspiración funcional: https://lanave.app/; desarrollar identidad y código propios. La demo debe demostrar que un viaje real a nivel de sistema puede solicitarse, negociarse, asignarse, seguirse y finalizarse, con cálculo financiero persistente; no requiere pasajeros comerciales ni cobros reales.

## Actores
- Pasajero: consulta tarifas, pide viajes y selecciona ofertas.
- Conductor: se registra, es aprobado, se conecta, oferta y ejecuta viajes; cobra directamente y consume saldo por comisiones.
- Administrador: gestiona usuarios, vehículos, cobertura, tarifas, viajes, recargas, reclamos y auditoría. Permisos diferenciados para operaciones y finanzas.

## Decisiones principales
- Android inicialmente; iOS futuro sin dependencias innecesariamente exclusivas. Español únicamente en la UI por ahora; textos centralizados para facilitar traducción futura.
- Cobertura provincial completa, sin viajes fuera de provincia inicialmente, incluidos intermunicipales. Zonas internas configurables; validar origen y destino y política de trayecto en servidor. La calidad real de cobertura depende de cartografía y disponibilidad de conductores.
- Automóviles, motos eléctricas, motos de combustión, triciclos eléctricos, triciclos de combustión, minivanes. Categorías y capacidades configurables; otras categorías futuras.
- GPS del dispositivo como origen sugerido prioritario; editar manualmente, buscar destino, elegir pin y agregar referencia textual. Nunca bloquear por ausencia de dirección postal.
- Modelo híbrido C: referencia del sistema; pasajero puede ajustar oferta; conductores aceptan o contraofertan dentro del rango; pasajero elige. Sin negociación infinita. Margen inicial ±30%, tarifa mínima y redondeo configurables.
- Precio en CUP; 1 USD = 960 CUP únicamente como supuesto de referencia entregado por el desarrollador, no verificado ni usado automáticamente en tarifas. Ajuste masivo de tarifas desde admin, sin afectar viajes previamente solicitados vigentes ni confirmados.
- Efectivo/transferencia directa al conductor. Comisión de prueba 10% sobre precio final, reserva al confirmar y cargo al finalizar. Saldo demo 500 CUP configurable para nuevas cuentas/semillas; no altera saldos existentes.
- Contacto por llamada, SMS y WhatsApp después de confirmar. Sin chat interno inicial ni botón de emergencia. Calificaciones y reportes sí.

## Qué debe funcionar en la demo (P0)
Autenticación de prueba, mapas reales o adaptador demo claramente identificado, GPS real y simulado, destino y categoría, cotización, ofertas en tiempo real entre apps, selección exclusiva, llegada, PIN, inicio, finalización, persistencia, reserva y cobro de comisión, comprobante/historial, panel con viajes y configuración de tarifas. Ejecutable en dos emuladores o dispositivos físicos. Recarga simulada, datos sintéticos y modo reiniciable local. APK de prueba cuando se autorice su generación/distribución.

## P1 — ampliar prototipo/MVP sin bloquear demo
Registro documental completo, aprobación, gestión de zonas, favoritos, calificaciones y reclamos completos, exportes/PDF, recargas manualmente verificadas, controles de segundo plano, estados de cuenta, roles administrativos completos, recuperación offline avanzada, observabilidad. El alcance aprobado es más amplio que la primera presentación: no eliminar estos requisitos solo por aplazarlos.

## Fuera de alcance inicial
Pago integrado de pasajero, billetera del pasajero, fiscalidad real, chat interno, viajes programados, paradas, cambio de destino en curso, cargos de espera/cancelación, suscripciones, publicidad, promociones comerciales completas, transporte de paquetes/mascotas, rutas fuera de provincia, despacho telefónico, notificaciones masivas. No emergencia/SOS. Estas funcionalidades requieren fase posterior o decisión explícita.

## Éxito
El cliente puede ver las tres superficies sincronizadas y comprobar cambios de tarifa sin recompilar. No se cobran dos comisiones, no se asigna dos veces un conductor, ni se muestran datos privados a terceros. La demo identifica simulaciones y no se ofrece como sistema comercial listo. Ver criterios en 13 y guion en 14.
