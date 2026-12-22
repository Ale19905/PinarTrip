# Guion de demostración al cliente

## Preparación
Backend local en red privada, app pasajero A, conductor B y admin web. Dos dispositivos físicos o emuladores, ubicaciones de prueba en Pinar del Río, una ruta de 3 km/10 min (fixture claramente identificada), usuario conductor aprobado con 500 CUP y vehículo triciclo. Agregar ofertas sintéticas de otros conductores mediante actor/fixture demo separado y controlado; no confundir con usuarios reales. Confirmar GPS real en dispositivo y permitir recorrido simulado para presentación. Sin datos personales, dinero ni envíos SMS reales. Mostrar conexión/latencia y preparar modo demo reproducible.

## Secuencia
1. Abrir tres aplicaciones y entrar con perfiles demo. Admin muestra conductor disponible y saldo 500 CUP.
2. Pasajero ve ubicación sugerida, selecciona destino, categoría triciclo y pago efectivo. Cotización de referencia 470 CUP. Ofrece 450 CUP.
3. Conductor recibe solicitud en vivo, observa comisión estimada y envía contraoferta de 500 CUP. Mostrar ofertas alternativas de prueba. Pasajero compara y selecciona 500 CUP.
4. Ambas apps sincronizan estado en camino automáticamente. Admin muestra reserva 50 CUP y saldo disponible 450 CUP. Contacto habilitado solo ahora; demostrar apertura de la app de comunicación sin enviar mensaje real.
5. Simular desplazamiento del conductor hacia origen; marcar llegada y recibir aviso. Pasajero muestra PIN, conductor lo introduce y comienza el viaje.
6. Mostrar progreso en mapa, finalizar, registrar efectivo declarado. Pasajero recibe comprobante no fiscal de 500 CUP; conductor ve cargo único de 50 y disponible 450 CUP; admin ve comisión y viaje finalizado.
7. En admin, mostrar ajuste masivo +20% y publicar. Cotización nueva usa versión nueva; comprobante anterior conserva 500 CUP. Mostrar historial de tarifas y movimientos.
8. Caso alternativo: segundo viaje, cancelar antes de iniciar, liberar reserva. Opcional mostrar conexión perdida durante viaje y recuperación sin doble cargo.
9. Mostrar recarga simulada aprobada por administración y los movimientos correspondientes; explicar que no hay integración bancaria ni facturación fiscal todavía.

## Entrega
APK demo cuando esté autorizado, instrucciones de arranque, guion y lista de limitaciones. Para pruebas remotas, diseñar entorno staging seguro y validado antes de compartir URL. No exponer backend local a internet. Reset de datos exclusivamente local con confirmación. La demo no implica cobertura provincial comprobada, aprobación legal ni disponibilidad de servicios en Cuba; se demuestran mecanismos técnicos.
