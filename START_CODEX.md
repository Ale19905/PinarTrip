# Primer prompt para Codex

Lee AGENTS.md, README.md, docs/00-project-master.md, docs/08-architecture.md, docs/12-development-roadmap.md, docs/13-testing.md y docs/15-decisions.md. Trabaja únicamente en la fase 0 del roadmap de PinarTrip.

Inspecciona el repositorio y el entorno actual (Flutter/Dart, Android SDK, Node, gestor de paquetes, Docker, Supabase CLI y Git), sin asumir versiones ni sobrescribir archivos existentes. Consulta Context7 y los MCP Flutter/Dart cuando sea útil. Identifica incompatibilidades y utiliza la skill de debugging si aparecen. No cambies configuración global ni instales servicios de pago.

Propón y aplica una estructura de monorepo mínima: apps Flutter passenger y driver, administración React/Vite/TypeScript, paquetes Flutter compartidos y directorio Supabase local. Crea shells básicos en español, configuración de entorno de ejemplo sin secretos, README de ejecución, scripts mínimos, y configuración local de Supabase si las herramientas están disponibles. No implementes todavía el flujo de viajes, tarifas, finanzas ni todas las pantallas. No uses servicios cloud. No hagas push ni despliegues.

Ejecuta los checks de la fase 0 y una revisión del diff usando la skill code review. Entrega un resumen de archivos creados, comandos, resultados reales de pruebas, bloqueos, instrucciones para ejecutar cada app y próximos pasos. Si falta una dependencia del entorno, deja documentado el procedimiento de instalación y no afirmes que se ejecutó. Detente al terminar fase 0; no empieces fase 1 automáticamente.
