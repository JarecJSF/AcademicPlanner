PRAGMA foreign_keys=ON;
BEGIN;
CREATE TABLE academic_periods (
  id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, timezone TEXT NOT NULL, is_active INTEGER NOT NULL DEFAULT 0 CHECK(is_active IN (0,1)), archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, CHECK(start_date<=end_date), CHECK(is_active=0 OR archived_at IS NULL)
);
CREATE TABLE terms (
  id TEXT PRIMARY KEY NOT NULL, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, name TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, CHECK(start_date<=end_date), UNIQUE(id,period_id)
);
CREATE TABLE subjects (
  id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, short_name TEXT, color INTEGER NOT NULL, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
);
CREATE TABLE teachers (
  id TEXT PRIMARY KEY NOT NULL, first_name TEXT NOT NULL, last_name TEXT, photo_path TEXT, notes TEXT, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
);
CREATE TABLE subject_periods (
  id TEXT PRIMARY KEY NOT NULL, subject_id TEXT NOT NULL REFERENCES subjects(id) ON DELETE RESTRICT, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, teacher_id TEXT REFERENCES teachers(id) ON DELETE SET NULL, default_room TEXT, notes TEXT, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, UNIQUE(subject_id,period_id), UNIQUE(id,period_id)
);
CREATE TABLE subject_terms (
  subject_period_id TEXT NOT NULL, term_id TEXT NOT NULL, period_id TEXT NOT NULL, PRIMARY KEY(subject_period_id,term_id), FOREIGN KEY(subject_period_id,period_id) REFERENCES subject_periods(id,period_id) ON DELETE CASCADE, FOREIGN KEY(term_id,period_id) REFERENCES terms(id,period_id) ON DELETE CASCADE
);
CREATE TABLE teacher_contacts (
  id TEXT PRIMARY KEY NOT NULL, teacher_id TEXT NOT NULL REFERENCES teachers(id) ON DELETE CASCADE, type TEXT NOT NULL CHECK(type IN ('PHONE','EMAIL','ADDRESS','OFFICE_HOURS','WEBSITE','OTHER')), label TEXT, value TEXT NOT NULL
);
CREATE TABLE class_schedules (
  id TEXT PRIMARY KEY NOT NULL, subject_period_id TEXT NOT NULL REFERENCES subject_periods(id) ON DELETE RESTRICT, day_of_week INTEGER NOT NULL CHECK(day_of_week BETWEEN 1 AND 7), start_time INTEGER NOT NULL CHECK(start_time BETWEEN 0 AND 1439), end_time INTEGER NOT NULL CHECK(end_time BETWEEN 1 AND 1440), room_override TEXT, valid_from TEXT NOT NULL, valid_until TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, CHECK(start_time<end_time), CHECK(valid_from<=valid_until), UNIQUE(id,subject_period_id)
);
CREATE TABLE schedule_exceptions (
  id TEXT PRIMARY KEY NOT NULL, schedule_id TEXT NOT NULL REFERENCES class_schedules(id) ON DELETE RESTRICT, original_date TEXT NOT NULL, type TEXT NOT NULL CHECK(type IN ('CANCELLED','RESCHEDULED')), new_date TEXT, new_start_time INTEGER, new_end_time INTEGER, room_override TEXT, allow_holiday INTEGER NOT NULL DEFAULT 0 CHECK(allow_holiday IN (0,1)), notes TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, UNIQUE(schedule_id,original_date), CHECK((type='CANCELLED' AND new_date IS NULL AND new_start_time IS NULL AND new_end_time IS NULL AND allow_holiday=0) OR (type='RESCHEDULED' AND new_date IS NOT NULL AND new_start_time IS NOT NULL AND new_end_time IS NOT NULL AND new_start_time BETWEEN 0 AND 1439 AND new_end_time BETWEEN 1 AND 1440 AND new_start_time<new_end_time))
);
CREATE TABLE holidays (
  id TEXT PRIMARY KEY NOT NULL, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, name TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, CHECK(start_date<=end_date)
);
CREATE TABLE event_categories (
  id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL, color INTEGER, type TEXT CHECK(type IN ('TASK','EXAM','REMINDER'))
);
CREATE TABLE events (
  id TEXT PRIMARY KEY NOT NULL, period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT, subject_period_id TEXT, category_id TEXT REFERENCES event_categories(id) ON DELETE SET NULL, type TEXT NOT NULL CHECK(type IN ('TASK','EXAM','REMINDER')), title TEXT NOT NULL CHECK(length(trim(title))>0), notes TEXT, color INTEGER, due_mode TEXT NOT NULL CHECK(due_mode IN ('CLASS_LINKED','MANUAL','UNSCHEDULED')), due_date TEXT, due_time INTEGER CHECK(due_time BETWEEN 0 AND 1439), schedule_id TEXT, original_date TEXT, completed_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(subject_period_id,period_id) REFERENCES subject_periods(id,period_id) ON DELETE RESTRICT, FOREIGN KEY(schedule_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT, CHECK(type!='EXAM' OR due_date IS NOT NULL), CHECK((due_mode='UNSCHEDULED' AND due_date IS NULL AND due_time IS NULL AND schedule_id IS NULL AND original_date IS NULL) OR (due_mode='MANUAL' AND due_date IS NOT NULL AND schedule_id IS NULL AND original_date IS NULL) OR (due_mode='CLASS_LINKED' AND due_date IS NOT NULL AND due_time IS NOT NULL AND subject_period_id IS NOT NULL AND schedule_id IS NOT NULL AND original_date IS NOT NULL))
);
CREATE TABLE exam_details (
  event_id TEXT PRIMARY KEY NOT NULL REFERENCES events(id) ON DELETE CASCADE, duration_minutes INTEGER CHECK(duration_minutes>0)
);
CREATE TABLE subtasks (
  id TEXT PRIMARY KEY NOT NULL, event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE, title TEXT NOT NULL CHECK(length(trim(title))>0), position INTEGER NOT NULL CHECK(position>=0), completed_at INTEGER
);
CREATE TABLE attachments (
  id TEXT PRIMARY KEY NOT NULL, event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE, relative_path TEXT NOT NULL UNIQUE, display_name TEXT NOT NULL, mime_type TEXT, size_bytes INTEGER NOT NULL CHECK(size_bytes>=0)
);
CREATE TABLE notifications (
  id TEXT PRIMARY KEY NOT NULL, event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE, mode TEXT NOT NULL CHECK(mode IN ('ABSOLUTE','RELATIVE')), absolute_at INTEGER, offset_minutes INTEGER, enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)), CHECK((mode='ABSOLUTE' AND absolute_at IS NOT NULL AND offset_minutes IS NULL) OR (mode='RELATIVE' AND absolute_at IS NULL AND offset_minutes IS NOT NULL AND offset_minutes>=0))
);
CREATE TABLE attendance (
  id TEXT PRIMARY KEY NOT NULL, subject_period_id TEXT NOT NULL REFERENCES subject_periods(id) ON DELETE RESTRICT, schedule_id TEXT, original_date TEXT, incident_date TEXT NOT NULL, type TEXT NOT NULL CHECK(type IN ('ABSENCE','LATE','EARLY_LEAVE')), duration_minutes INTEGER CHECK(duration_minutes>0), excused INTEGER NOT NULL DEFAULT 0 CHECK(excused IN (0,1)), notes TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(schedule_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT, CHECK((schedule_id IS NULL)=(original_date IS NULL))
);
CREATE TABLE recordings (
  id TEXT PRIMARY KEY NOT NULL, subject_period_id TEXT REFERENCES subject_periods(id) ON DELETE RESTRICT, title TEXT NOT NULL, relative_path TEXT NOT NULL UNIQUE, duration_ms INTEGER NOT NULL CHECK(duration_ms>=0), size_bytes INTEGER NOT NULL CHECK(size_bytes>=0), created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
);
CREATE UNIQUE INDEX idx_one_active ON academic_periods(is_active) WHERE is_active=1;
CREATE INDEX idx_terms_period_id ON terms(period_id);
CREATE INDEX idx_subject_periods_period_id ON subject_periods(period_id);
CREATE INDEX idx_subject_periods_teacher_id ON subject_periods(teacher_id);
CREATE INDEX idx_subject_terms_term_id_period_id ON subject_terms(term_id,period_id);
CREATE INDEX idx_subject_terms_subject_period_id_period_id ON subject_terms(subject_period_id,period_id);
CREATE INDEX idx_teacher_contacts_teacher_id ON teacher_contacts(teacher_id);
CREATE INDEX idx_class_schedules_subject_period_id_day_of_week_valid_from_valid_until ON class_schedules(subject_period_id,day_of_week,valid_from,valid_until);
CREATE INDEX idx_holidays_period_id_start_date_end_date ON holidays(period_id,start_date,end_date);
CREATE INDEX idx_events_period_id_due_date_completed_at ON events(period_id,due_date,completed_at);
CREATE INDEX idx_events_subject_period_id_period_id ON events(subject_period_id,period_id);
CREATE INDEX idx_events_schedule_id_subject_period_id ON events(schedule_id,subject_period_id);
CREATE INDEX idx_events_category_id ON events(category_id);
CREATE INDEX idx_subtasks_event_id ON subtasks(event_id);
CREATE INDEX idx_attachments_event_id ON attachments(event_id);
CREATE INDEX idx_notifications_event_id ON notifications(event_id);
CREATE INDEX idx_attendance_subject_period_id_incident_date ON attendance(subject_period_id,incident_date);
CREATE INDEX idx_attendance_schedule_id_subject_period_id ON attendance(schedule_id,subject_period_id);
CREATE INDEX idx_recordings_subject_period_id ON recordings(subject_period_id);
CREATE TRIGGER exam_type_insert BEFORE INSERT ON exam_details WHEN (SELECT type FROM events WHERE id=NEW.event_id)!='EXAM' BEGIN SELECT RAISE(ABORT,'not an exam'); END;
CREATE TRIGGER exam_type_update BEFORE UPDATE OF event_id ON exam_details WHEN (SELECT type FROM events WHERE id=NEW.event_id)!='EXAM' BEGIN SELECT RAISE(ABORT,'not an exam'); END;
CREATE TRIGGER event_type_update BEFORE UPDATE OF type ON events WHEN NEW.type!='EXAM' AND EXISTS(SELECT 1 FROM exam_details WHERE event_id=OLD.id) BEGIN SELECT RAISE(ABORT,'remove exam details first'); END;
CREATE TRIGGER relative_notice_insert BEFORE INSERT ON notifications WHEN NEW.mode='RELATIVE' AND (SELECT due_date FROM events WHERE id=NEW.event_id) IS NULL BEGIN SELECT RAISE(ABORT,'relative notice requires date'); END;
CREATE TRIGGER relative_notice_update BEFORE UPDATE ON notifications WHEN NEW.mode='RELATIVE' AND (SELECT due_date FROM events WHERE id=NEW.event_id) IS NULL BEGIN SELECT RAISE(ABORT,'relative notice requires date'); END;
CREATE TRIGGER unschedule_event BEFORE UPDATE OF due_date ON events WHEN NEW.due_date IS NULL AND EXISTS(SELECT 1 FROM notifications WHERE event_id=OLD.id AND mode='RELATIVE') BEGIN SELECT RAISE(ABORT,'remove relative notices first'); END;
PRAGMA user_version=1;
COMMIT;
