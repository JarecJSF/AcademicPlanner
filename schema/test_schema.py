import sqlite3
from pathlib import Path
c=sqlite3.connect(':memory:')
c.executescript(Path(__file__).with_name('schema_v1.sql').read_text())
assert c.execute("SELECT count(*) FROM sqlite_master WHERE type='table'").fetchone()[0]==18
assert c.execute('PRAGMA foreign_keys').fetchone()[0]==1
c.execute("INSERT INTO academic_periods VALUES ('p','Semestre','2026-10-01','2027-03-31','America/Guayaquil',1,NULL,0,0)")
c.execute("INSERT INTO subjects VALUES ('s','Materia',NULL,0,NULL,0,0)")
c.execute("INSERT INTO subject_periods VALUES ('sp','s','p',NULL,NULL,NULL,NULL,0,0)")
c.execute("INSERT INTO class_schedules VALUES ('h','sp',2,900,1020,NULL,'2026-10-01','2027-03-31',0,0)")
c.execute("INSERT INTO events(id,period_id,subject_period_id,type,title,due_mode,created_at,updated_at) VALUES ('e','p','sp','TASK','Tarea','UNSCHEDULED',0,0)")
def rejects(sql):
    try: c.execute(sql)
    except sqlite3.IntegrityError: return
    raise AssertionError(sql)
rejects("INSERT INTO academic_periods VALUES ('p2','Otro','2026-10-01','2027-03-31','America/Guayaquil',1,NULL,0,0)")
rejects("INSERT INTO class_schedules VALUES ('bad','sp',2,1020,900,NULL,'2026-10-01','2027-03-31',0,0)")
rejects("INSERT INTO events(id,period_id,type,title,due_mode,created_at,updated_at) VALUES ('x','p','EXAM','Examen','UNSCHEDULED',0,0)")
rejects("INSERT INTO exam_details VALUES ('e',60)")
rejects("INSERT INTO notifications VALUES ('n','e','RELATIVE',NULL,60,1)")
rejects("DELETE FROM subjects WHERE id='s'")
c.execute("INSERT INTO notifications VALUES ('n','e','ABSOLUTE',1000,NULL,1)")
c.execute("INSERT INTO subtasks VALUES ('st','e','Paso',0,1000)")
assert c.execute("SELECT completed_at FROM events WHERE id='e'").fetchone()[0] is None
c.execute("DELETE FROM events WHERE id='e'")
assert c.execute('SELECT count(*) FROM notifications').fetchone()[0]==0
assert c.execute('SELECT count(*) FROM subtasks').fetchone()[0]==0
assert not c.execute('PRAGMA foreign_key_check').fetchall()
assert c.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
print('OK: 18 tablas, 6 rechazos, cascadas, subtareas independientes e integridad SQLite')
