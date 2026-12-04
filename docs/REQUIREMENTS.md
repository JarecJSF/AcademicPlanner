# Requisitos consolidados
Android 10+, español e inglés, sin cuenta, Internet, publicidad ni telemetría. Sin sincronización inicial; futura opcional. GPL-3.0-only.

Quedan fuera las calificaciones académicas, las notas numéricas, el cálculo de promedios y los sistemas de evaluación por puntuaciones. Se conservan notas de texto, anotaciones, descripciones, observaciones y comentarios asociados a registros. Los grupos siguientes son requisitos de diseño; su estado se registra en [trazabilidad](REQUIREMENTS_TRACEABILITY.md).

| ID | Requisito |
|---|---|
| RF01 | Crear, activar, archivar y copiar semestres, materias y horarios sin actividades históricas |
| RF02 | Materias con nombre, abreviatura, color, aula, profesor, parciales y notas |
| RF03 | Profesores con foto y múltiples contactos |
| RF04 | Horario recurrente, historial de vigencias, vistas semanal gráfica, diaria y lista; impedir solapamientos |
| RF05 | Feriados manuales, vacaciones, cancelar y reprogramar sesiones; preguntar qué tareas mover |
| RF06 | Tareas, exámenes y recordatorios unificados; exámenes con fecha, otros sin fecha opcional |
| RF07 | Sugerir próxima sesión efectiva o elegir clase actual; la entrega asociada a la clase en curso permanece vigente hasta que finaliza. La fecha manual no se altera |
| RF08 | Subtareas independientes, categorías, notas, adjuntos, búsqueda y filtros |
| RF09 | Avisos múltiples absolutos o relativos; recuperar tras reinicio; permisos contextuales |
| RF10 | Inicio configurable, calendario y agenda agrupada |
| RF11 | Asistencia solo por incidencias justificables; estimaciones identificadas |
| RF12 | Grabar y reproducir M4A AAC, asociar materia, exportar y eliminar |
| RF13 | Respaldo ZIP JSON validado y restauración con copia preventiva |
| RF14 | Exportar horario PNG PDF ICS |
| RF15 | Widgets próxima clase, pendientes, horario diario, agenda semanal |
| RF16 | Tema claro oscuro sistema, dinámico desde Android 12, 12 colores y personalizados |
| RF17 | Personalización de horario, idioma, zona académica, inicio y calendario |
| RF18 | Asistente opcional, deshacer, accesibilidad y diseño adaptable |

RNF: persistencia local, almacenamiento privado, sin cifrado adicional ni contraseña interna inicial, desactivar respaldo automático de Android, sin permiso INTERNET en manifiesto final, migraciones no destructivas, documentación versionada. Permitir exportación mediante selector de archivos del sistema. No prometer exactitud de alarmas si el sistema no concede permisos.

Los 18 grupos anteriores no sustituyen a RF001–RF163, RNF001–RNF014 ni RN001–RN015. La especificación original completa está pendiente de recuperación y cotejo.
