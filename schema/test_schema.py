"""Behavioral tests for the standalone SQLite candidate; no Android dependencies."""

import json
import sqlite3
import sys
import unittest
from pathlib import Path
from uuid import uuid4


DDL = Path(__file__).with_name("schema_v1.sql").read_text(encoding="utf-8")
DAY = "2026-12-08"  # Tuesday, an original occurrence of the fixture block.
ACADEMIC_TABLES = (
    "academic_periods", "subjects", "teachers", "subject_periods", "terms", "subject_terms",
    "teacher_contacts", "class_schedules", "holidays", "schedule_exceptions",
    "event_categories", "events", "exam_details", "subtasks", "attachments", "attendance",
    "recordings", "event_notifications", "class_notification_rules",
)


class CandidateTests(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        self.db.executescript(DDL)
        self.period = self.make("academic_periods", name="Period", start_date="2026-01-01",
                                end_date="2026-12-31", timezone="UTC", is_active=1)
        self.subject = self.make("subjects", name="Subject", color=42)
        self.offer = self.make("subject_periods", subject_id=self.subject, period_id=self.period,
                               subject_name="Historical subject", color=42)
        self.block = self.make("class_schedules", subject_period_id=self.offer, day_of_week=2,
                               start_time=900, end_time=960, valid_from="2026-01-01",
                               valid_until="2026-12-31")
        self.task = self.event()
        self.db.commit()

    def tearDown(self):
        self.assertEqual(self.db.execute("PRAGMA integrity_check").fetchall(), [("ok",)])
        self.assertEqual(self.db.execute("PRAGMA foreign_key_check").fetchall(), [])

    def make(self, table, **values):
        columns = {r[1] for r in self.db.execute(f"PRAGMA table_info({table})")}
        if "id" in columns:
            values.setdefault("id", str(uuid4()))
        for field in ("created_at", "updated_at"):
            if field in columns:
                values.setdefault(field, 100)
        placeholders = ",".join("?" for _ in values)
        self.db.execute(f"INSERT INTO {table} ({','.join(values)}) VALUES ({placeholders})",
                        tuple(values.values()))
        return values.get("id")

    def event(self, **changes):
        fields = dict(type="HOMEWORK", period_id=self.period, subject_period_id=self.offer,
                      title="Synthetic", due_mode="UNSCHEDULED")
        return self.make("events", **(fields | changes))

    def notice(self, mode, **changes):
        return self.make("event_notifications", **(dict(event_id=self.task, mode=mode) | changes))

    def dated(self, time=None):
        self.db.execute("UPDATE events SET due_mode='MANUAL', due_date=?, due_time=? WHERE id=?",
                        (DAY, time, self.task))

    def reject(self, sql, *params):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(sql, params)

    def value(self, sql, *params):
        return self.db.execute(sql, params).fetchone()[0]

    def version(self, previous, start, end, **changes):
        fields = dict(subject_period_id=self.offer, previous_version_id=previous, day_of_week=2,
                      start_time=900, end_time=960, valid_from=start, valid_until=end)
        return self.make("class_schedules", **(fields | changes))

    def test_reciprocal_versions_in_one_statement(self):
        a, b = str(uuid4()), str(uuid4())
        before = self.value("SELECT count(*) FROM class_schedules")
        with self.assertRaisesRegex(sqlite3.IntegrityError, "earlier version"):
            self.db.execute("""
                INSERT INTO class_schedules(id,previous_version_id,subject_period_id,day_of_week,
                                            start_time,end_time,valid_from,valid_until,created_at,updated_at)
                VALUES (?,?,?,2,900,960,'2026-01-01','2026-06-30',0,0),
                       (?,?,?,2,900,960,'2026-07-01','2026-12-31',0,0)
            """, (a, b, self.offer, b, a, self.offer))
        self.assertEqual(self.value("SELECT count(*) FROM class_schedules"), before)

    def test_version_predecessor_constraints(self):
        self.db.execute("UPDATE class_schedules SET valid_until='2026-03-31'")
        subject = self.make("subjects", name="Other", color=0)
        other = self.make("subject_periods", period_id=self.period, subject_id=subject,
                          subject_name="Other", color=0)
        new_id = str(uuid4())
        for previous, start, offer in ((new_id, DAY, self.offer), (str(uuid4()), DAY, self.offer),
                                       (self.block, DAY, other), (self.block, "2026-03-31", self.offer)):
            with self.subTest(previous=previous, start=start, offer=offer):
                with self.assertRaisesRegex(sqlite3.IntegrityError, "earlier version"):
                    self.version(previous, start, "2026-12-31", id=new_id, subject_period_id=offer)
        middle = self.version(self.block, "2026-04-01", "2026-06-30")
        last = self.version(middle, "2026-07-01", "2026-12-31")
        self.reject("UPDATE class_schedules SET valid_from='2026-03-31' WHERE id=?", middle)
        self.reject("UPDATE class_schedules SET valid_until='2026-07-01' WHERE id=?", middle)
        self.reject("UPDATE class_schedules SET previous_version_id=? WHERE id=?", last, self.block)

    def test_exception_immutable_even_when_new_identity_is_valid(self):
        self.make("schedule_exceptions", schedule_id=self.block, original_date=DAY, type="CANCELLED")
        self.reject("UPDATE schedule_exceptions SET original_date='2026-12-15'")
        self.db.execute("UPDATE schedule_exceptions SET original_date=original_date")
        self.reject("UPDATE class_schedules SET valid_until='2026-12-07'")
        with self.assertRaisesRegex(sqlite3.IntegrityError, "not an original session"):
            self.make("schedule_exceptions", schedule_id=self.block, original_date="2027-01-05",
                      type="CANCELLED")

    def test_generation_watermark_and_purge(self):
        def enqueue(generation):
            return self.make("external_operations", kind="RECONCILE_ALARM", generation=generation,
                             target_key=self.task, payload="cancel")

        seven = enqueue(7)
        self.db.execute("UPDATE external_operations SET completed_at=101 WHERE id=?", (seven,))
        self.reject("DELETE FROM external_operations WHERE id=?", seven)
        for generation in (1, 7):
            with self.assertRaises(sqlite3.IntegrityError):
                enqueue(generation)
        eight = enqueue(8)
        enqueue(9)
        self.reject("DELETE FROM external_operations WHERE id=?", eight)  # Pending, not latest.
        self.db.commit()
        with self.assertRaises(sqlite3.IntegrityError):
            with self.db:
                self.db.execute("DELETE FROM external_operations WHERE id=?", (seven,))
                enqueue(6)
        self.assertEqual(self.value("SELECT count(*) FROM external_operations"), 3)
        with self.db:
            self.db.execute("DELETE FROM events WHERE id=?", (self.task,))
            self.db.execute("DELETE FROM external_operations WHERE id=?", (seven,))
        self.assertEqual(self.value("SELECT min(generation) FROM external_operations"), 8)

    def test_review_temporal_inputs_transactionally(self):
        self.dated(900)
        explicit = dict(resolution="EXPLICIT", resolution_date=DAY, resolution_time=900,
                        resolution_zone="UTC", resolved_at=1796742000000)
        calendar = self.notice("CALENDAR_DAYS", amount=0, local_time=900, **explicit)
        for field in ("resolution_date", "resolution_time", "resolution_zone", "resolved_at"):
            with self.subTest(missing=field):
                self.reject(f"UPDATE event_notifications SET {field}=NULL WHERE id=?", calendar)
        for mode in ("EXACT_HOURS", "EXACT_MINUTES"):
            exact = self.notice(mode, amount=1, **explicit)
            self.reject("UPDATE events SET due_time=901")
            self.db.execute("DELETE FROM event_notifications WHERE id=?", (exact,))
        absolute = self.notice("ABSOLUTE", absolute_at=123)
        self.db.execute("UPDATE events SET due_time=901")  # Calendar rule uses its own hour.
        self.reject("UPDATE events SET due_date='2026-12-09'")
        self.reject("UPDATE academic_periods SET timezone='Europe/Madrid'")
        self.reject("UPDATE event_notifications SET amount=1 WHERE id=?", calendar)
        review = """UPDATE event_notifications SET resolution='REVIEW',resolution_date=NULL,
                    resolution_time=NULL,resolution_zone=NULL,resolved_at=NULL WHERE id=?"""
        self.db.commit()
        with self.assertRaises(sqlite3.IntegrityError):
            with self.db:
                self.db.execute(review, (calendar,))
                self.db.execute("UPDATE events SET due_date='2026-12-09'")
                self.db.execute("UPDATE events SET due_time=1440")
        self.assertEqual(self.value("SELECT due_date FROM events"), DAY)
        self.assertEqual(self.value("SELECT resolution FROM event_notifications WHERE id=?", calendar), "EXPLICIT")
        with self.db:
            self.db.execute(review, (calendar,))
            self.db.execute("UPDATE events SET due_date='2026-12-09'")
            self.db.execute("UPDATE academic_periods SET timezone='Europe/Madrid'")
        self.assertEqual(self.db.execute("SELECT resolution,enabled FROM event_notifications WHERE id=?",
                                         (calendar,)).fetchone(), ("REVIEW", 1))
        self.assertEqual(self.db.execute("SELECT resolution,absolute_at FROM event_notifications WHERE id=?",
                                         (absolute,)).fetchone(), ("AUTOMATIC", 123))

    def populate_academic_tables(self):
        teacher = self.make("teachers", first_name="Current")
        self.db.execute("UPDATE subject_periods SET teacher_snapshot_id=?,teacher_name='Historical',teacher_id=?",
                        (teacher, teacher))
        term = self.make("terms", name="Term", period_id=self.period, start_date=DAY, end_date=DAY)
        self.make("subject_terms", subject_period_id=self.offer, term_id=term, period_id=self.period)
        self.make("teacher_contacts", teacher_id=teacher, type="OTHER", value="Synthetic")
        self.db.execute("UPDATE class_schedules SET valid_until='2026-03-31'")
        middle = self.version(self.block, "2026-04-01", "2026-06-30")
        last = self.version(middle, "2026-07-01", "2026-12-31")
        self.make("schedule_exceptions", schedule_id=last, original_date=DAY, type="CANCELLED")
        self.make("holidays", period_id=self.period, name="Break", start_date=DAY, end_date=DAY)
        cat = self.make("event_categories", name="Exam", type="EXAM")
        exam = self.event(type="EXAM", category_id=cat, due_mode="MANUAL", due_date=DAY)
        self.make("exam_details", event_id=exam, syllabus="Text")
        self.make("subtasks", event_id=self.task, position=0, title="Step")
        self.make("attachments", event_id=self.task, relative_path="attachments/test", display_name="Test", size_bytes=0)
        self.make("attendance", subject_period_id=self.offer, incident_date=DAY, type="LATE")
        self.make("recordings", subject_period_id=self.offer, title="Test", relative_path="recordings/test.m4a",
                  size_bytes=0, duration_ms=0)
        self.notice("ABSOLUTE", absolute_at=123)
        self.make("class_notification_rules", schedule_id=middle, advance_minutes=0)
        self.make("external_operations", kind="RECONCILE_ALARM", generation=1, target_key=exam, payload="cancel")

    def test_academic_restore(self):
        self.populate_academic_tables()
        self.assertEqual(len(ACADEMIC_TABLES), 19)

        def snapshot(db):
            result = {}
            for table in ACADEMIC_TABLES:
                order = "valid_from,id" if table == "class_schedules" else "1,2"
                rows = db.execute(f"SELECT * FROM {table} ORDER BY {order}")
                names = [column[0] for column in rows.description]
                result[table] = [dict(zip(names, row)) for row in rows]
                self.assertTrue(result[table], table)
            return result

        def import_rows(db, exported):
            with db:
                for table, rows in exported.items():
                    columns = list(rows[0])
                    parameters = ",".join(":" + name for name in columns)
                    db.executemany(f"INSERT INTO {table} ({','.join(columns)}) VALUES ({parameters})", rows)

        exported = json.loads(json.dumps(snapshot(self.db)))
        restored = sqlite3.connect(":memory:")
        self.addCleanup(restored.close)
        restored.executescript(DDL)
        cyclic = json.loads(json.dumps(exported))
        first, second, _ = cyclic["class_schedules"]
        first["previous_version_id"] = second["id"]
        with self.assertRaisesRegex(sqlite3.IntegrityError, "earlier version"):
            import_rows(restored, cyclic)
        self.assertEqual(restored.execute("SELECT count(*) FROM academic_periods").fetchone(), (0,))
        import_rows(restored, exported)
        self.assertEqual(snapshot(restored), exported)
        self.assertEqual(restored.execute("SELECT count(*) FROM external_operations").fetchone(), (0,))
        self.assertEqual(restored.execute("PRAGMA integrity_check").fetchall(), [("ok",)])
        self.assertEqual(restored.execute("PRAGMA foreign_key_check").fetchall(), [])

    def test_unreferenced_academic_identities(self):
        self.populate_academic_tables()
        tested = 0
        for table in reversed(ACADEMIC_TABLES):
            if table not in ("exam_details", "subject_terms"):
                with self.subTest(table=table):
                    # Latest version has no successor. All external children have already been removed.
                    order = "valid_from DESC" if table == "class_schedules" else "id"
                    key = self.value(f"SELECT id FROM {table} ORDER BY {order} LIMIT 1")
                    with self.assertRaisesRegex(sqlite3.IntegrityError, "immutable identity"):
                        self.db.execute(f"UPDATE {table} SET id=? WHERE id=?", (str(uuid4()), key))
                    tested += 1
            if table == "class_schedules":
                for key, in self.db.execute("SELECT id FROM class_schedules ORDER BY valid_from DESC").fetchall():
                    self.db.execute("DELETE FROM class_schedules WHERE id=?", (key,))
            else:
                self.db.execute(f"DELETE FROM {table}")
        self.assertEqual(tested, 17)

    def test_catalog_and_connection(self):
        self.assertEqual(self.value("PRAGMA user_version"), 1)
        self.assertEqual(self.value("PRAGMA foreign_keys"), 1)
        self.assertEqual(self.value("SELECT count(*) FROM sqlite_master WHERE type='table'"), 20)

    def test_uuid_and_fk(self):
        self.reject("INSERT INTO subjects SELECT * FROM subjects")
        self.reject("UPDATE subjects SET id=?", str(uuid4()))
        for bad_id in ("bad", "0" * 36, "11111111-1111-1111-1111-11111111111g"):
            with self.subTest(bad_id=bad_id), self.assertRaises(sqlite3.IntegrityError):
                self.make("subjects", id=bad_id, name="Subject", color=3)
        with self.assertRaises(sqlite3.IntegrityError):
            self.event(subject_period_id=str(uuid4()))

    def test_date_round_trip_and_bounds(self):
        for date in ("2025-02-29", "2026-04-31", "2026-13-01", "not-a-date", "2026-2-01"):
            with self.subTest(date=date):
                self.reject("UPDATE academic_periods SET start_date=?", date)
        self.db.execute("UPDATE academic_periods SET start_date='2024-02-29'")
        self.reject("UPDATE academic_periods SET end_date='2020-01-01'")

    def test_active_archive_restore(self):
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("academic_periods", name="Second", start_date=DAY, end_date=DAY,
                      timezone="UTC", is_active=1)
        self.reject("UPDATE academic_periods SET archived_at=100")
        self.db.execute("UPDATE academic_periods SET archived_at=100,is_active=0")
        self.db.execute("UPDATE academic_periods SET archived_at=NULL,is_active=1")
        self.assertEqual(self.value("SELECT subject_name FROM subject_periods"), "Historical subject")

    def test_period_child_and_parent_bounds(self):
        for table in ("terms", "holidays"):
            with self.assertRaises(sqlite3.IntegrityError):
                self.make(table, name="Outside", period_id=self.period, start_date="2025-12-31",
                          end_date=DAY)
        self.reject("UPDATE academic_periods SET start_date=?", DAY)
        self.reject("UPDATE class_schedules SET valid_until='2027-01-01'")

    def test_context_cannot_cross_period(self):
        other = self.make("academic_periods", name="Other", start_date=DAY, end_date=DAY, timezone="UTC")
        term = self.make("terms", period_id=other, name="T", start_date=DAY, end_date=DAY)
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("subject_terms", subject_period_id=self.offer, term_id=term, period_id=self.period)
        self.reject("UPDATE events SET period_id=?", other)
        self.reject("UPDATE subject_periods SET period_id=?", other)

    def test_snapshots_survive_edits_and_teacher_deletion(self):
        teacher = self.make("teachers", first_name="Before")
        self.db.execute("UPDATE subject_periods SET teacher_id=?,teacher_snapshot_id=?,teacher_name='Before',"
                        "short_name='Hist',default_room='R'", (teacher, teacher))
        self.db.execute("UPDATE teachers SET first_name='After'")
        self.db.execute("UPDATE subjects SET name='Changed',short_name='New',color=0")
        self.db.execute("DELETE FROM teachers")
        row = self.db.execute("SELECT subject_name,short_name,color,teacher_id,teacher_snapshot_id,teacher_name,"
                              "default_room FROM subject_periods").fetchone()
        self.assertEqual(row, ("Historical subject", "Hist", 42, None, teacher, "Before", "R"))
        self.reject("DELETE FROM subjects")
        self.reject("DELETE FROM subject_periods")

    def test_block_minute_limits(self):
        for column, value in (("day_of_week", 0), ("day_of_week", 1.5), ("start_time", -1),
                              ("start_time", 900.5), ("start_time", 1440), ("end_time", 899),
                              ("end_time", 900), ("end_time", 1441)):
            with self.subTest(column=column, value=value):
                self.reject(f"UPDATE class_schedules SET {column}=?", value)
        self.db.execute("UPDATE class_schedules SET end_time=1440")

    def test_original_and_effective_session(self):
        fields = dict(schedule_id=self.block, original_date=DAY, type="RESCHEDULED",
                      new_date="2026-12-09", new_start_time=1200, new_end_time=1440)
        self.make("schedule_exceptions", **fields)
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("schedule_exceptions", **fields)
        self.reject("UPDATE schedule_exceptions SET original_date='2026-12-07'")
        self.reject("UPDATE schedule_exceptions SET new_date='2027-01-01'")
        self.reject("UPDATE class_schedules SET day_of_week=1")
        self.db.execute("UPDATE schedule_exceptions SET new_date='2026-12-10'")
        self.assertEqual(self.value("SELECT original_date FROM schedule_exceptions"), DAY)

    def test_linked_midnight_and_manual_detach(self):
        self.db.execute("UPDATE class_schedules SET end_time=1440")
        linked = self.event(due_mode="CLASS_LINKED", due_date="2026-12-09", due_time=0,
                            linked_due_at=1796774400000, original_date=DAY,
                            schedule_id=self.block)
        self.reject("UPDATE events SET due_time=1440 WHERE id=?", linked)
        self.reject("UPDATE events SET type='EXAM' WHERE id=?", linked)
        self.db.execute("UPDATE events SET due_mode='MANUAL',linked_due_at=NULL,schedule_id=NULL,"
                        "original_date=NULL WHERE id=?", (linked,))
        self.assertEqual(self.value("SELECT due_time FROM events WHERE id=?", linked), 0)

    def test_homework_exam_reminder(self):
        for changes in (dict(subject_period_id=None), dict(type="EXAM"),
                        dict(type="EXAM", due_mode="MANUAL", due_date=DAY, subject_period_id=None),
                        dict(title=" "), dict(due_time=10)):
            with self.subTest(changes=changes), self.assertRaises(sqlite3.IntegrityError):
                self.event(**changes)
        self.event(type="REMINDER", subject_period_id=None)
        self.event(type="EXAM", due_mode="MANUAL", due_date=DAY)

    def test_categories_both_directions(self):
        cat = self.make("event_categories", name="Tests", type="EXAM")
        self.reject("UPDATE events SET category_id=?", cat)
        self.db.execute("UPDATE event_categories SET type=NULL")
        self.db.execute("UPDATE events SET category_id=?", (cat,))
        self.reject("UPDATE event_categories SET type='EXAM'")
        self.db.execute("UPDATE event_categories SET type='HOMEWORK'")
        self.reject("UPDATE events SET type='REMINDER'")

    def test_specialization_and_text(self):
        exam = self.event(type="EXAM", due_mode="MANUAL", due_date=DAY, description="D", notes="N")
        self.make("exam_details", event_id=exam, syllabus="S")
        self.assertEqual(self.db.execute("SELECT description,notes,syllabus FROM events "
                                         "JOIN exam_details ON event_id=id").fetchone(), ("D", "N", "S"))
        self.reject("UPDATE exam_details SET event_id=?", self.task)
        self.reject("UPDATE events SET type='HOMEWORK' WHERE id=?", exam)
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("exam_details", event_id=self.task)

    def test_independent_subtask_and_cascade(self):
        self.make("subtasks", event_id=self.task, title="Step", position=0, completed_at=1)
        self.assertIsNone(self.value("SELECT completed_at FROM events"))
        self.notice("ABSOLUTE", absolute_at=200)
        self.db.execute("DELETE FROM events")
        for table in ("subtasks", "event_notifications"):
            self.assertEqual(self.value(f"SELECT count(*) FROM {table}"), 0)

    def test_four_modes_and_independent_identity(self):
        self.dated(960)
        ids = [self.notice("CALENDAR_DAYS", amount=1, local_time=600),
               self.notice("EXACT_HOURS", amount=24), self.notice("EXACT_MINUTES", amount=60),
               self.notice("ABSOLUTE", absolute_at=0)]
        self.db.execute("UPDATE event_notifications SET enabled=0 WHERE id=?", (ids[0],))
        self.assertEqual(self.value("SELECT sum(enabled) FROM event_notifications"), 3)
        self.assertEqual(len(set(ids)), 4)

    def test_invalid_parameters(self):
        self.dated(0)
        for mode, args in (("CALENDAR_DAYS", {"amount": 1}), ("EXACT_HOURS", {"amount": 1.5}),
                           ("EXACT_MINUTES", {"amount": -1}), ("ABSOLUTE", {}),
                           ("ABSOLUTE", {"absolute_at": 0, "amount": 0}),
                           ("EXACT_HOURS", {"amount": 1, "local_time": 0})):
            with self.subTest(mode=mode, args=args), self.assertRaises(sqlite3.IntegrityError):
                self.notice(mode, **args)

    def test_remove_date_or_hour_requires_review(self):
        self.notice("ABSOLUTE", absolute_at=0)
        with self.assertRaises(sqlite3.IntegrityError):
            self.notice("CALENDAR_DAYS", amount=1, local_time=600)
        self.dated()
        self.notice("CALENDAR_DAYS", amount=1, local_time=600)
        with self.assertRaises(sqlite3.IntegrityError):
            self.notice("EXACT_HOURS", amount=1)
        self.dated(0)
        self.notice("EXACT_MINUTES", amount=1)
        self.reject("UPDATE events SET due_time=NULL")
        self.db.execute("DELETE FROM event_notifications WHERE mode='EXACT_MINUTES'")
        self.db.execute("UPDATE events SET due_time=NULL")
        self.reject("UPDATE events SET due_date=NULL,due_mode='UNSCHEDULED'")
        self.db.execute("DELETE FROM event_notifications WHERE mode='CALENDAR_DAYS'")
        self.db.execute("UPDATE events SET due_date=NULL,due_mode='UNSCHEDULED'")
        self.assertEqual(self.value("SELECT absolute_at FROM event_notifications"), 0)

    def test_reparent_notice(self):
        self.dated(0)
        self.notice("EXACT_HOURS", amount=1)
        self.reject("UPDATE event_notifications SET event_id=?", self.event())
        self.reject("UPDATE event_notifications SET event_id=?", str(uuid4()))

    def test_explicit_resolution_separate_from_review(self):
        self.db.execute("UPDATE academic_periods SET timezone='Europe/Madrid'")
        self.db.execute("UPDATE events SET due_mode='MANUAL',due_date='2026-10-26'")
        self.notice("CALENDAR_DAYS", amount=1, local_time=150, resolution="REVIEW")
        self.assertEqual(self.value("SELECT enabled FROM event_notifications"), 1)
        self.reject("UPDATE event_notifications SET resolution='EXPLICIT'")
        self.db.execute("UPDATE event_notifications SET resolution='EXPLICIT',"
                        "resolution_date='2026-10-25',resolution_time=150,"
                        "resolution_zone='Europe/Madrid',resolved_at=1792888200000")

    def test_rule_version_copy_transaction(self):
        for advance in (0, 15):
            self.make("class_notification_rules", schedule_id=self.block, advance_minutes=advance)
        self.db.execute("UPDATE class_schedules SET valid_until='2026-06-30'")
        successor = self.make("class_schedules", previous_version_id=self.block,
                              subject_period_id=self.offer, valid_from="2026-07-01",
                              valid_until="2026-12-31", start_time=900, end_time=950, day_of_week=2)
        for advance, enabled in self.db.execute("SELECT advance_minutes,enabled FROM class_notification_rules "
                                                "WHERE schedule_id=?", (self.block,)).fetchall():
            self.make("class_notification_rules", schedule_id=successor, advance_minutes=advance, enabled=enabled)
        self.assertEqual(self.value("SELECT count(DISTINCT id) FROM class_notification_rules"), 4)
        self.reject("UPDATE class_notification_rules SET schedule_id=? WHERE schedule_id=?",
                    successor, self.block)
        self.reject("UPDATE class_notification_rules SET advance_minutes=-1")
        self.reject("UPDATE class_schedules SET valid_until='2026-07-01' WHERE id=?", self.block)
        self.reject("DELETE FROM class_schedules WHERE id=?", successor)

    def test_cancel_class_occurrence_retains_alarm_target(self):
        rule = self.make("class_notification_rules", schedule_id=self.block, advance_minutes=0)
        target = f"class-alarm:{rule}:{self.block}:{DAY}"
        self.make("schedule_exceptions", schedule_id=self.block, original_date=DAY,
                  type="RESCHEDULED", new_date="2026-12-09", new_start_time=600, new_end_time=660)
        self.make("external_operations", kind="RECONCILE_ALARM", target_key=target,
                  generation=1, payload="reschedule")
        self.db.commit()
        with self.db:
            self.db.execute("UPDATE schedule_exceptions SET type='CANCELLED',new_date=NULL,"
                            "new_start_time=NULL,new_end_time=NULL")
            self.make("external_operations", kind="RECONCILE_ALARM", target_key=target,
                      generation=2, payload="cancel")
        self.assertEqual(self.value("SELECT enabled FROM class_notification_rules"), 1)
        self.assertEqual(self.value("SELECT original_date FROM schedule_exceptions"), DAY)
        self.db.execute("DELETE FROM class_notification_rules")
        self.assertEqual(self.value("SELECT target_key FROM external_operations WHERE generation=2"), target)

    def test_incidence_time_and_counts(self):
        for minute in (None, 0, 1439):
            self.make("attendance", incident_date=DAY, incident_time=minute, type="LATE",
                      subject_period_id=self.offer, schedule_id=self.block, original_date=DAY)
        for field, value in (("incident_time", -1), ("incident_time", 1440), ("incident_time", 1.5),
                             ("incident_date", None), ("incident_date", "2026-02-30"),
                             ("original_date", "2026-12-07"), ("schedule_id", None)):
            self.reject(f"UPDATE attendance SET {field}=?", value)
        self.assertEqual(self.db.execute("SELECT count(*),count(incident_time),min(incident_time) "
                                        "FROM attendance a JOIN subject_periods s ON s.id=a.subject_period_id "
                                        "WHERE s.period_id=? AND a.type='LATE' AND excused=0",
                                        (self.period,)).fetchone(), (3, 2, 0))

    def test_attachment_isolation_and_paths(self):
        fields = dict(event_id=self.task, display_name="File", relative_path="attachments/a", size_bytes=0)
        self.make("attachments", **fields)
        for path in ("/a", "attachments/../a", "attachments/.", "attachments/a\\b",
                     "recordings/a", "attachments/", "attachments/a", "C:/x", "attachments/a\0"):
            with self.subTest(path=path), self.assertRaises(sqlite3.IntegrityError):
                self.make("attachments", **(fields | {"relative_path": path}))
        self.reject("UPDATE attachments SET size_bytes=-1")
        copy = self.event()
        self.make("attachments", **(fields | {"event_id": copy, "relative_path": "attachments/b"}))
        self.db.execute("DELETE FROM events WHERE id=?", (copy,))
        self.assertEqual(self.value("SELECT relative_path FROM attachments"), "attachments/a")

    def test_external_operation_survives_owner(self):
        key = "event-alarm:" + self.notice("ABSOLUTE", absolute_at=200)
        self.db.commit()
        command = dict(kind="RECONCILE_ALARM", generation=1, target_key=key, payload="cancel")
        with self.assertRaises(RuntimeError):
            with self.db:
                self.make("external_operations", **command)
                self.db.execute("DELETE FROM events")
                raise RuntimeError("synthetic interruption")
        self.assertEqual(self.value("SELECT count(*) FROM external_operations"), 0)
        self.assertEqual(self.value("SELECT count(*) FROM event_notifications"), 1)
        with self.db:
            self.make("external_operations", **command)
            self.db.execute("DELETE FROM events")
        self.assertEqual(self.value("SELECT target_key FROM external_operations"), key)
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("external_operations", **command)
        self.reject("UPDATE external_operations SET payload='replace'")
        self.reject("DELETE FROM external_operations")
        self.db.execute("UPDATE external_operations SET completed_at=101")
        self.reject("UPDATE external_operations SET completed_at=NULL")

    def test_cross_offer_session(self):
        other_subject = self.make("subjects", name="Other", color=3)
        other = self.make("subject_periods", subject_id=other_subject, period_id=self.period,
                          subject_name="Other", color=3)
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("attendance", subject_period_id=other, schedule_id=self.block, original_date=DAY,
                      incident_date=DAY, type="ABSENCE")
        with self.assertRaises(sqlite3.IntegrityError):
            self.event(subject_period_id=other, schedule_id=self.block, original_date=DAY,
                       due_mode="CLASS_LINKED", due_date=DAY, due_time=960, linked_due_at=0)

    def test_recording_and_photo_namespaces(self):
        photo = "teacher_photos/one"
        self.make("teachers", first_name="T", photo_path=photo)
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("teachers", first_name="U", photo_path=photo)
        self.reject("UPDATE teachers SET photo_path='../private'")
        self.make("recordings", title="Audio", relative_path="recordings/one.m4a",
                  size_bytes=100, duration_ms=1500)
        self.reject("UPDATE recordings SET relative_path='attachments/one'")
        self.reject("UPDATE recordings SET duration_ms=-1")
        self.reject("UPDATE recordings SET size_bytes=3.5")

    def test_plan_indexes(self):
        # These are access paths for known queries, not timing guarantees on Android.
        queries = (
            ("SELECT * FROM schedule_exceptions WHERE type='RESCHEDULED' AND new_date=?",
             (DAY,), "idx_exception_destination"),
            ("SELECT * FROM external_operations WHERE completed_at IS NULL ORDER BY created_at",
             (), "idx_operations_pending"),
            ("SELECT * FROM class_notification_rules WHERE schedule_id=?",
             (self.block,), "idx_class_rules_schedule"),
        )
        for query, params, index in queries:
            with self.subTest(index=index):
                plan = self.db.execute("EXPLAIN QUERY PLAN " + query, params)
                self.assertIn(index, " ".join(row[3] for row in plan))

    def test_external_generations_and_file_tombstone(self):
        fields = dict(event_id=self.task, relative_path="attachments/one", display_name="File", size_bytes=0)
        attachment = self.make("attachments", **fields)
        target = "file:" + attachment
        with self.db:
            self.make("external_operations", kind="REMOVE_FILE", generation=2, target_key=target,
                      payload=fields["relative_path"])
            self.db.execute("DELETE FROM events")
        self.assertEqual(self.value("SELECT payload FROM external_operations"), "attachments/one")
        with self.assertRaises(sqlite3.IntegrityError):
            self.make("external_operations", kind="COPY_FILE", generation=1, target_key=target,
                      payload="staging/one")


class CaseResults(unittest.TextTestResult):
    """Count successful test methods independently of failed subtests."""

    successful = 0

    def addSuccess(self, test):
        super().addSuccess(test)
        self.successful += 1


if __name__ == "__main__":
    print(f"Python {sys.version.split()[0]}, SQLite {sqlite3.sqlite_version}", flush=True)
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(CandidateTests)
    result = unittest.TextTestRunner(verbosity=2, resultclass=CaseResults).run(suite)
    print(f"cases={result.testsRun}, successful={result.successful}, failures={len(result.failures)}, "
          f"errors={len(result.errors)}, skipped={len(result.skipped)}")
    sys.exit(not result.wasSuccessful())
