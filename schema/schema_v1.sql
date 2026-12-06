-- Initial candidate; not an Android migration. Enable foreign keys on every connection.
PRAGMA foreign_keys=ON;
BEGIN;

CREATE TABLE academic_periods (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    name TEXT NOT NULL CHECK(typeof(name)='text' AND instr(name,char(0))=0 AND length(trim(name))>0),
    start_date TEXT NOT NULL CHECK(length(start_date)=10 AND instr(start_date,char(0))=0
        AND start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(start_date, '+0 days') IS start_date),
    end_date TEXT NOT NULL CHECK(length(end_date)=10 AND instr(end_date,char(0))=0
        AND end_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(end_date, '+0 days') IS end_date),
    timezone TEXT NOT NULL CHECK(typeof(timezone)='text' AND instr(timezone,char(0))=0 AND length(trim(timezone))>0),
    is_active INTEGER NOT NULL DEFAULT 0 CHECK(is_active IN (0,1)) CHECK(typeof(is_active)='integer'),
    archived_at INTEGER CHECK(archived_at IS NULL OR typeof(archived_at)='integer'),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    CHECK(start_date<=end_date),
    CHECK(is_active=0 OR archived_at IS NULL)
);

CREATE TABLE terms (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT,
    name TEXT NOT NULL CHECK(typeof(name)='text' AND instr(name,char(0))=0 AND length(trim(name))>0),
    start_date TEXT NOT NULL CHECK(length(start_date)=10 AND instr(start_date,char(0))=0
        AND start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(start_date, '+0 days') IS start_date),
    end_date TEXT NOT NULL CHECK(length(end_date)=10 AND instr(end_date,char(0))=0
        AND end_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(end_date, '+0 days') IS end_date),
    CHECK(start_date<=end_date),
    UNIQUE(id,period_id)
);

CREATE TABLE subjects (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    name TEXT NOT NULL CHECK(typeof(name)='text' AND instr(name,char(0))=0 AND length(trim(name))>0),
    short_name TEXT CHECK(short_name IS NULL OR (typeof(short_name)='text' AND instr(short_name,char(0))=0)),
    color INTEGER NOT NULL CHECK(typeof(color)='integer'),
    archived_at INTEGER CHECK(archived_at IS NULL OR typeof(archived_at)='integer'),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer')
);

CREATE TABLE teachers (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    first_name TEXT NOT NULL CHECK(typeof(first_name)='text' AND instr(first_name,char(0))=0 AND length(trim(first_name))>0),
    last_name TEXT CHECK(last_name IS NULL OR (typeof(last_name)='text' AND instr(last_name,char(0))=0)),
    photo_path TEXT UNIQUE CHECK(photo_path IS NULL OR (substr(photo_path,1,15)='teacher_photos/' AND length(photo_path)>15 AND substr(photo_path,-1)!='/'
        AND instr(photo_path,'//')=0
        AND instr('/'||photo_path||'/','/../')=0
        AND instr('/'||photo_path||'/','/./')=0
        AND instr(photo_path,char(92))=0
        AND instr(photo_path,':')=0)) CHECK(photo_path IS NULL OR (typeof(photo_path)='text'
        AND instr(photo_path,char(0))=0)),
    notes TEXT CHECK(notes IS NULL OR (typeof(notes)='text' AND instr(notes,char(0))=0)),
    archived_at INTEGER CHECK(archived_at IS NULL OR typeof(archived_at)='integer'),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer')
);

CREATE TABLE subject_periods (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    subject_id TEXT NOT NULL REFERENCES subjects(id) ON DELETE RESTRICT,
    period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT,
    teacher_id TEXT REFERENCES teachers(id) ON DELETE SET NULL,
    -- Historical identity is data, not a live foreign key. It survives deletion of the contact.
    teacher_snapshot_id TEXT CHECK(teacher_snapshot_id IS NULL OR (
        length(teacher_snapshot_id)=36 AND
        substr(teacher_snapshot_id,9,1)='-' AND substr(teacher_snapshot_id,14,1)='-' AND
        substr(teacher_snapshot_id,19,1)='-' AND substr(teacher_snapshot_id,24,1)='-' AND
        length(replace(teacher_snapshot_id,'-',''))=32 AND
        replace(teacher_snapshot_id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(teacher_snapshot_id,char(0))=0)),
    subject_name TEXT NOT NULL CHECK(typeof(subject_name)='text' AND instr(subject_name,char(0))=0 AND length(trim(subject_name))>0),
    short_name TEXT CHECK(short_name IS NULL OR (typeof(short_name)='text' AND instr(short_name,char(0))=0)),
    color INTEGER NOT NULL CHECK(typeof(color)='integer'),
    teacher_name TEXT CHECK(teacher_name IS NULL OR (typeof(teacher_name)='text' AND instr(teacher_name,char(0))=0 AND length(trim(teacher_name))>0)),
    default_room TEXT CHECK(default_room IS NULL OR (typeof(default_room)='text' AND instr(default_room,char(0))=0)),
    notes TEXT CHECK(notes IS NULL OR (typeof(notes)='text' AND instr(notes,char(0))=0)),
    archived_at INTEGER CHECK(archived_at IS NULL OR typeof(archived_at)='integer'),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    UNIQUE(subject_id,period_id),
    UNIQUE(id,period_id),
    CHECK((teacher_snapshot_id IS NULL)=(teacher_name IS NULL)),
    CHECK(teacher_id IS NULL OR teacher_snapshot_id IS teacher_id)
);

CREATE TABLE subject_terms (
    subject_period_id TEXT NOT NULL,
    term_id TEXT NOT NULL,
    period_id TEXT NOT NULL,
    PRIMARY KEY(subject_period_id,term_id),
    FOREIGN KEY(subject_period_id,period_id) REFERENCES subject_periods(id,period_id) ON DELETE CASCADE,
    FOREIGN KEY(term_id,period_id) REFERENCES terms(id,period_id) ON DELETE CASCADE
);

CREATE TABLE teacher_contacts (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    teacher_id TEXT NOT NULL REFERENCES teachers(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK(type IN ('PHONE','EMAIL','ADDRESS','OFFICE_HOURS','WEBSITE','OTHER')),
    label TEXT CHECK(label IS NULL OR (typeof(label)='text' AND instr(label,char(0))=0)),
    value TEXT NOT NULL CHECK(typeof(value)='text' AND instr(value,char(0))=0 AND length(trim(value))>0)
);

CREATE TABLE class_schedules (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    subject_period_id TEXT NOT NULL REFERENCES subject_periods(id) ON DELETE RESTRICT,
    day_of_week INTEGER NOT NULL CHECK(day_of_week BETWEEN 1 AND 7) CHECK(typeof(day_of_week)='integer'),
    start_time INTEGER NOT NULL CHECK(start_time BETWEEN 0 AND 1439) CHECK(typeof(start_time)='integer'),
    end_time INTEGER NOT NULL CHECK(end_time BETWEEN 1 AND 1440) CHECK(typeof(end_time)='integer'),
    room_override TEXT CHECK(room_override IS NULL OR (typeof(room_override)='text' AND instr(room_override,char(0))=0)),
    valid_from TEXT NOT NULL CHECK(length(valid_from)=10 AND instr(valid_from,char(0))=0
        AND valid_from GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(valid_from, '+0 days') IS valid_from),
    valid_until TEXT NOT NULL CHECK(length(valid_until)=10 AND instr(valid_until,char(0))=0
        AND valid_until GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(valid_until, '+0 days') IS valid_until),
    previous_version_id TEXT UNIQUE,
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    CHECK(start_time<end_time),
    CHECK(valid_from<=valid_until),
    UNIQUE(id,subject_period_id),
    FOREIGN KEY(previous_version_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT,
    CHECK(previous_version_id IS NULL OR previous_version_id != id)
);

CREATE TABLE schedule_exceptions (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    schedule_id TEXT NOT NULL REFERENCES class_schedules(id) ON DELETE RESTRICT,
    original_date TEXT NOT NULL CHECK(length(original_date)=10 AND instr(original_date,char(0))=0
        AND original_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(original_date, '+0 days') IS original_date),
    type TEXT NOT NULL CHECK(type IN ('CANCELLED','RESCHEDULED')),
    new_date TEXT CHECK(new_date IS NULL OR (length(new_date)=10 AND instr(new_date,char(0))=0
        AND new_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(new_date, '+0 days') IS new_date)),
    new_start_time INTEGER CHECK(new_start_time IS NULL OR typeof(new_start_time)='integer'),
    new_end_time INTEGER CHECK(new_end_time IS NULL OR typeof(new_end_time)='integer'),
    room_override TEXT CHECK(room_override IS NULL OR (typeof(room_override)='text' AND instr(room_override,char(0))=0)),
    allow_holiday INTEGER NOT NULL DEFAULT 0 CHECK(allow_holiday IN (0,1)) CHECK(typeof(allow_holiday)='integer'),
    notes TEXT CHECK(notes IS NULL OR (typeof(notes)='text' AND instr(notes,char(0))=0)),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    UNIQUE(schedule_id,original_date),
    CHECK((type='CANCELLED'
           AND new_date IS NULL
           AND new_start_time IS NULL
           AND new_end_time IS NULL
           AND allow_holiday=0)
       OR (type='RESCHEDULED'
           AND new_date IS NOT NULL
           AND new_start_time IS NOT NULL
           AND new_end_time IS NOT NULL
           AND new_start_time BETWEEN 0
           AND 1439
           AND new_end_time BETWEEN 1
           AND 1440
           AND new_start_time<new_end_time))
);

CREATE TABLE holidays (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT,
    name TEXT NOT NULL CHECK(typeof(name)='text' AND instr(name,char(0))=0 AND length(trim(name))>0),
    start_date TEXT NOT NULL CHECK(length(start_date)=10 AND instr(start_date,char(0))=0
        AND start_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(start_date, '+0 days') IS start_date),
    end_date TEXT NOT NULL CHECK(length(end_date)=10 AND instr(end_date,char(0))=0
        AND end_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(end_date, '+0 days') IS end_date),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    CHECK(start_date<=end_date)
);

CREATE TABLE event_categories (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    name TEXT NOT NULL CHECK(typeof(name)='text' AND instr(name,char(0))=0 AND length(trim(name))>0),
    color INTEGER CHECK(color IS NULL OR typeof(color)='integer'),
    type TEXT CHECK(type IN ('HOMEWORK','EXAM','REMINDER'))
);

CREATE TABLE events (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    period_id TEXT NOT NULL REFERENCES academic_periods(id) ON DELETE RESTRICT,
    subject_period_id TEXT,
    category_id TEXT REFERENCES event_categories(id) ON DELETE SET NULL,
    type TEXT NOT NULL CHECK(type IN ('HOMEWORK','EXAM','REMINDER')),
    title TEXT NOT NULL CHECK(typeof(title)='text' AND instr(title,char(0))=0
        AND length(trim(title, ' '||char(9)||char(10)||char(13)))>0),
    description TEXT CHECK(description IS NULL OR (typeof(description)='text' AND instr(description,char(0))=0)),
    notes TEXT CHECK(notes IS NULL OR (typeof(notes)='text' AND instr(notes,char(0))=0)),
    color INTEGER CHECK(color IS NULL OR typeof(color)='integer'),
    due_mode TEXT NOT NULL CHECK(due_mode IN ('CLASS_LINKED','MANUAL','UNSCHEDULED')),
    due_date TEXT CHECK(due_date IS NULL OR (length(due_date)=10 AND instr(due_date,char(0))=0
        AND due_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(due_date, '+0 days') IS due_date)),
    due_time INTEGER CHECK(due_time BETWEEN 0 AND 1439) CHECK(due_time IS NULL OR typeof(due_time)='integer'),
    schedule_id TEXT,
    original_date TEXT CHECK(original_date IS NULL OR (length(original_date)=10 AND instr(original_date,char(0))=0
        AND original_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(original_date, '+0 days') IS original_date)),
    linked_due_at INTEGER CHECK(linked_due_at IS NULL OR typeof(linked_due_at)='integer'),
    completed_at INTEGER CHECK(completed_at IS NULL OR typeof(completed_at)='integer'),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    FOREIGN KEY(subject_period_id,period_id) REFERENCES subject_periods(id,period_id) ON DELETE RESTRICT,
    FOREIGN KEY(schedule_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT,
    CHECK(type!='EXAM' OR due_date IS NOT NULL),
    CHECK((due_mode='UNSCHEDULED'
           AND due_date IS NULL
           AND due_time IS NULL
           AND schedule_id IS NULL
           AND original_date IS NULL)
       OR (due_mode='MANUAL'
           AND due_date IS NOT NULL
           AND schedule_id IS NULL
           AND original_date IS NULL)
       OR (due_mode='CLASS_LINKED'
           AND due_date IS NOT NULL
           AND due_time IS NOT NULL
           AND subject_period_id IS NOT NULL
           AND schedule_id IS NOT NULL
           AND original_date IS NOT NULL)),
    CHECK(type='REMINDER' OR subject_period_id IS NOT NULL),
    CHECK((due_mode='CLASS_LINKED')=(linked_due_at IS NOT NULL)),
    CHECK(due_mode!='CLASS_LINKED' OR type='HOMEWORK')
);

CREATE TABLE exam_details (
    event_id TEXT PRIMARY KEY NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    duration_minutes INTEGER CHECK(duration_minutes>0) CHECK(duration_minutes IS NULL OR typeof(duration_minutes)='integer'),
    syllabus TEXT CHECK(syllabus IS NULL OR (typeof(syllabus)='text' AND instr(syllabus,char(0))=0))
);

CREATE TABLE subtasks (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    title TEXT NOT NULL CHECK(typeof(title)='text' AND instr(title,char(0))=0
        AND length(trim(title, ' '||char(9)||char(10)||char(13)))>0),
    position INTEGER NOT NULL CHECK(position>=0) CHECK(typeof(position)='integer'),
    completed_at INTEGER CHECK(completed_at IS NULL OR typeof(completed_at)='integer')
);

CREATE TABLE attachments (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    relative_path TEXT NOT NULL UNIQUE CHECK((substr(relative_path,1,12)='attachments/' AND length(relative_path)>12 AND substr(relative_path,-1)!='/'
        AND instr(relative_path,'//')=0
        AND instr('/'||relative_path||'/','/../')=0
        AND instr('/'||relative_path||'/','/./')=0
        AND instr(relative_path,char(92))=0
        AND instr(relative_path,':')=0)) CHECK((typeof(relative_path)='text'
        AND instr(relative_path,char(0))=0 AND length(trim(relative_path))>0)),
    display_name TEXT NOT NULL CHECK(typeof(display_name)='text' AND instr(display_name,char(0))=0 AND length(trim(display_name))>0),
    mime_type TEXT CHECK(mime_type IS NULL OR (typeof(mime_type)='text' AND instr(mime_type,char(0))=0)),
    size_bytes INTEGER NOT NULL CHECK(size_bytes>=0) CHECK(typeof(size_bytes)='integer')
);

CREATE TABLE attendance (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    subject_period_id TEXT NOT NULL REFERENCES subject_periods(id) ON DELETE RESTRICT,
    schedule_id TEXT,
    original_date TEXT CHECK(original_date IS NULL OR (length(original_date)=10 AND instr(original_date,char(0))=0
        AND original_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(original_date, '+0 days') IS original_date)),
    incident_date TEXT NOT NULL CHECK(length(incident_date)=10 AND instr(incident_date,char(0))=0
        AND incident_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(incident_date, '+0 days') IS incident_date),
    incident_time INTEGER CHECK(incident_time BETWEEN 0 AND 1439) CHECK(incident_time IS NULL OR typeof(incident_time)='integer'),
    type TEXT NOT NULL CHECK(type IN ('ABSENCE','LATE','EARLY_LEAVE')),
    duration_minutes INTEGER CHECK(duration_minutes>0) CHECK(duration_minutes IS NULL OR typeof(duration_minutes)='integer'),
    excused INTEGER NOT NULL DEFAULT 0 CHECK(excused IN (0,1)) CHECK(typeof(excused)='integer'),
    notes TEXT CHECK(notes IS NULL OR (typeof(notes)='text' AND instr(notes,char(0))=0)),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer'),
    FOREIGN KEY(schedule_id,subject_period_id) REFERENCES class_schedules(id,subject_period_id) ON DELETE RESTRICT,
    CHECK((schedule_id IS NULL)=(original_date IS NULL))
);

CREATE TABLE recordings (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    subject_period_id TEXT REFERENCES subject_periods(id) ON DELETE RESTRICT,
    title TEXT NOT NULL CHECK(typeof(title)='text' AND instr(title,char(0))=0 AND length(trim(title, ' '||char(9)||char(10)||char(13)))>0),
    relative_path TEXT NOT NULL UNIQUE CHECK((substr(relative_path,1,11)='recordings/' AND length(relative_path)>11 AND substr(relative_path,-1)!='/'
        AND instr(relative_path,'//')=0
        AND instr('/'||relative_path||'/','/../')=0
        AND instr('/'||relative_path||'/','/./')=0
        AND instr(relative_path,char(92))=0
        AND instr(relative_path,':')=0)) CHECK((typeof(relative_path)='text'
        AND instr(relative_path,char(0))=0 AND length(trim(relative_path))>0)),
    duration_ms INTEGER NOT NULL CHECK(duration_ms>=0) CHECK(typeof(duration_ms)='integer'),
    size_bytes INTEGER NOT NULL CHECK(size_bytes>=0) CHECK(typeof(size_bytes)='integer'),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    updated_at INTEGER NOT NULL CHECK(typeof(updated_at)='integer')
);

CREATE TABLE event_notifications (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    event_id TEXT NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    mode TEXT NOT NULL CHECK(mode IN ('CALENDAR_DAYS','EXACT_HOURS','EXACT_MINUTES','ABSOLUTE')),
    amount INTEGER CHECK(amount>=0) CHECK(amount IS NULL OR typeof(amount)='integer'),
    local_time INTEGER CHECK(local_time BETWEEN 0 AND 1439) CHECK(local_time IS NULL OR typeof(local_time)='integer'),
    absolute_at INTEGER CHECK(absolute_at IS NULL OR typeof(absolute_at)='integer'),
    enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)) CHECK(typeof(enabled)='integer'),
    resolution TEXT NOT NULL DEFAULT 'AUTOMATIC' CHECK(resolution IN ('AUTOMATIC','REVIEW','EXPLICIT')),
    resolution_date TEXT CHECK(resolution_date IS NULL OR (length(resolution_date)=10 AND instr(resolution_date,char(0))=0
        AND resolution_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
        AND date(resolution_date, '+0 days') IS resolution_date)),
    resolution_time INTEGER CHECK(resolution_time BETWEEN 0 AND 1439) CHECK(resolution_time IS NULL OR typeof(resolution_time)='integer'),
    resolution_zone TEXT CHECK(resolution_zone IS NULL OR (typeof(resolution_zone)='text' AND instr(resolution_zone,char(0))=0 AND length(trim(resolution_zone))>0)),
    resolved_at INTEGER CHECK(resolved_at IS NULL OR typeof(resolved_at)='integer'),
    CHECK((mode='ABSOLUTE')=(absolute_at IS NOT NULL)),
    CHECK((mode!='ABSOLUTE')=(amount IS NOT NULL)),
    CHECK((mode='CALENDAR_DAYS')=(local_time IS NOT NULL)),
    CHECK(mode!='ABSOLUTE' OR resolution='AUTOMATIC'),
    CHECK((resolution='EXPLICIT')=(resolved_at IS NOT NULL)),
    CHECK((resolution='EXPLICIT')=(resolution_zone IS NOT NULL)),
    CHECK((resolution='EXPLICIT')=(resolution_date IS NOT NULL)),
    CHECK((resolution='EXPLICIT')=(resolution_time IS NOT NULL))
);

CREATE TABLE class_notification_rules (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    schedule_id TEXT NOT NULL REFERENCES class_schedules(id) ON DELETE RESTRICT,
    advance_minutes INTEGER NOT NULL CHECK(advance_minutes>=0) CHECK(typeof(advance_minutes)='integer'),
    enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)) CHECK(typeof(enabled)='integer')
);

CREATE TABLE external_operations (
    id TEXT PRIMARY KEY NOT NULL CHECK(
        length(id)=36 AND substr(id,9,1)='-' AND substr(id,14,1)='-' AND
        substr(id,19,1)='-' AND substr(id,24,1)='-' AND length(replace(id,'-',''))=32 AND
        replace(id,'-','') NOT GLOB '*[^0-9a-f]*' AND instr(id,char(0))=0),
    kind TEXT NOT NULL CHECK(kind IN ('RECONCILE_ALARM','COPY_FILE','REMOVE_FILE','APPLY_PREFERENCES')),
    target_key TEXT NOT NULL CHECK(typeof(target_key)='text' AND instr(target_key,char(0))=0 AND length(trim(target_key))>0),
    generation INTEGER NOT NULL CHECK(generation>=0) CHECK(typeof(generation)='integer'),
    payload TEXT NOT NULL CHECK(typeof(payload)='text' AND instr(payload,char(0))=0 AND length(trim(payload))>0),
    created_at INTEGER NOT NULL CHECK(typeof(created_at)='integer'),
    completed_at INTEGER CHECK(completed_at IS NULL OR typeof(completed_at)='integer'),
    CHECK(completed_at IS NULL OR completed_at>=created_at),
    UNIQUE(target_key,generation)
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
CREATE INDEX idx_event_notifications_event_id ON event_notifications(event_id);
CREATE INDEX idx_attendance_subject_period_id_incident_date ON attendance(subject_period_id,incident_date);
CREATE INDEX idx_attendance_schedule_id_subject_period_id ON attendance(schedule_id,subject_period_id);
CREATE INDEX idx_recordings_subject_period_id ON recordings(subject_period_id);
CREATE INDEX idx_class_rules_schedule ON class_notification_rules(schedule_id);
CREATE INDEX idx_operations_pending ON external_operations(created_at) WHERE completed_at IS NULL;
CREATE INDEX idx_exception_destination ON schedule_exceptions(new_date) WHERE type='RESCHEDULED';

CREATE TRIGGER exam_type_insert BEFORE INSERT ON exam_details
WHEN (SELECT type FROM events WHERE id=NEW.event_id)!='EXAM'
BEGIN SELECT RAISE(ABORT,'not an exam'); END;
CREATE TRIGGER exam_type_update BEFORE UPDATE OF event_id ON exam_details
WHEN (SELECT type FROM events WHERE id=NEW.event_id)!='EXAM'
BEGIN SELECT RAISE(ABORT,'not an exam'); END;
CREATE TRIGGER event_type_update BEFORE UPDATE OF type ON events WHEN NEW.type!='EXAM' AND EXISTS(SELECT 1 FROM exam_details WHERE event_id=OLD.id) BEGIN SELECT RAISE(ABORT,'remove exam details first'); END;

CREATE TRIGGER terms_insert_guard BEFORE INSERT ON terms
WHEN NOT EXISTS (SELECT 1 FROM academic_periods WHERE id=NEW.period_id AND NEW.start_date>=start_date AND NEW.end_date<=end_date)
BEGIN SELECT RAISE(ABORT, 'range outside period'); END;

CREATE TRIGGER terms_update_guard BEFORE UPDATE OF period_id,start_date,end_date ON terms
WHEN NOT EXISTS (SELECT 1 FROM academic_periods WHERE id=NEW.period_id AND NEW.start_date>=start_date AND NEW.end_date<=end_date)
BEGIN SELECT RAISE(ABORT, 'range outside period'); END;

CREATE TRIGGER holidays_insert_guard BEFORE INSERT ON holidays
WHEN NOT EXISTS (SELECT 1 FROM academic_periods WHERE id=NEW.period_id AND NEW.start_date>=start_date AND NEW.end_date<=end_date)
BEGIN SELECT RAISE(ABORT, 'range outside period'); END;

CREATE TRIGGER holidays_update_guard BEFORE UPDATE OF period_id,start_date,end_date ON holidays
WHEN NOT EXISTS (SELECT 1 FROM academic_periods WHERE id=NEW.period_id AND NEW.start_date>=start_date AND NEW.end_date<=end_date)
BEGIN SELECT RAISE(ABORT, 'range outside period'); END;

CREATE TRIGGER class_schedules_insert_guard BEFORE INSERT ON class_schedules
WHEN NOT EXISTS (SELECT 1 FROM academic_periods WHERE id=(SELECT period_id FROM subject_periods WHERE id=NEW.subject_period_id) AND NEW.valid_from>=start_date AND NEW.valid_until<=end_date)
BEGIN SELECT RAISE(ABORT, 'range outside period'); END;

CREATE TRIGGER class_schedules_update_guard BEFORE UPDATE OF subject_period_id,valid_from,valid_until ON class_schedules
WHEN NOT EXISTS (SELECT 1 FROM academic_periods WHERE id=(SELECT period_id FROM subject_periods WHERE id=NEW.subject_period_id) AND NEW.valid_from>=start_date AND NEW.valid_until<=end_date)
BEGIN SELECT RAISE(ABORT, 'range outside period'); END;

CREATE TRIGGER period_preserve_ranges BEFORE UPDATE OF start_date,end_date ON academic_periods
WHEN EXISTS (SELECT 1 FROM terms WHERE period_id=OLD.id AND (start_date<NEW.start_date OR end_date>NEW.end_date))
  OR EXISTS (SELECT 1 FROM holidays WHERE period_id=OLD.id AND (start_date<NEW.start_date OR end_date>NEW.end_date))
  OR EXISTS (SELECT 1 FROM class_schedules s JOIN subject_periods p ON p.id=s.subject_period_id WHERE p.period_id=OLD.id AND (s.valid_from<NEW.start_date OR s.valid_until>NEW.end_date))
  OR EXISTS (SELECT 1 FROM schedule_exceptions e JOIN class_schedules s ON s.id=e.schedule_id JOIN subject_periods p ON p.id=s.subject_period_id WHERE p.period_id=OLD.id AND e.new_date NOT BETWEEN NEW.start_date AND NEW.end_date)
BEGIN SELECT RAISE(ABORT, 'range would strand existing data'); END;

CREATE TRIGGER offer_identity BEFORE UPDATE OF period_id,subject_id ON subject_periods
WHEN OLD.period_id!=NEW.period_id OR OLD.subject_id!=NEW.subject_id
BEGIN SELECT RAISE(ABORT, 'create another offer instead'); END;

CREATE TRIGGER schedule_identity BEFORE UPDATE OF subject_period_id,previous_version_id ON class_schedules
WHEN OLD.subject_period_id!=NEW.subject_period_id OR OLD.previous_version_id IS NOT NEW.previous_version_id
BEGIN SELECT RAISE(ABORT, 'create a new version instead'); END;

CREATE TRIGGER version_order BEFORE INSERT ON class_schedules
WHEN NEW.previous_version_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM class_schedules
    WHERE id=NEW.previous_version_id AND id!=NEW.id
      AND subject_period_id=NEW.subject_period_id AND valid_until<NEW.valid_from
)
BEGIN SELECT RAISE(ABORT, 'insert a compatible earlier version first'); END;

CREATE TRIGGER version_bounds BEFORE UPDATE OF valid_from,valid_until ON class_schedules
WHEN EXISTS (SELECT 1 FROM class_schedules WHERE (id=NEW.previous_version_id AND valid_until>=NEW.valid_from) OR (previous_version_id=NEW.id AND valid_from<=NEW.valid_until))
BEGIN SELECT RAISE(ABORT, 'version overlap'); END;

CREATE TRIGGER schedule_exceptions_insert_guard BEFORE INSERT ON schedule_exceptions
WHEN NEW.schedule_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s WHERE s.id=NEW.schedule_id AND NEW.original_date BETWEEN s.valid_from AND s.valid_until AND (CAST(strftime('%w',NEW.original_date) AS INTEGER)+6)%7+1=s.day_of_week)
BEGIN SELECT RAISE(ABORT, 'not an original session'); END;

CREATE TRIGGER attendance_insert_guard BEFORE INSERT ON attendance
WHEN NEW.schedule_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s WHERE s.id=NEW.schedule_id AND NEW.original_date BETWEEN s.valid_from AND s.valid_until AND (CAST(strftime('%w',NEW.original_date) AS INTEGER)+6)%7+1=s.day_of_week)
BEGIN SELECT RAISE(ABORT, 'not an original session'); END;

CREATE TRIGGER attendance_update_guard BEFORE UPDATE OF schedule_id,original_date ON attendance
WHEN NEW.schedule_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s WHERE s.id=NEW.schedule_id AND NEW.original_date BETWEEN s.valid_from AND s.valid_until AND (CAST(strftime('%w',NEW.original_date) AS INTEGER)+6)%7+1=s.day_of_week)
BEGIN SELECT RAISE(ABORT, 'not an original session'); END;

CREATE TRIGGER events_insert_guard BEFORE INSERT ON events
WHEN NEW.schedule_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s WHERE s.id=NEW.schedule_id AND NEW.original_date BETWEEN s.valid_from AND s.valid_until AND (CAST(strftime('%w',NEW.original_date) AS INTEGER)+6)%7+1=s.day_of_week)
BEGIN SELECT RAISE(ABORT, 'not an original session'); END;

CREATE TRIGGER events_update_guard BEFORE UPDATE OF schedule_id,original_date ON events
WHEN NEW.schedule_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s WHERE s.id=NEW.schedule_id AND NEW.original_date BETWEEN s.valid_from AND s.valid_until AND (CAST(strftime('%w',NEW.original_date) AS INTEGER)+6)%7+1=s.day_of_week)
BEGIN SELECT RAISE(ABORT, 'not an original session'); END;

CREATE TRIGGER schedule_preserve_sessions BEFORE UPDATE OF valid_from,valid_until,day_of_week ON class_schedules
WHEN EXISTS (SELECT 1 FROM schedule_exceptions WHERE schedule_id=OLD.id AND (original_date NOT BETWEEN NEW.valid_from AND NEW.valid_until OR (CAST(strftime('%w',original_date) AS INTEGER)+6)%7+1!=NEW.day_of_week))
  OR EXISTS (SELECT 1 FROM attendance WHERE schedule_id=OLD.id AND (original_date NOT BETWEEN NEW.valid_from AND NEW.valid_until OR (CAST(strftime('%w',original_date) AS INTEGER)+6)%7+1!=NEW.day_of_week))
  OR EXISTS (SELECT 1 FROM events WHERE schedule_id=OLD.id AND (original_date NOT BETWEEN NEW.valid_from AND NEW.valid_until OR (CAST(strftime('%w',original_date) AS INTEGER)+6)%7+1!=NEW.day_of_week))
BEGIN SELECT RAISE(ABORT, 'would invalidate referenced session'); END;

CREATE TRIGGER schedule_exceptions_insert_guard_new_date BEFORE INSERT ON schedule_exceptions
WHEN NEW.new_date IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s JOIN subject_periods sp ON sp.id=s.subject_period_id JOIN academic_periods p ON p.id=sp.period_id WHERE s.id=NEW.schedule_id AND NEW.new_date BETWEEN p.start_date AND p.end_date)
BEGIN SELECT RAISE(ABORT, 'destination outside period'); END;

CREATE TRIGGER schedule_exceptions_update_guard_new_date BEFORE UPDATE OF schedule_id,new_date ON schedule_exceptions
WHEN NEW.new_date IS NOT NULL AND NOT EXISTS (SELECT 1 FROM class_schedules s JOIN subject_periods sp ON sp.id=s.subject_period_id JOIN academic_periods p ON p.id=sp.period_id WHERE s.id=NEW.schedule_id AND NEW.new_date BETWEEN p.start_date AND p.end_date)
BEGIN SELECT RAISE(ABORT, 'destination outside period'); END;

CREATE TRIGGER events_insert_guard_category_id BEFORE INSERT ON events
WHEN EXISTS (SELECT 1 FROM event_categories WHERE id=NEW.category_id AND type!=NEW.type)
BEGIN SELECT RAISE(ABORT, 'incompatible category'); END;

CREATE TRIGGER events_update_guard_category_id BEFORE UPDATE OF category_id,type ON events
WHEN EXISTS (SELECT 1 FROM event_categories WHERE id=NEW.category_id AND type!=NEW.type)
BEGIN SELECT RAISE(ABORT, 'incompatible category'); END;

CREATE TRIGGER category_preserve_type BEFORE UPDATE OF type ON event_categories
WHEN EXISTS (SELECT 1 FROM events WHERE category_id=OLD.id AND type!=NEW.type)
BEGIN SELECT RAISE(ABORT, 'category already used by another type'); END;

CREATE TRIGGER event_notifications_insert_guard BEFORE INSERT ON event_notifications
WHEN NEW.mode!='ABSOLUTE' AND NOT EXISTS (SELECT 1 FROM events WHERE id=NEW.event_id AND due_date IS NOT NULL AND (NEW.mode='CALENDAR_DAYS' OR due_time IS NOT NULL))
BEGIN SELECT RAISE(ABORT, 'missing deadline precision'); END;

CREATE TRIGGER event_notifications_update_guard BEFORE UPDATE OF event_id,mode ON event_notifications
WHEN NEW.mode!='ABSOLUTE' AND NOT EXISTS (SELECT 1 FROM events WHERE id=NEW.event_id AND due_date IS NOT NULL AND (NEW.mode='CALENDAR_DAYS' OR due_time IS NOT NULL))
BEGIN SELECT RAISE(ABORT, 'missing deadline precision'); END;

CREATE TRIGGER event_preserve_notices BEFORE UPDATE OF due_date,due_time ON events
WHEN EXISTS (SELECT 1 FROM event_notifications WHERE event_id=OLD.id AND mode!='ABSOLUTE' AND (NEW.due_date IS NULL OR (mode!='CALENDAR_DAYS' AND NEW.due_time IS NULL)))
BEGIN SELECT RAISE(ABORT, 'review affected notices first'); END;

-- Clear explicit civil choices in the same transaction before editing their inputs.
CREATE TRIGGER event_resolution_reference
BEFORE UPDATE OF due_date,due_time,linked_due_at,period_id ON events
WHEN EXISTS (
    SELECT 1 FROM event_notifications WHERE event_id=OLD.id AND resolution='EXPLICIT'
      AND (NEW.period_id!=OLD.period_id OR NEW.due_date IS NOT OLD.due_date
        OR (mode IN ('EXACT_HOURS','EXACT_MINUTES')
          AND (NEW.due_time IS NOT OLD.due_time OR NEW.linked_due_at IS NOT OLD.linked_due_at)))
)
BEGIN SELECT RAISE(ABORT, 'review explicit deadline resolution first'); END;

CREATE TRIGGER period_resolution_zone BEFORE UPDATE OF timezone ON academic_periods
WHEN NEW.timezone!=OLD.timezone AND EXISTS (
    SELECT 1 FROM events e JOIN event_notifications n ON n.event_id=e.id
    WHERE e.period_id=OLD.id AND n.resolution='EXPLICIT'
)
BEGIN SELECT RAISE(ABORT, 'review explicit zone resolution first'); END;

CREATE TRIGGER notice_resolution_inputs
BEFORE UPDATE OF event_id,mode,amount,local_time ON event_notifications
WHEN OLD.resolution='EXPLICIT' AND NEW.resolution='EXPLICIT'
  AND (NEW.event_id!=OLD.event_id OR NEW.mode!=OLD.mode
    OR NEW.amount IS NOT OLD.amount OR NEW.local_time IS NOT OLD.local_time)
BEGIN SELECT RAISE(ABORT, 'review changed notice resolution first'); END;

-- Commands are immutable. Only acknowledgement changes; a newer desired effect is a new generation.
CREATE TRIGGER operation_immutable BEFORE UPDATE OF id,kind,target_key,generation,payload,created_at ON external_operations
BEGIN SELECT RAISE(ABORT, 'append a new operation instead'); END;
CREATE TRIGGER operation_ack_once BEFORE UPDATE OF completed_at ON external_operations
WHEN OLD.completed_at IS NOT NULL AND NEW.completed_at IS NOT OLD.completed_at
BEGIN SELECT RAISE(ABORT, 'operation already acknowledged'); END;

CREATE TRIGGER operation_keep_pending BEFORE DELETE ON external_operations
WHEN OLD.completed_at IS NULL OR NOT EXISTS (
    SELECT 1 FROM external_operations
    WHERE target_key=OLD.target_key AND generation>OLD.generation
)
BEGIN SELECT RAISE(ABORT, 'keep pending commands and latest generation'); END;

CREATE TRIGGER operation_generation BEFORE INSERT ON external_operations
WHEN EXISTS (SELECT 1 FROM external_operations
             WHERE target_key=NEW.target_key AND generation>=NEW.generation)
BEGIN SELECT RAISE(ABORT, 'generation must advance for this target'); END;

CREATE TRIGGER exception_identity BEFORE UPDATE OF schedule_id,original_date ON schedule_exceptions
WHEN OLD.schedule_id!=NEW.schedule_id OR OLD.original_date!=NEW.original_date
BEGIN SELECT RAISE(ABORT, 'change the destination, not the original occurrence'); END;

CREATE TRIGGER class_rule_owner BEFORE UPDATE OF schedule_id ON class_notification_rules
WHEN OLD.schedule_id!=NEW.schedule_id
BEGIN SELECT RAISE(ABORT, 'copy the rule with a new identity'); END;

CREATE TRIGGER academic_periods_stable_id BEFORE UPDATE OF id ON academic_periods
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER terms_stable_id BEFORE UPDATE OF id ON terms
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER subjects_stable_id BEFORE UPDATE OF id ON subjects
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER teachers_stable_id BEFORE UPDATE OF id ON teachers
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER subject_periods_stable_id BEFORE UPDATE OF id ON subject_periods
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER teacher_contacts_stable_id BEFORE UPDATE OF id ON teacher_contacts
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER class_schedules_stable_id BEFORE UPDATE OF id ON class_schedules
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER schedule_exceptions_stable_id BEFORE UPDATE OF id ON schedule_exceptions
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER holidays_stable_id BEFORE UPDATE OF id ON holidays
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER event_categories_stable_id BEFORE UPDATE OF id ON event_categories
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER events_stable_id BEFORE UPDATE OF id ON events
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER subtasks_stable_id BEFORE UPDATE OF id ON subtasks
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER attachments_stable_id BEFORE UPDATE OF id ON attachments
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER attendance_stable_id BEFORE UPDATE OF id ON attendance
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER recordings_stable_id BEFORE UPDATE OF id ON recordings
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER event_notifications_stable_id BEFORE UPDATE OF id ON event_notifications
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

CREATE TRIGGER class_notification_rules_stable_id BEFORE UPDATE OF id ON class_notification_rules
WHEN OLD.id!=NEW.id BEGIN SELECT RAISE(ABORT, 'immutable identity'); END;

PRAGMA user_version=1;
COMMIT;
