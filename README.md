# AcademicPlanner

Planificador académico nativo para Android 10 o superior. Su prioridad es encontrar la siguiente clase efectiva y sugerir la fecha de entrega de una tarea. Admite anotaciones de texto en su diseño; no contempla calificaciones, promedios ni puntuaciones.

| Estado | Alcance |
|---|---|
| Diseño aprobado | Funcionamiento offline-first, sin cuenta, publicidad ni telemetría. Interfaz prevista en español e inglés. Licencia [GPL-3.0-only](LICENSE). |
| Implementado | Plantilla Kotlin con una actividad Compose, saludo de ejemplo y tema Material 3. No hay funciones académicas operativas. |
| Configurado | Un módulo `:app`, `applicationId` y `namespace` `app.jarecjsf.planner`, versión `0.1.0-dev` (código 1). Sin permiso INTERNET en el manifiesto fuente; respaldo automático deshabilitado. |
| Verificado por inspección | Existen el wrapper, el catálogo de versiones, las pruebas de plantilla y el [SQL candidato](schema/schema_v1.sql) de 18 tablas. No es una exportación de Room. |
| Repositorio | Git local inicializado en `main`. Primer commit en preparación para la línea base técnica `0.1.0-dev`. Sin remoto configurado; publicación en GitHub pendiente de autorización. |
| Pendiente | Contrastar los requisitos originales, implementar los módulos de producto y llegar al MVP `0.4.0`. |

Consultar [visión del proyecto](docs/PROJECT_OVERVIEW.md), [requisitos](docs/REQUIREMENTS.md), [trazabilidad](docs/REQUIREMENTS_TRACEABILITY.md), [arquitectura](docs/ARCHITECTURE.md) y [base de datos](docs/DATABASE.md). Para reproducir las comprobaciones: [entorno](docs/DEVELOPMENT_SETUP.md) y [pruebas](docs/TESTING.md).
