# Esquema v1 — candidato consolidado

18 tablas recuperadas del diseño previo; columnas no recuperadas se reconstruyeron. SQL de referencia, no esquema exportado por Room. UUID TEXT en producción; fechas ISO, minutos 0–1440 (1440 solo fin), instantes Unix ms, colores ARGB. completed_at representa estado; archived_at sustituye is_archived.

## Diccionario físico

El archivo de referencia es `schema/schema_v1.sql`; `schema/test_schema.py` comprueba un subconjunto de sus restricciones en SQLite en memoria. La aplicación aún no usa Room: faltan entidades, DAO, esquemas exportados, migraciones y verificación de paridad. La versión SQL v1 es independiente de la versión de aplicación `0.1.0-dev`.

### academic_periods
```sql
id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, timezone TEXT NOT NULL, is_active INTEGER NOT NULL DEFAULT 0 CHECK(is_active IN (0,1)), archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, CHECK(start_date<=end_date), CHECK(is_active=0 OR archived_at IS NULL)
```

### terms
```sql
id TEXT PRIMARY KEY NOT NULL, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, name TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, CHECK(start_date<=end_date), UNIQUE(id,period_id)
```

### subjects
```sql
id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, short_name TEXT, color INTEGER NOT NULL, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
```

### teachers
```sql
id TEXT PRIMARY KEY NOT NULL, first_name TEXT NOT NULL, last_name TEXT, photo_path TEXT, notes TEXT, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
```

### subject_periods
```sql
id TEXT PRIMARY KEY NOT NULL, subject_id TEXT NOT NULL REFERENCES subjects(id) ON DELETE RESTRICT, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, teacher_id TEXT REFERENCES teachers(id) ON DELETE SET NULL, default_room TEXT, notes TEXT, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, UNIQUE(subject_id,period_id), UNIQUE(id,period_id)
```

### subject_terms
```sql
subject_period_id TEXT NOT NULL, term_id TEXT NOT NULL, period_id TEXT NOT NULL, PRIMARY KEY(subject_period_id,term_id), FOREIGN KEY(subject_period_id,period_id) REFERENCES subject_periods(id,period_id) ON DELETE CASCADE, FOREIGN KEY(term_id,period_id) REFERENCES terms(id,period_id) ON DELETE CASCADE
```

### teacher_contacts
```sql
id TEXT PRIMARY KEY NOT NULL, teacher_id TEXT NOT NULL REFERENCES teachers(id) ON DELETE CASCADE, type TEXT NOT NULL CHECK(type IN ('PHONE','EMAIL','ADDRESS','OFFICE_HOURS','WEBSITE','OTHER')), label TEXT, value TEXT NOT NULL
```

### class_schedules
```sql
id TEXT PRIMARY KEY NOT NULL, subject_period_id TEXT NOT NULL REFERENCES subject_periods(id) ON DELETE RESTRICT, day_of_week INTEGER NOT NULL CHECK(day_of_week BETWEEN 1 AND 7), start_time INTEGER NOT NULL CHECK(start_time BETWEEN 0 AND 1439), end_time INTEGER NOT NULL CHECK(end_time BETWEEN 1 AND 1440), room_override TEXT, valid_from TEXT NOT NULL, valid_until TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, CHECK(start_time<end_time), CHECK(valid_from<=valid_until), UNIQUE(id,subject_period_id)
```

### schedule_exceptions
```sql
id TEXT PRIMARY KEY NOT NULL, schedule_id TEXT NOT NULL REFERENCES class_schedules(id) ON DELETE RESTRICT, original_date TEXT NOT NULL, type TEXT NOT NULL CHECK(type IN ('CANCELLED','RESCHEDULED')), new_date TEXT, new_start_time INTEGER, new_end_time INTEGER, room_override TEXT, allow_holiday INTEGER NOT NULL DEFAULT 0 CHECK(allow_holiday IN (0,1)), notes TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, UNIQUE(schedule_id,original_date), CHECK((type='CANCELLED' AND new_date IS NULL AND new_start_time IS NULL AND new_end_time IS NULL AND allow_holiday=0) OR (type='RESCHEDULED' AND new_date IS NOT NULL AND new_start_time IS NOT NULL AND new_end_time IS NOT NULL AND new_start_time BETWEEN 0 AND 1439 AND new_end_time BETWEEN 1 AND 1440 AND new_start_time<new_end_time))
```

### holidays
```sql
id TEXT PRIMARY KEY NOT NULL, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, name TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, CHECK(start_date<=end_date)
```

### event_categories
```sql
id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, color INTEGER, type TEXT CHECK(type IN ('TASK','EXAM','REMINDER'))
```

### events
```sql
id TEXT PRIMARY KEY NOT NULL, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, subject_period_id TEXT, category_id TEXT REFERENCES event_categories(id) ON DELETE SET NULL, type TEXT NOT NULL CHECK(type IN ('TASK','EXAM','REMINDER')), title TEXT NOT NULL CHECK(length(trim(title))>0), notes TEXT, color INTEGER, due_mode TEXT NOT NULL CHECK(due_mode IN ('CLASS_LINKED','MANUAL','UNSCHEDULED')), due_date TEXT, due_time INTEGER CHECK(due_time BETWEEN 0 AND 1439), schedule_id TEXT, original_date TEXT, completed_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(subject_period_id,period_id) REFERENCES subject_periods(id,period_id) ON DELETE RESTRICT, FOREIGN KEY(schedule_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT, CHECK(type!='EXAM' OR due_date IS NOT NULL), CHECK((due_mode='UNSCHEDULED' AND due_date IS NULL AND due_time IS NULL AND schedule_id IS NULL AND original_date IS NULL) OR (due_mode='MANUAL' AND due_date IS NOT NULL AND schedule_id IS NULL AND original_date IS NULL) OR (due_mode='CLASS_LINKED' AND due_date IS NOT NULL AND due_time IS NOT NULL AND subject_period_id IS NOT NULL AND schedule_id IS NOT NULL AND original_date IS NOT NULL))
```

### exam_details
```sql
event_id TEXT PRIMARY KEY NOT NULL REFERENCES events(id) ON DELETE CASCADE, duration_minutes INTEGER CHECK(duration_minutes>0)
```

### subtasks
```sql
id TEXT PRIMARY KEY NOT NULL, event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE, title TEXT NOT NULL CHECK(length(trim(title))>0), position INTEGER NOT NULL CHECK(position>=0), completed_at INTEGER
```

### attachments
```sql
id TEXT PRIMARY KEY NOT NULL, event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE, relative_path TEXT NOT NULL UNIQUE, display_name TEXT NOT NULL, mime_type TEXT, size_bytes INTEGER NOT NULL CHECK(size_bytes>=0)
```

### notifications
```sql
id TEXT PRIMARY KEY NOT NULL, event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE, mode TEXT NOT NULL CHECK(mode IN ('ABSOLUTE','RELATIVE')), absolute_at INTEGER, offset_minutes INTEGER, enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)), CHECK((mode='ABSOLUTE' AND absolute_at IS NOT NULL AND offset_minutes IS NULL) OR (mode='RELATIVE' AND absolute_at IS NULL AND offset_minutes IS NOT NULL AND offset_minutes>=0))
```

### attendance
```sql
id TEXT PRIMARY KEY NOT NULL, subject_period_id TEXT NOT NULL REFERENCES subject_periods(id) ON DELETE RESTRICT, schedule_id TEXT, original_date TEXT, incident_date TEXT NOT NULL, type TEXT NOT NULL CHECK(type IN ('ABSENCE','LATE','EARLY_LEAVE')), duration_minutes INTEGER CHECK(duration_minutes>0), excused INTEGER NOT NULL DEFAULT 0 CHECK(excused IN (0,1)), notes TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(schedule_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT, CHECK((schedule_id IS NULL)=(original_date IS NULL))
```

### recordings
```sql
id TEXT PRIMARY KEY NOT NULL, subject_period_id TEXT REFERENCES subject_periods(id) ON DELETE RESTRICT, title TEXT NOT NULL, relative_path TEXT NOT NULL UNIQUE, duration_ms INTEGER NOT NULL CHECK(duration_ms>=0), size_bytes INTEGER NOT NULL CHECK(size_bytes>=0), created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
```
## Invariantes del servicio
Validar UUID, fechas reales ISO, ZoneId, nombres no vacíos, rutas relativas seguras, categorías compatibles, pertenencia de términos y vigencias al semestre. Identidad de sesión: schedule_id + original_date; validar día y vigencia original. Reprogramar conserva identidad; si se mantiene fecha de una tarea afectada, convertirla a MANUAL y quitar vínculo. No modificar entregas silenciosamente. Conflictos: comparar sesiones efectivas con inicio A < fin B y fin A > inicio B; incluir excepciones y todos los períodos relevantes; validar también al quitar feriados o restaurar clases. Ejecutar lectura, validación y escritura en una transacción serializada. No guardar conflictos. El SQL no implementa estas reglas temporales complejas.

Si el usuario selecciona una clase en curso, la entrega asociada permanece vigente hasta la finalización de esa clase ([decisión aprobada](adr/0009-academic-engine.md)). Una fecha sin hora vence al finalizar el día académico. La hora local del aviso por días naturales no es hora de entrega ni referencia para un anticipo exacto.
Room no genera automáticamente todos los CHECK, triggers e índices parciales de este SQL: adaptar con migraciones/callbacks y pruebas de paridad; no afirmar equivalencia todavía.

## Deuda física antes de implementar Room

| Contrato vigente | Limitación del SQL candidato y riesgo | Validación futura |
|---|---|---|
| RF-111: fecha obligatoria y hora efectiva opcional | `attendance.incident_date` existe, pero no hay minuto efectivo opcional. `created_at` registra la creación y no sirve como hora del hecho. | Diseñar la adaptación del SQL y de Room; distinguir ausencia de hora, medianoche y hora distinta de la creación. |
| RF-131: avisos de clases | `notifications.event_id` es obligatorio y apunta a `events`. Una sesión no es un evento ficticio. No está decidida la representación física; no basta con permitir un valor nulo. | Diseñar la relación con la sesión (bloque + fecha original); comprobar vigencias, feriados, excepciones, fin del período y reconciliación sin duplicados tras reinicio o traslado. |
| RF-011 y RN-010: archivar, restaurar y proteger históricos | `archived_at`, `RESTRICT`, `SET NULL` y cascadas específicas no implementan por sí solos la confirmación ni la política de eliminación. | Inventariar dependencias antes de borrar; probar cancelación, rechazo por referencias, restauración y operaciones transaccionales. No generalizar cascadas. |
| RF-050, RF-057 y RF-088: descripción, anotaciones, temario y copias | `events.notes` no establece si todos los textos se distinguen ni cómo se buscan. Las rutas de adjunto son únicas; duplicar una fila no resuelve su ciclo de vida. | Definir representación y búsquedas sin pérdida; probar IDs y auditoría nuevos, copia opcional de archivos, avisos revisados y reversión sin alterar el original. |
| RN-006, RN-008 y límites del calendario | `completed_at`, color opcional y fechas permiten representar datos, pero no calculan el estado temporal, la herencia visual ni la próxima sesión válida. | Probar el motor con reloj y zona del período, cambio de color de materia y personalización de actividad; no persistir un estado «vencida» obsoleto. |
| RF-022 y RF-031: selección múltiple y franja visible | Cada bloque tiene un solo `day_of_week`; la selección de varios días es una operación del servicio, no una lista ya persistida por esa columna. Las preferencias visuales no son las horas del bloque. | Resolver y probar la escritura consistente de los días elegidos y mantener el rango visible en preferencias. |
| RF-036: traslado a un feriado | `allow_holiday` representa una excepción permitida, pero no obtiene consentimiento ni comprueba que el destino sea válido. | Validar destino, autorización y conflictos antes de confirmar la reprogramación y reconciliar sus efectos. |

RF-116 se calcula sobre incidencias, sin crear presencias ni inventar denominadores. El resumen por materia, período, tipo y justificación no requiere porcentajes. El diccionario anterior describe el archivo **actual**; esta deuda no es una migración aprobada ni ejecutada.

Para la [política temporal aprobada](REQUIREMENTS.md#politica-avisos), quedan estos contratos de persistencia y servicio. No fijan columnas, tablas, restricciones ni migraciones definitivas.

| Requisito y contrato | Limitación actual y riesgo | Validación futura |
|---|---|---|
| RF-127–RF-129, RF-159: conservar modalidad, cantidad y hora local del aviso civil | `RELATIVE` con `offset_minutes` no distingue días naturales, horas y minutos elegidos. Convertir todo a minutos pierde la intención al editar o cambiar de zona. | Guardar, releer y recalcular las cuatro modalidades; contrastar preajuste y personalización con los escenarios A, H, I y J. |
| EXT-AGE-001, RF-133, RN-011: revisar los avisos afectados antes de retirar fecha u hora | Los triggers de avisos relativos exigen fecha; `unschedule_event` impide quitarla si quedan relativos. No distinguen anticipos que requieren hora ni realizan la revisión: podrían persistir anticipos inválidos. | Quitar hora o fecha, cancelar la edición y repetir con eliminación o sustitución explícita; verificar atomicidad y conservación de absolutos (B–E). |
| RF-129, RF-130, RF-132, RF-135: conservar instante absoluto, identidad, modalidad, parámetros y habilitación por aviso | `id`, `absolute_at` y `enabled` permiten representar parte del contrato, pero no garantizan conservar instantes al editar ni reconciliar alarmas por identidad. Riesgo de duplicar o reactivar un aviso. | Variar la zona, editar un aviso entre varios y reiniciar dos veces; verificar identidades, instantes y habilitación, también tras restaurar un respaldo (G–I, L). |
| RF-128, RN-006: distinguir aviso pendiente de resolución, pasado y vencimiento de la actividad | Un desplazamiento o instante no indica cómo se resolvió una hora ambigua ni expresa una hora inexistente pendiente de revisión. Riesgo de disparo silencioso o de marcar vencida una actividad vigente. | Comprobar F y J con reloj controlado; revisar tras cambio de zona sin emitir avisos inválidos. |

Antes de adoptar Room, contrastar estas adaptaciones con los [escenarios A–L](TESTING.md#aceptacion-avisos), las pruebas de paridad SQLite/Room y la compatibilidad del respaldo si cambia su representación.
