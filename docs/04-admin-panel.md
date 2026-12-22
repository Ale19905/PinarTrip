# Administración web — React/Vite/TypeScript

## Módulos
| Módulo | P0 demo | P1 ampliación |
|---|---|---|
| Dashboard | viajes por estado, conductores online, comisiones y mapa | gráficos por zona/categoría/periodo, exportes |
| Conductores | listado, detalle, aprobación básica, suspensión | documentos privados, vencimientos, historial y filtros |
| Pasajeros | listado y estado | gestión de reclamos, solicitudes de eliminación |
| Vehículos | categorías, capacidad, activos, aprobación | personalización y documentación |
| Tarifas | CRUD borrador/publicación, mínima, base/km/min, rango, redondeo, comisión, versión | nocturnas, calendario, reajuste programado |
| Reajuste masivo | vista previa, porcentaje, confirmación, historial | selección por zonas/categorías y programación |
| Cobertura | mapa provincial y zonas de prueba | edición/importación polígonos, límites y vigencia |
| Viajes | listado, filtros, detalle en vivo, historial de eventos | reportes, gestión de excepciones y disputas |
| Finanzas | balances, recargas demo, aprobación, ajuste auditado | comprobantes, CSV, estados de cuenta, conciliación |
| Seguridad | roles y auditoría mínimos | permisos granulares, exportes auditados |
| Configuración | saldo demo, comisión, radio, vigencia, tolerancias, flags | promociones, suscripciones y operación extendida solo fase futura |

## Reglas administrativas
- Roles propuestos: admin general, operaciones, finanzas, solo lectura. Autorizar en servidor, no únicamente esconder botones. La aprobación documental y financiera requiere permiso específico.
- Publicar tarifas crea versión inmutable con fecha efectiva y actor. Ajuste masivo muestra antes/después, aplica redondeo definido y requiere confirmación; no cambia cotizaciones vigentes ni viajes confirmados. Registrar tasa CUP/USD referencial manual separada.
- Saldo demo inicial configurable para nuevas cuentas/fixtures; no modifica cuentas preexistentes. Ajustes mediante movimientos de compensación con motivo obligatorio. Nunca editar saldo calculado directamente.
- Dashboard diferencia comisiones cobradas, reservas y recargas. Volumen de viajes no es ingreso de PinarTrip. Indicadores ficticios etiquetados; preferir consultas a datos reales de demo.
- Ubicación precisa de conductores/viajes solo roles autorizados para operación y finalidad legítima. Mostrar marca temporal de última posición.
- Modo claro/oscuro y diseño responsive de escritorio; no exigir experiencia móvil completa para demo.
- Despacho en nombre de pasajero, promociones y notificaciones masivas quedan futuras. Sin facturación fiscal ni operaciones bancarias reales.
