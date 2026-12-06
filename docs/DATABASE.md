# Modelo SQLite v1 — candidato físico

El [DDL](../schema/schema_v1.sql) es la fuente del inventario; la aplicación aún no abre esta BD. La [decisión 0012](adr/0012-relational-candidate.md) relaciona los contratos físicos con la especificación. V1 se refiere al candidato inicial, no a una versión Room ni de producto. Hay 19 tablas académicas exportables y una operativa local.

## Diccionario

Columnas en orden físico: `T` = TEXT, `I` = INTEGER, `?` admite NULL, `*` pertenece a la PK, `=valor` es un DEFAULT. UUID canónicos en minúsculas, fechas locales ISO comprobadas mediante formato y normalización de calendario, instantes Unix en milisegundos, colores ARGB y minutos enteros. Un valor convertible sin pérdida por la afinidad SQLite se comprueba después de la conversión. `completed_at` y `archived_at` nulos significan no completado y no archivado respectivamente.

| Tabla | Columnas |
|---|---|
| `academic_periods` | `id:T*`, `name:T`, `start_date:T`, `end_date:T`, `timezone:T`, `is_active:I=0`, `archived_at:I?`, `created_at:I`, `updated_at:I` |
| `terms` | `id:T*`, `period_id:T`, `name:T`, `start_date:T`, `end_date:T` |
| `subjects` | `id:T*`, `name:T`, `short_name:T?`, `color:I`, `archived_at:I?`, `created_at:I`, `updated_at:I` |
| `teachers` | `id:T*`, `first_name:T`, `last_name:T?`, `photo_path:T?`, `notes:T?`, `archived_at:I?`, `created_at:I`, `updated_at:I` |
| `subject_periods` | `id:T*`, `subject_id:T`, `period_id:T`, `teacher_id:T?`, `teacher_snapshot_id:T?`, `subject_name:T`, `short_name:T?`, `color:I`, `teacher_name:T?`, `default_room:T?`, `notes:T?`, `archived_at:I?`, `created_at:I`, `updated_at:I` |
| `subject_terms` | `subject_period_id:T*`, `term_id:T*`, `period_id:T` |
| `teacher_contacts` | `id:T*`, `teacher_id:T`, `type:T`, `label:T?`, `value:T` |
| `class_schedules` | `id:T*`, `subject_period_id:T`, `day_of_week:I`, `start_time:I`, `end_time:I`, `room_override:T?`, `valid_from:T`, `valid_until:T`, `previous_version_id:T?`, `created_at:I`, `updated_at:I` |
| `schedule_exceptions` | `id:T*`, `schedule_id:T`, `original_date:T`, `type:T`, `new_date:T?`, `new_start_time:I?`, `new_end_time:I?`, `room_override:T?`, `allow_holiday:I=0`, `notes:T?`, `created_at:I`, `updated_at:I` |
| `holidays` | `id:T*`, `period_id:T`, `name:T`, `start_date:T`, `end_date:T`, `created_at:I`, `updated_at:I` |
| `event_categories` | `id:T*`, `name:T`, `color:I?`, `type:T?` |
| `events` | `id:T*`, `period_id:T`, `subject_period_id:T?`, `category_id:T?`, `type:T`, `title:T`, `description:T?`, `notes:T?`, `color:I?`, `due_mode:T`, `due_date:T?`, `due_time:I?`, `schedule_id:T?`, `original_date:T?`, `linked_due_at:I?`, `completed_at:I?`, `created_at:I`, `updated_at:I` |
| `exam_details` | `event_id:T*`, `duration_minutes:I?`, `syllabus:T?` |
| `subtasks` | `id:T*`, `event_id:T`, `title:T`, `position:I`, `completed_at:I?` |
| `attachments` | `id:T*`, `event_id:T`, `relative_path:T`, `display_name:T`, `mime_type:T?`, `size_bytes:I` |
| `attendance` | `id:T*`, `subject_period_id:T`, `schedule_id:T?`, `original_date:T?`, `incident_date:T`, `incident_time:I?`, `type:T`, `duration_minutes:I?`, `excused:I=0`, `notes:T?`, `created_at:I`, `updated_at:I` |
| `recordings` | `id:T*`, `subject_period_id:T?`, `title:T`, `relative_path:T`, `duration_ms:I`, `size_bytes:I`, `created_at:I`, `updated_at:I` |
| `event_notifications` | `id:T*`, `event_id:T`, `mode:T`, `amount:I?`, `local_time:I?`, `absolute_at:I?`, `enabled:I=1`, `resolution:T='AUTOMATIC'`, `resolution_date:T?`, `resolution_time:I?`, `resolution_zone:T?`, `resolved_at:I?` |
| `class_notification_rules` | `id:T*`, `schedule_id:T`, `advance_minutes:I`, `enabled:I=1` |
| `external_operations` | `id:T*`, `kind:T`, `target_key:T`, `generation:I`, `payload:T`, `created_at:I`, `completed_at:I?` |

## Relaciones y borrado

Cada enlace es una FK real. La opcionalidad indicada es la general de la tabla; por ejemplo, la oferta del evento solo es opcional para recordatorios. `external_operations` carece deliberadamente de FK académica. Todas las FK usan ON UPDATE NO ACTION.

```mermaid
erDiagram
    external_operations
    academic_periods ||--o{ terms : "period_id"
    teachers |o--o{ subject_periods : "teacher_id"
    academic_periods ||--o{ subject_periods : "period_id"
    subjects ||--o{ subject_periods : "subject_id"
    terms ||--o{ subject_terms : "term_id,period_id"
    subject_periods ||--o{ subject_terms : "subject_period_id,period_id"
    teachers ||--o{ teacher_contacts : "teacher_id"
    class_schedules |o--o| class_schedules : "previous_version_id,subject_period_id"
    subject_periods ||--o{ class_schedules : "subject_period_id"
    class_schedules ||--o{ schedule_exceptions : "schedule_id"
    academic_periods ||--o{ holidays : "period_id"
    class_schedules |o--o{ events : "schedule_id,subject_period_id"
    subject_periods |o--o{ events : "subject_period_id,period_id"
    event_categories |o--o{ events : "category_id"
    academic_periods ||--o{ events : "period_id"
    events ||--o| exam_details : "event_id"
    events ||--o{ subtasks : "event_id"
    events ||--o{ attachments : "event_id"
    class_schedules |o--o{ attendance : "schedule_id,subject_period_id"
    subject_periods ||--o{ attendance : "subject_period_id"
    subject_periods |o--o{ recordings : "subject_period_id"
    events ||--o{ event_notifications : "event_id"
    class_schedules ||--o{ class_notification_rules : "schedule_id"
```

| Hija | Padre | ON DELETE |
|---|---|---|
| `terms(period_id)` | `academic_periods(id)` | RESTRICT |
| `subject_periods(teacher_id)` | `teachers(id)` | SET NULL |
| `subject_periods(period_id)` | `academic_periods(id)` | RESTRICT |
| `subject_periods(subject_id)` | `subjects(id)` | RESTRICT |
| `subject_terms(term_id,period_id)` | `terms(id,period_id)` | CASCADE |
| `subject_terms(subject_period_id,period_id)` | `subject_periods(id,period_id)` | CASCADE |
| `teacher_contacts(teacher_id)` | `teachers(id)` | CASCADE |
| `class_schedules(previous_version_id,subject_period_id)` | `class_schedules(id,subject_period_id)` | RESTRICT |
| `class_schedules(subject_period_id)` | `subject_periods(id)` | RESTRICT |
| `schedule_exceptions(schedule_id)` | `class_schedules(id)` | RESTRICT |
| `holidays(period_id)` | `academic_periods(id)` | RESTRICT |
| `events(schedule_id,subject_period_id)` | `class_schedules(id,subject_period_id)` | RESTRICT |
| `events(subject_period_id,period_id)` | `subject_periods(id,period_id)` | RESTRICT |
| `events(category_id)` | `event_categories(id)` | SET NULL |
| `events(period_id)` | `academic_periods(id)` | RESTRICT |
| `exam_details(event_id)` | `events(id)` | CASCADE |
| `subtasks(event_id)` | `events(id)` | CASCADE |
| `attachments(event_id)` | `events(id)` | CASCADE |
| `attendance(schedule_id,subject_period_id)` | `class_schedules(id,subject_period_id)` | RESTRICT |
| `attendance(subject_period_id)` | `subject_periods(id)` | RESTRICT |
| `recordings(subject_period_id)` | `subject_periods(id)` | RESTRICT |
| `event_notifications(event_id)` | `events(id)` | CASCADE |
| `class_notification_rules(schedule_id)` | `class_schedules(id)` | RESTRICT |

## Invariantes y responsabilidades

- **Períodos y ofertas:** a lo sumo un período activo; puede no haber ninguno. Un archivado no puede estar activo. Subdivisiones, feriados y vigencias deben caber en el período incluso al reducir sus fechas. La clave compuesta del vínculo oferta–subdivisión evita cruzar períodos. Restaurar quita la marca de archivo, no recrea hijos. Copiar estructura crea nuevas ofertas, bloques y relaciones con fechas revisadas, nunca actividades anteriores. Dominio comprueba elegibilidad para nuevas altas en contextos archivados, confirma borrados y conserva historial.
- **Materia y profesor:** usar los atributos de la oferta para presentar su historia y para herencia de color; `events.color` no nulo prevalece. Los datos globales sirven de valores iniciales. El profesor vivo puede desaparecer: `teacher_id` pasa a NULL y sobreviven `teacher_snapshot_id` y `teacher_name`. Sin profesor no se inventa identidad. El dominio toma la instantánea al crear la oferta y exige acción explícita para corregirla; una FK no acredita consentimiento.
- **Horario:** una fila por bloque/día. Elegir varios días es una sola operación de dominio con varias filas. Una versión sucesora tiene nuevo UUID, misma oferta, predecesor único y vigencia posterior, sin solape con su predecesor. La inserción exige el predecesor ya presente al evaluar cada fila, también en inserciones múltiples; la filiación es inmutable. No se necesita recorrido recursivo para descartar ciclos. Conservar el pasado. Acortar una vigencia exige revisar primero excepciones, incidencias y tareas afectadas. Mover referencias futuras a la nueva versión solo por operación explícita; no reescribir la historia en masa. La sesión es `(schedule_id, original_date)`, no el día del traslado. SQL comprueba día de semana y vigencia nominal de las referencias. Si se restaura o traslada una clase, el motor revisará feriados, autorización `allow_holiday`, cancelaciones, fin del período y conflictos efectivos en todos los períodos relevantes. Intervalos consecutivos no se solapan: A.inicio < B.fin y A.fin > B.inicio. Lectura, validación y escritura serializadas.
- **Actividades:** `HOMEWORK`, `EXAM`, `REMINDER`. Solo la tarea admite `CLASS_LINKED`; requiere oferta, bloque, fecha original, vencimiento local con minuto e instante `linked_due_at`. El dominio mantiene coherentes estas representaciones en la zona académica: p. ej., sesión hasta 1440 el martes → miércoles 00:00 como fin efectivo, conservando martes como identidad original. `MANUAL` no conserva un vínculo, `UNSCHEDULED` no guarda fecha ni hora. Una entrega sin hora vence al finalizar el día académico, sin persistir una hora artificial. Las subtareas se completan por separado. Solo un examen admite detalle opcional. Buscar en `title`, `description` y `notes`; `syllabus` pertenece al examen. Ni la clasificación temporal dinámica ni los porcentajes se almacenan.
- **Avisos de actividad:** `CALENDAR_DAYS` = cantidad de días y hora civil; `EXACT_HOURS` y `EXACT_MINUTES` = cantidad en la unidad elegida; `ABSOLUTE` = instante independiente. Los triggers protegen creación, cambio de propietario/modo y retirada de precisión del vencimiento. Dominio presenta la revisión antes de modificar fecha/hora en la misma transacción. `enabled` es independiente de `resolution`: `AUTOMATIC` aplica solo si el cálculo es unívoco; `REVIEW` no se programa; `EXPLICIT` conserva fecha, minuto y zona de la entrada ambigua/inexistente y el instante elegido. Al cambiar la referencia, zona o parámetros, invalidar la resolución que ya no corresponda y revisar avisos pasados. No inferir elección explícita de un desfase por defecto. El preajuste de un día a las 10:00 es una preferencia, no una fila forzosa.
- **Avisos de clase:** cero o más reglas por versión de bloque, anticipo entero ≥0 respecto al inicio efectivo. En una transacción, cerrar versión, insertar sucesora y copiar reglas conservando configuración con nuevos UUID; registrar reconciliación de antiguas y nuevas. Usar como destino estable `(rule_id,schedule_id,original_date)` incluso tras traslado; una cancelación afecta solo a esa ocurrencia. Conservar reglas históricas. Sin personalización por sesión, eventos ficticios ni preajuste de actividades. El motor expande un horizonte finito, no una tabla de todas las sesiones.
- **Incidencias:** fecha real y minuto efectivo opcional; `NULL` no es 00:00. El registro puede no identificar sesión; si lo hace, la FK compuesta valida la oferta. Contar por oferta, período, tipo y justificación. `created_at` es auditoría; no inferir asistencia de un conjunto vacío.
- **Multimedia:** namespaces privados separados, rutas relativas únicas en cada uno, sin componentes `.`/`..`, separadores alternativos ni rutas absolutas. El servicio debe resolver dentro de la raíz privada, rechazar enlaces/escapes y verificar bytes, metadatos y tipo real (grabaciones M4A/AAC). Una copia opcional de adjunto crea UUID, ruta y contenido independientes. La cascada elimina metadatos, no bytes.

### Transacciones de edición temporal

Antes de editar el padre, pasar las resoluciones explícitas afectadas a `REVIEW`, poniendo a NULL los cuatro campos de elección; conservar `enabled`. En la misma transacción cambiar la referencia y registrar los efectos que haya que reconciliar. Si falla un paso, revertir **toda** la transacción: `RAISE(ABORT)` por sí solo revierte la sentencia. El dominio puede registrar después una elección nueva y válida, no reutilizar los valores descartados.

Cambiar la fecha o el período de referencia afecta a todos los relativos explícitos; cambiar solo minuto de entrega o instante vinculado afecta a horas y minutos exactos, no a días naturales con hora propia. Cambiar zona del período requiere revisar los relativos explícitos del período. Cambiar propietario, modo, cantidad u hora local del propio aviso tampoco permite arrastrar la elección anterior. Los absolutos no usan esta resolución ni cambian de instante al editar la entrega. SQL no verifica reglas IANA, calcula DST ni ejecuta el consumidor.

## Operaciones externas y recuperación

`external_operations` es un registro local de comandos, no una segunda fuente de verdad. En la misma transacción que cambia los datos, capturar destino y parámetros **antes** de eliminar padres y agregar una orden con UUID estable, clave de destino con namespace, generación creciente por destino y carga validada por tipo. La purga ordinaria solo permite borrar un comando completado si existe otro de generación superior para el mismo destino. El último queda como marca de generación incluso tras su acuse. Reemplazar coordinadamente todo el almacén durante una restauración es una operación distinta. Un reintento de la misma petición reconoce su UUID y contenido; no emite una nueva generación. `completed_at IS NULL` indica pendiente. La carga y la identidad no son editables; una orden pendiente no se purga ni se revoca un acuse. No usar `INSERT OR REPLACE` para cambiar identidades ni saltar estos contratos.

| Tipo | Clave y contenido necesarios | Aplicación idempotente futura |
|---|---|---|
| RECONCILE_ALARM | UUID de aviso de evento o tupla completa de ocurrencia de clase, identidad Android reproducible y acción deseada | Serializar por destino, releer estado académico y generación más reciente antes de actuar. Retirar aun si el propietario ya no existe. Mantener inventario de destinos vigentes hasta su cancelación. Registrar éxito después del efecto; reintentar el mismo destino tras caída. |
| COPY_FILE | UUID/ruta privada de destino nunca reutilizada, origen preparado y huella verificada | Preparar bytes antes de confirmar metadatos; conservar staging hasta publicar y validar copia. Si el archivo ya coincide, no volver a copiar. Un fallo anterior al commit deja como máximo staging sin referencia. |
| REMOVE_FILE | Identidad de archivo, ruta, generación del almacén y huella esperada | Tras commit, verificar que ya no tiene referencias y que no se sustituyó el contenido; ausencia cuenta como éxito. No borrar por nombre sin esas comprobaciones. |
| APPLY_PREFERENCES | Generación y conjunto de preferencias validado | Aplicar por generación; repetir no duplica efectos. En restauración la coordinación vive fuera de la BD sustituida. |

El consumidor futuro debe serializar efectos y recuperación para impedir que una orden vieja finalice después de otra nueva. Las operaciones obsoletas se reconocen como superadas antes del acuse. No se promete ejecución exactamente una vez. En restauración, aislar consumidores y usar el [diario externo al almacén reemplazado](BACKUP_FORMAT.md); las operaciones locales **no** se importan. Ni trabajadores ni sistema de archivos transaccional están implementados.

## Índices y paridad pendiente

Se mantienen PK, índices únicos compuestos requeridos por las FK, índices de acceso por oferta/fecha y único parcial del período activo. Se sustituyó el índice por propietario de aviso y se añadieron `idx_class_rules_schedule` (FK y reglas por bloque), `idx_exception_destination` (fecha de traslados) e `idx_operations_pending` (pendientes en orden de creación). `EXPLAIN QUERY PLAN` en escritorio eligió búsqueda por bloque y por destino reprogramado, y recorrido del índice parcial de pendientes sin ordenar toda la cola; la consulta de traslados escaneaba la tabla anterior. No se añadieron índices especulativos de agenda ni una caché de instantes calculados.

Room deberá reproducir defaults, afinidades, FK compuestas, CHECK, triggers e índices parciales tanto en creación como en migración. No asumir equivalencia por anotaciones; exportar esquemas y comparar catálogo y comportamiento en API 29 y una API reciente. Sin `STRICT`, extensiones cargables ni funciones de aplicación para abrir la base. Validar con `ZoneId` y reloj del período en dominio. No usar migraciones destructivas en versiones distribuidas.

## Catálogo de restricciones e índices

Cada PK y cada UNIQUE se apoya en un índice implícito. El catálogo siguiente identifica las claves únicas **además de la PK**, los índices declarados y los triggers por tabla. Los predicados y columnas de cada índice nombrado se encuentran en el DDL. Sin vistas ni tablas auxiliares internas en esta creación.

| Tabla | UNIQUE adicionales | Índices explícitos | Triggers | CHECK |
|---|---|---|---|---:|
| `academic_periods` | — | `idx_one_active` | `academic_periods_stable_id`, `period_preserve_ranges`, `period_resolution_zone` | 12 |
| `terms` | `id,period_id` | `idx_terms_period_id` | `terms_insert_guard`, `terms_stable_id`, `terms_update_guard` | 5 |
| `subjects` | — | — | `subjects_stable_id` | 7 |
| `teachers` | `photo_path` | — | `teachers_stable_id` | 9 |
| `subject_periods` | `id,period_id`, `subject_id,period_id` | `idx_subject_periods_teacher_id`, `idx_subject_periods_period_id` | `offer_identity`, `subject_periods_stable_id` | 13 |
| `subject_terms` | — | `idx_subject_terms_subject_period_id_period_id`, `idx_subject_terms_term_id_period_id` | — | 0 |
| `teacher_contacts` | — | `idx_teacher_contacts_teacher_id` | `teacher_contacts_stable_id` | 4 |
| `class_schedules` | `id,subject_period_id`, `previous_version_id` | `idx_class_schedules_subject_period_id_day_of_week_valid_from_valid_until` | `class_schedules_insert_guard`, `class_schedules_stable_id`, `class_schedules_update_guard`, `schedule_identity`, `schedule_preserve_sessions`, `version_bounds`, `version_order` | 15 |
| `schedule_exceptions` | `schedule_id,original_date` | `idx_exception_destination` | `exception_identity`, `schedule_exceptions_insert_guard`, `schedule_exceptions_insert_guard_new_date`, `schedule_exceptions_stable_id`, `schedule_exceptions_update_guard_new_date` | 13 |
| `holidays` | — | `idx_holidays_period_id_start_date_end_date` | `holidays_insert_guard`, `holidays_stable_id`, `holidays_update_guard` | 7 |
| `event_categories` | — | — | `category_preserve_type`, `event_categories_stable_id` | 4 |
| `events` | — | `idx_events_category_id`, `idx_events_schedule_id_subject_period_id`, `idx_events_subject_period_id_period_id`, `idx_events_period_id_due_date_completed_at` | `event_preserve_notices`, `event_resolution_reference`, `event_type_update`, `events_insert_guard`, `events_insert_guard_category_id`, `events_stable_id`, `events_update_guard`, `events_update_guard_category_id` | 20 |
| `exam_details` | — | — | `exam_type_insert`, `exam_type_update` | 3 |
| `subtasks` | — | `idx_subtasks_event_id` | `subtasks_stable_id` | 5 |
| `attachments` | `relative_path` | `idx_attachments_event_id` | `attachments_stable_id` | 7 |
| `attendance` | — | `idx_attendance_schedule_id_subject_period_id`, `idx_attendance_subject_period_id_incident_date` | `attendance_insert_guard`, `attendance_stable_id`, `attendance_update_guard` | 14 |
| `recordings` | `relative_path` | `idx_recordings_subject_period_id` | `recordings_stable_id` | 10 |
| `event_notifications` | — | `idx_event_notifications_event_id` | `event_notifications_insert_guard`, `event_notifications_stable_id`, `event_notifications_update_guard`, `notice_resolution_inputs` | 23 |
| `class_notification_rules` | — | `idx_class_rules_schedule` | `class_notification_rules_stable_id`, `class_rule_owner` | 5 |
| `external_operations` | `target_key,generation` | `idx_operations_pending` | `operation_ack_once`, `operation_generation`, `operation_immutable`, `operation_keep_pending` | 9 |
