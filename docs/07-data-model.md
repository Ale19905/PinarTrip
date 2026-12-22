# Modelo lógico de datos

Propuesta inicial, no migración ejecutable. UUID, UTC timestamps, claves externas, constraints y RLS. Usar `bigint` para centavos CUP (serializar como string si cruza JS fuera de safe integer) y enteros bps; `geography(Point,4326)` y polígonos validados. Índices espaciales GiST y compuestos para estados/vigencias. No exponer tablas sensibles directamente.

| Entidad | Campos principales / relación |
|---|---|
| profiles | auth_user_id, nombre, teléfono privado, avatar, estado; roles separados |
| user_roles | user_id, role, permisos; no editable por cliente |
| drivers | profile_id, aprobación, disponibilidad, radio, vehículo activo |
| driver_documents | driver_id, tipo, storage privado, estado, expiración |
| vehicle_categories | código estable, etiqueta, activo, capacidad por defecto |
| vehicles | driver_id, category_id, matrícula, marca, modelo, color, capacidad, estado |
| driver_payment_methods | driver_id, method, activo |
| driver_locations | driver_id, punto, precisión, observed_at, received_at; acceso restringido |
| zones | parent_id, nombre, geometría, tipo provincia/municipio/zona, activo |
| settings_versions | versión, valores tipados, effective_at, actor |
| tariff_versions / tariff_rules | versión, zona, categoría, base, km, minuto, mínimo, recargos, paso, márgenes, vigencia |
| commission_rules | global/categoría/zona/conductor, bps, vigencia |
| quotes / quote_options | passenger_id opcional, coordenadas privadas, distancia, duración, categoría, tarifa_version, rango, monto, expiry |
| trips | passenger_id, status, quote_id, pickup/dropoff privados, referencia, categoría, payment_method, expiry, selected_offer_id, agreed_price, commission_amount, currency, version |
| trip_offers | trip_id, driver_id, vehicle_id, price, eta, status, version, expiry; una vigente por conductor/viaje |
| assignments | trip_id, driver_id, vehicle_id, started_at, ended_at; unicidad activa de conductor y viaje |
| trip_events | trip_id, actor, event_type, timestamps, motivo, payload mínimo, secuencia |
| trip_location_points | trip_id, driver_id, punto, precisión, captured_at; retención configurable |
| trip_pins | trip_id, verificador protegido, expires_at, attempts; acceso solo servidor/entrega autorizada |
| wallets | driver_id, available_cents, reserved_cents, version |
| wallet_reservations | wallet_id, trip_id único, amount, status |
| wallet_entries | wallet_id, tipo, deltas disponible/reservado, trip/recarga, actor, motivo, idempotency_key |
| topups | wallet_id, amount, estado, referencia, prueba privada, reviewer_id |
| receipts | tipo, número único, trip_id/topup_id, snapshot inmutable, issued_at |
| ratings | trip_id, reviewer_id, reviewee_id, score, comment; unique por viaje/autor |
| disputes | trip_id, reporter_id, categoría, estado, resolución |
| favorites | passenger_id, nombre, punto, referencia |
| audit_events | actor, action, target, cambios mínimos sin secretos, timestamp |
| command_idempotency | actor_id, operation, key, payload_hash, resultado, timestamps; unique compuesto |

## Seguridad y relaciones
Un perfil puede tener roles autorizados; apps separadas no sustituyen autorización. Usuario no se autoaprueba ni asigna rol admin. Restringir RLS por actor/participación; usar proyecciones sanitizadas para búsqueda previa a confirmar, no devolver coordenadas exactas en filas públicas. Documentos, teléfonos, PINs y saldos no son visibles a otros conductores. Los comandos financieros y de estados se ejecutan mediante funciones de servidor con permisos mínimos y transacciones. Si se usa SECURITY DEFINER, fijar search_path, calificar objetos, revocar ejecución pública y validar identidad dentro de función. No confiar en datos de JWT editables por usuario.

## Retención
Definir retención final con cliente/asesoría. Demo solo datos sintéticos, reset local explícito. Para producción, separar datos de cuenta, documentos y trazas GPS, limitar historial preciso y anonimizar cuando corresponda sin borrar movimientos obligatorios. No almacenar PIN en claro ni incluirlo en logs/eventos.
