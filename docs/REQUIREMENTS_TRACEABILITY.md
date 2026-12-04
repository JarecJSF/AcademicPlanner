# Trazabilidad de requisitos

El propietario confirma estos intervalos de la especificación original:

| Serie original | Cantidad | Intervalo |
|---|---:|---|
| Requisitos funcionales | 163 | RF001–RF163 |
| Requisitos no funcionales | 14 | RNF001–RNF014 |
| Reglas de negocio | 15 | RN001–RN015 |

La fuente completa está pendiente de recuperación. Estos intervalos documentan su alcance, no sus enunciados. Los [18 grupos funcionales RF01–RF18 y el resumen no funcional](REQUIREMENTS.md) no sustituyen a los originales. Sin la fuente no se pueden verificar correspondencias semánticas ni cobertura individual.

**Estado común de trazabilidad: pendiente de incorporar y verificar para todas las filas.** Los módulos de la tabla son áreas funcionales, no módulos Gradle adicionales. Los criterios son referencias de aceptación disponibles, no resultados de pruebas.

| Grupo y alcance | Área | Estado en Android | Criterio disponible y referencia |
|---|---|---|---|
| RF01 Semestres, materias y copia | Períodos | Pendiente | Archivar sin pérdida y copiar sin actividades históricas ([datos](DATABASE.md), [pruebas](TESTING.md)). |
| RF02 Ficha de materia | Materias | Pendiente | Incluir abreviatura, color, aula, profesor, parciales y anotaciones ([requisitos](REQUIREMENTS.md), [UI](UI_DESIGN.md)). |
| RF03 Foto y contactos | Profesores | Pendiente | Admitir foto y varios contactos del mismo profesor ([datos](DATABASE.md)). |
| RF04 Horario recurrente y vistas | Horario | Pendiente | Rechazar solapamientos, permitir bloques consecutivos y conservar vigencias ([pruebas](TESTING.md), [UI](UI_DESIGN.md)). |
| RF05 Feriados y excepciones | Motor de calendario | Pendiente | Reprogramar conservando identidad; preguntar qué tareas mover ([datos](DATABASE.md), [ADR 0009](adr/0009-academic-engine.md)). |
| RF06 Eventos unificados | Agenda | Pendiente | Examen con fecha obligatoria; otros eventos admiten vencimiento sin programar ([datos](DATABASE.md), [ADR 0005](adr/0005-unified-events.md)). |
| RF07 Fecha sugerida | Motor de calendario | Pendiente | Encontrar la próxima sesión efectiva; si se elige la clase en curso, mantener la entrega vigente hasta su fin. No mover la fecha manual ([ADR 0009](adr/0009-academic-engine.md), [pruebas](TESTING.md)). |
| RF08 Organización de eventos | Agenda | Pendiente | Subtareas independientes; categorías, anotaciones, adjuntos, búsqueda y filtros ([datos](DATABASE.md), [UI](UI_DESIGN.md)). |
| RF09 Avisos | Notificaciones | Pendiente | Varios avisos, recuperación tras reinicio y manejo de permiso denegado ([pruebas](TESTING.md)). |
| RF10 Inicio, calendario y agenda | Inicio y calendario | Pendiente | Tarjetas configurables y agenda agrupada por vencimiento ([UI](UI_DESIGN.md)). |
| RF11 Incidencias | Asistencia | Pendiente | Registrar incidencias justificables y distinguir estimaciones ([requisitos](REQUIREMENTS.md), [datos](DATABASE.md)). |
| RF12 Grabaciones | Multimedia | Pendiente | Grabar y reproducir AAC en M4A, asociar materia, exportar y eliminar ([requisitos](REQUIREMENTS.md), [pruebas](TESTING.md)). |
| RF13 Respaldo y restauración | Respaldo manual | Pendiente | Restauración con copia preventiva; rechazar corrupción y rutas inseguras ([formato](BACKUP_FORMAT.md), [pruebas](TESTING.md)). |
| RF14 Exportar horario | Exportación | Pendiente | PNG, PDF e ICS válidos; respetar excepciones y zonas ([pruebas](TESTING.md)). |
| RF15 Widgets | Widgets | Pendiente | Próxima clase, pendientes, horario diario y agenda semanal; actualizar tras cambios y reinicio ([requisitos](REQUIREMENTS.md), [pruebas](TESTING.md)). |
| RF16 Tema y colores | Apariencia | Parcial: tema de plantilla según sistema y colores dinámicos en API 31+ | Faltan selección por el usuario, 12 colores y personalizados ([UI](UI_DESIGN.md)). |
| RF17 Preferencias | Configuración | Pendiente | Personalizar horario, idioma, zona, inicio y calendario y conservar preferencias ([UI](UI_DESIGN.md), [pruebas](TESTING.md)). |
| RF18 Asistente y accesibilidad | Interacción | Pendiente | Asistente opcional, deshacer, TalkBack, fuente grande y adaptación de pantalla ([UI](UI_DESIGN.md), [pruebas](TESTING.md)). |

**Cobertura transversal disponible:** los RNF resumidos figuran en [REQUIREMENTS.md](REQUIREMENTS.md); las invariantes temporales y de integridad en [DATABASE.md](DATABASE.md) y [ARCHITECTURE.md](ARCHITECTURE.md). El SQL de referencia y sus pruebas no acreditan la implementación de los grupos en Android.

**Antes de implementar cada módulo:** recuperar la especificación original y su versión, identificadores, enunciados, criterios y relaciones; cotejar los RF, RNF y reglas aplicables con los grupos, ADR y pruebas. Registrar correspondencias, huecos y discrepancias con su fuente y someter las dudas al propietario. Hasta entonces no se puede afirmar cobertura completa ni asignar los originales a grupos concretos.
